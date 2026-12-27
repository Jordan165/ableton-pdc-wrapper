#include "PluginHostManager.h"

#include <algorithm>

namespace pdc
{

// =============================================================================
// Background Plugin Directory Scanner Thread
// =============================================================================

class PluginHostManager::ScannerThread final : public juce::Thread
{
public:
    explicit ScannerThread (PluginHostManager& owner)
        : juce::Thread ("PDC_Plugin_Scanner"),
          owner_ (owner)
    {
    }

    void run() override
    {
        owner_.isScanning_.store (true, std::memory_order_relaxed);
        owner_.scanProgress_.store (0.0f, std::memory_order_relaxed);
        notifyUi();

        const auto deadMansPedal = PluginHostManager::getPluginCacheFile()
                                       .getSiblingFile ("ScanDeadMansPedal.txt");

        const int numFormats = owner_.formatManager_.getNumFormats();
        for (int fmtIdx = 0; fmtIdx < numFormats && ! threadShouldExit(); ++fmtIdx)
        {
            auto* format = owner_.formatManager_.getFormat (fmtIdx);
            if (format == nullptr)
                continue;

            auto searchPaths = format->getDefaultLocationsToSearch();
            juce::PluginDirectoryScanner scanner (owner_.knownPlugins_,
                                                  *format,
                                                  searchPaths,
                                                  true,
                                                  deadMansPedal,
                                                  false);

            juce::String nextName;
            while (! threadShouldExit())
            {
                {
                    const juce::SpinLock::ScopedLockType lock (owner_.scanNameLock_);
                    owner_.currentScanPluginName_ = scanner.getNextPluginFileThatWillBeScanned();
                }

                const float baseProgress = static_cast<float> (fmtIdx) / static_cast<float> (std::max (1, numFormats));
                const float fmtShare = 1.0f / static_cast<float> (std::max (1, numFormats));
                owner_.scanProgress_.store (baseProgress + scanner.getProgress() * fmtShare,
                                            std::memory_order_relaxed);
                notifyUi();

                if (! scanner.scanNextFile (true, nextName))
                    break;
            }
        }

        // Remove any self-references to PDC_Wrapper so recursive hosting is impossible
        {
            std::lock_guard<std::mutex> lock (owner_.pluginListMutex_);
            auto types = owner_.knownPlugins_.getTypes();
            for (const auto& desc : types)
            {
                if (PluginHostManager::isSelfWrapper (desc))
                    owner_.knownPlugins_.removeType (desc);
            }
        }

        owner_.saveCachedPluginList();
        {
            const juce::SpinLock::ScopedLockType lock (owner_.scanNameLock_);
            owner_.currentScanPluginName_.clear();
        }
        owner_.scanProgress_.store (1.0f, std::memory_order_relaxed);
        owner_.isScanning_.store (false, std::memory_order_relaxed);
        notifyUi();
    }

private:
    void notifyUi()
    {
        std::function<void()> cb;
        {
            const juce::SpinLock::ScopedLockType lock (owner_.callbackLock_);
            cb = owner_.onScanStateChanged_;
        }
        if (cb)
        {
            if (juce::MessageManager::getInstanceWithoutCreating() != nullptr)
                juce::MessageManager::callAsync (std::move (cb));
        }
    }

    PluginHostManager& owner_;
};

// =============================================================================
// PluginHostManager Implementation
// =============================================================================

PluginHostManager::PluginHostManager()
{
   #if JUCE_PLUGINHOST_VST3
    formatManager_.addFormat (std::make_unique<juce::VST3PluginFormat>());
   #endif

   #if JUCE_PLUGINHOST_AU && JUCE_MAC
    formatManager_.addFormat (std::make_unique<juce::AudioUnitPluginFormat>());
   #endif

    // Pre-allocate safe scratch buffer for channel-count adaptation
    scratchBuffer_.setSize (8, 4096, false, true, false);
    loadCachedPluginList();
}

PluginHostManager::~PluginHostManager()
{
    stopBackgroundScan();
    unloadPlugin();
}

bool PluginHostManager::isSelfWrapper (const juce::PluginDescription& desc)
{
    const auto lowerName = desc.name.toLowerCase();
    if (lowerName == "pdc_wrapper" || lowerName == "pdc wrapper")
        return true;

    // Match manufacturer/plugin code ("PdcW")
    if (desc.manufacturerName.equalsIgnoreCase ("PDCBridge") && lowerName.contains ("pdc"))
        return true;

    return false;
}

juce::File PluginHostManager::getPluginCacheFile()
{
    auto appData = juce::File::getSpecialLocation (juce::File::userApplicationDataDirectory);
    auto dir = appData.getChildFile ("PDC_Wrapper");
    dir.createDirectory();
    return dir.getChildFile ("KnownPlugins.xml");
}

void PluginHostManager::loadCachedPluginList()
{
    const auto cacheFile = getPluginCacheFile();
    if (! cacheFile.existsAsFile())
        return;

    if (auto xml = juce::XmlDocument::parse (cacheFile))
    {
        std::lock_guard<std::mutex> lock (pluginListMutex_);
        knownPlugins_.recreateFromXml (*xml);

        // Guard against any cached self-entry
        for (const auto& desc : knownPlugins_.getTypes())
        {
            if (isSelfWrapper (desc))
                knownPlugins_.removeType (desc);
        }
    }
}

void PluginHostManager::saveCachedPluginList()
{
    std::unique_ptr<juce::XmlElement> xml;
    {
        std::lock_guard<std::mutex> lock (pluginListMutex_);
        xml = knownPlugins_.createXml();
    }

    if (xml != nullptr)
    {
        const auto cacheFile = getPluginCacheFile();
        xml->writeTo (cacheFile);
    }
}

void PluginHostManager::setOnLatencyChanged (std::function<void (int)> callback)
{
    const juce::SpinLock::ScopedLockType lock (callbackLock_);
    onLatencyChanged_ = std::move (callback);
}

void PluginHostManager::setOnHostedPluginChanged (std::function<void (juce::AudioPluginInstance*)> callback)
{
    const juce::SpinLock::ScopedLockType lock (callbackLock_);
    onHostedPluginChanged_ = std::move (callback);
}

void PluginHostManager::setOnScanStateChanged (std::function<void()> callback)
{
    const juce::SpinLock::ScopedLockType lock (callbackLock_);
    onScanStateChanged_ = std::move (callback);
}

void PluginHostManager::startBackgroundScan()
{
    if (isScanning_.load (std::memory_order_relaxed))
        return;

    if (scannerThread_ != nullptr && scannerThread_->isThreadRunning())
        return;

    scannerThread_ = std::make_unique<ScannerThread> (*this);
    scannerThread_->startThread (juce::Thread::Priority::low);
}

void PluginHostManager::stopBackgroundScan()
{
    if (scannerThread_ != nullptr)
    {
        scannerThread_->stopThread (5000);
        scannerThread_.reset();
    }
    isScanning_.store (false, std::memory_order_relaxed);
}

juce::String PluginHostManager::getCurrentlyScanningPluginName() const
{
    const juce::SpinLock::ScopedLockType lock (scanNameLock_);
    return currentScanPluginName_;
}

void PluginHostManager::configureHostedBusLayout (juce::AudioPluginInstance& plugin,
                                                  const juce::AudioProcessor::BusesLayout& wrapperLayout)
{
    // 1. Try matching the wrapper's exact bus layout (including optional Stereo Sidechain input)
    if (plugin.checkBusesLayoutSupported (wrapperLayout))
    {
        plugin.setBusesLayout (wrapperLayout);
        return;
    }

    // 2. Build a best-effort layout matching main stereo I/O + sidechain if hosted plugin exposes bus 1
    juce::AudioProcessor::BusesLayout candidate = plugin.getBusesLayout();

    if (candidate.inputBuses.size() >= 1 && wrapperLayout.inputBuses.size() >= 1)
        candidate.inputBuses.getReference (0) = wrapperLayout.inputBuses[0];

    if (candidate.outputBuses.size() >= 1 && wrapperLayout.outputBuses.size() >= 1)
        candidate.outputBuses.getReference (0) = wrapperLayout.outputBuses[0];

    if (candidate.inputBuses.size() >= 2 && wrapperLayout.inputBuses.size() >= 2)
        candidate.inputBuses.getReference (1) = wrapperLayout.inputBuses[1];

    if (plugin.checkBusesLayoutSupported (candidate))
    {
        plugin.setBusesLayout (candidate);
        return;
    }

    // 3. Fallback: standard stereo in/out (or synth 0-in/2-out)
    juce::AudioProcessor::BusesLayout stereoFallback;
    if (plugin.getBusCount (true) > 0)
        stereoFallback.inputBuses.add (juce::AudioChannelSet::stereo());
    if (plugin.getBusCount (false) > 0)
        stereoFallback.outputBuses.add (juce::AudioChannelSet::stereo());

    if (plugin.checkBusesLayoutSupported (stereoFallback))
        plugin.setBusesLayout (stereoFallback);
}

void PluginHostManager::waitForAudioThreadQuiescence() noexcept
{
    // Wait until any concurrent processBlock() exits the hosted plugin call.
    // Bounded to avoid infinite hang if host audio engine is paused/halted.
    int remainingMs = 500;
    while (audioBusyCount_.load (std::memory_order_acquire) > 0 && --remainingMs > 0)
        juce::Thread::sleep (1);
}

void PluginHostManager::notifyLatencyChanged (int latencySamples)
{
    const int clamped = std::max (0, latencySamples);
    lastReportedLatency_.store (clamped, std::memory_order_relaxed);

    std::function<void (int)> cb;
    {
        const juce::SpinLock::ScopedLockType lock (callbackLock_);
        cb = onLatencyChanged_;
    }
    if (cb)
        cb (clamped);
}

bool PluginHostManager::loadPlugin (const juce::PluginDescription& description,
                                    const juce::AudioProcessor::BusesLayout& wrapperLayout,
                                    juce::String& outErrorMessage,
                                    const juce::MemoryBlock* stateToRestore)
{
    if (isSelfWrapper (description))
    {
        outErrorMessage = "Cannot load PDC_Wrapper inside itself.";
        return false;
    }

    const double sr = sampleRate_.load (std::memory_order_relaxed);
    const int bs = blockSize_.load (std::memory_order_relaxed);

    auto newInstance = formatManager_.createPluginInstance (description, sr, bs, outErrorMessage);
    if (newInstance == nullptr)
        return false;

    // Configure bus layout & prepare completely off the audio thread
    configureHostedBusLayout (*newInstance, wrapperLayout);
    newInstance->setRateAndBufferSizeDetails (sr, bs);

    if (stateToRestore != nullptr && stateToRestore->getSize() > 0)
        newInstance->setStateInformation (stateToRestore->getData(),
                                          static_cast<int> (stateToRestore->getSize()));

    if (isPrepared_.load (std::memory_order_relaxed))
        newInstance->prepareToPlay (sr, bs);

    newInstance->addListener (this);

    const int hostedLatency = newInstance->getLatencySamples();

    std::unique_ptr<juce::AudioPluginInstance> oldInstance;
    {
        std::lock_guard<std::mutex> lock (hostLifecycleMutex_);

        // Ensure scratch buffer can accommodate hosted channel count before exposing to audio thread
        const int neededCh = std::max (newInstance->getTotalNumInputChannels(),
                                       newInstance->getTotalNumOutputChannels());
        if (neededCh > scratchBuffer_.getNumChannels() || bs > scratchBuffer_.getNumSamples())
            scratchBuffer_.setSize (std::max (neededCh, scratchBuffer_.getNumChannels()),
                                    std::max (bs, scratchBuffer_.getNumSamples()),
                                    false, true, false);

        // Detach old listener BEFORE swapping/destroying
        if (ownedPlugin_ != nullptr)
            ownedPlugin_->removeListener (this);

        // Notify subscribers (ParameterMapper / UI) before destroying old plugin
        std::function<void (juce::AudioPluginInstance*)> changedCb;
        {
            const juce::SpinLock::ScopedLockType cbLock (callbackLock_);
            changedCb = onHostedPluginChanged_;
        }

        // Atomically swap active pointer for the audio thread
        activePlugin_.store (newInstance.get(), std::memory_order_release);
        waitForAudioThreadQuiescence();

        oldInstance = std::move (ownedPlugin_);
        ownedPlugin_ = std::move (newInstance);
        hostedDescription_ = description;

        if (changedCb)
            changedCb (ownedPlugin_.get());
    }

    // Safely release & destroy the previous plugin outside the lock after quiescence
    if (oldInstance != nullptr)
    {
        oldInstance->releaseResources();
        oldInstance.reset();
    }

    notifyLatencyChanged (hostedLatency);
    return true;
}

void PluginHostManager::unloadPlugin()
{
    std::unique_ptr<juce::AudioPluginInstance> oldInstance;
    {
        std::lock_guard<std::mutex> lock (hostLifecycleMutex_);

        if (ownedPlugin_ == nullptr)
            return;

        ownedPlugin_->removeListener (this);

        // Remove from audio thread FIRST and wait for any active processBlock() to finish
        activePlugin_.store (nullptr, std::memory_order_release);
        waitForAudioThreadQuiescence();

        std::function<void (juce::AudioPluginInstance*)> changedCb;
        {
            const juce::SpinLock::ScopedLockType cbLock (callbackLock_);
            changedCb = onHostedPluginChanged_;
        }
        if (changedCb)
            changedCb (nullptr);

        oldInstance = std::move (ownedPlugin_);
        hostedDescription_.reset();
    }

    if (oldInstance != nullptr)
    {
        oldInstance->releaseResources();
        oldInstance.reset();
    }

    notifyLatencyChanged (0);
}

std::optional<juce::PluginDescription> PluginHostManager::getHostedPluginDescription() const
{
    std::lock_guard<std::mutex> lock (hostLifecycleMutex_);
    return hostedDescription_;
}

bool PluginHostManager::saveHostedPluginState (juce::MemoryBlock& dest) const
{
    std::lock_guard<std::mutex> lock (hostLifecycleMutex_);
    if (ownedPlugin_ == nullptr)
        return false;

    ownedPlugin_->getStateInformation (dest);
    return true;
}

void PluginHostManager::prepareToPlay (double sampleRate, int maximumExpectedSamplesPerBlock,
                                       const juce::AudioProcessor::BusesLayout& wrapperLayout)
{
    const double safeSr = (sampleRate > 0.0) ? sampleRate : 44100.0;
    const int safeBs = std::max (64, maximumExpectedSamplesPerBlock);

    sampleRate_.store (safeSr, std::memory_order_relaxed);
    blockSize_.store (safeBs, std::memory_order_relaxed);
    isPrepared_.store (true, std::memory_order_relaxed);

    int latencyToReport = 0;
    {
        std::lock_guard<std::mutex> lock (hostLifecycleMutex_);
        const int neededCh = (ownedPlugin_ != nullptr)
                                 ? std::max (8, std::max (ownedPlugin_->getTotalNumInputChannels(),
                                                          ownedPlugin_->getTotalNumOutputChannels()))
                                 : 8;

        scratchBuffer_.setSize (neededCh, std::max (safeBs, 4096), false, true, false);

        if (ownedPlugin_ != nullptr)
        {
            // Temporarily pause audio dispatch while re-preparing hosted plugin
            auto* ptr = ownedPlugin_.get();
            activePlugin_.store (nullptr, std::memory_order_release);
            waitForAudioThreadQuiescence();

            configureHostedBusLayout (*ptr, wrapperLayout);
            ptr->setRateAndBufferSizeDetails (safeSr, safeBs);
            ptr->prepareToPlay (safeSr, safeBs);
            latencyToReport = ptr->getLatencySamples();

            activePlugin_.store (ptr, std::memory_order_release);
        }
    }

    notifyLatencyChanged (latencyToReport);
}

void PluginHostManager::releaseResources()
{
    isPrepared_.store (false, std::memory_order_relaxed);

    std::lock_guard<std::mutex> lock (hostLifecycleMutex_);
    if (ownedPlugin_ != nullptr)
    {
        auto* ptr = ownedPlugin_.get();
        activePlugin_.store (nullptr, std::memory_order_release);
        waitForAudioThreadQuiescence();
        ptr->releaseResources();
        activePlugin_.store (ptr, std::memory_order_release);
    }
}

void PluginHostManager::processBlockLockFree (juce::AudioBuffer<float>& buffer,
                                              juce::MidiBuffer& midiMessages,
                                              juce::AudioPlayHead* shiftedPlayHead) noexcept
{
    audioBusyCount_.fetch_add (1, std::memory_order_acquire);

    if (auto* plugin = activePlugin_.load (std::memory_order_acquire))
    {
        plugin->setPlayHead (shiftedPlayHead);

        const int numSamples = buffer.getNumSamples();
        const int hostCh = buffer.getNumChannels();
        const int pluginCh = std::max (plugin->getTotalNumInputChannels(),
                                       plugin->getTotalNumOutputChannels());

        if (pluginCh <= hostCh || pluginCh == 0)
        {
            plugin->processBlock (buffer, midiMessages);
        }
        else if (pluginCh <= 16
                 && pluginCh <= scratchBuffer_.getNumChannels()
                 && numSamples <= scratchBuffer_.getNumSamples())
        {
            // Zero-allocation channel proxy for hosted plugins expecting extra aux/sidechain channels
            float* ptrs[16] {};
            for (int ch = 0; ch < hostCh && ch < 16; ++ch)
                ptrs[ch] = buffer.getWritePointer (ch);

            for (int ch = hostCh; ch < pluginCh; ++ch)
            {
                scratchBuffer_.clear (ch, 0, numSamples);
                ptrs[ch] = scratchBuffer_.getWritePointer (ch);
            }

            juce::AudioBuffer<float> proxyBuffer (ptrs, pluginCh, numSamples);
            plugin->processBlock (proxyBuffer, midiMessages);
        }
    }

    audioBusyCount_.fetch_sub (1, std::memory_order_release);
}

void PluginHostManager::audioProcessorChanged (juce::AudioProcessor* processor,
                                               const ChangeDetails& details)
{
    if (processor == nullptr)
        return;

    const int newLatency = std::max (0, processor->getLatencySamples());
    if (details.latencyChanged || newLatency != lastReportedLatency_.load (std::memory_order_relaxed))
        notifyLatencyChanged (newLatency);
}

} // namespace pdc
