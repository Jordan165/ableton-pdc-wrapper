#include "PluginProcessor.h"
#include "PluginEditor.h"

namespace pdc
{

// =============================================================================
// BridgeIdParameter: Automatable juce::AudioParameterInt exposed to Ableton LOM
// =============================================================================

class PDCWrapperAudioProcessor::BridgeIdParameter final : public juce::AudioParameterInt
{
public:
    BridgeIdParameter (PDCWrapperAudioProcessor& owner, int initialId)
        : juce::AudioParameterInt (
              juce::ParameterID { "bridge_id", 1 },
              "Bridge_ID",
              UdpLatencyReceiver::kMinBridgeId,
              UdpLatencyReceiver::kMaxBridgeId,
              initialId),
          owner_ (owner)
    {
    }

protected:
    void valueChanged (int newValue) override
    {
        owner_.onBridgeIdParameterChanged (newValue);
    }

private:
    PDCWrapperAudioProcessor& owner_;
};

// =============================================================================
// PDCWrapperAudioProcessor Implementation
// =============================================================================

PDCWrapperAudioProcessor::PDCWrapperAudioProcessor()
    : AudioProcessor (BusesProperties()
                          .withInput  ("Input",     juce::AudioChannelSet::stereo(), true)
                          .withOutput ("Output",    juce::AudioChannelSet::stereo(), true)
                          .withInput  ("Sidechain", juce::AudioChannelSet::stereo(), false)),
      udpReceiver_ (UdpLatencyReceiver::kDefaultPort),
      parameterMapper_ (*this)
{
    // 1. Register Bridge_ID parameter (1..9999) so M4L Bridge reads it via LOM
    bridgeIdParam_ = new BridgeIdParameter (*this, udpReceiver_.getBridgeId());
    addParameter (bridgeIdParam_);

    // 2. Register 32 Configure-style Map slots ("Map 1" .. "Map 32")
    parameterMapper_.registerParameters();

    // 3. Forward hosted plugin latency to Ableton (zero extra wrapper latency)
    hostManager_.setOnLatencyChanged ([this] (int hostedLatencySamples)
    {
        setLatencySamples (hostedLatencySamples);
    });

    setLatencySamples (0);
}

PDCWrapperAudioProcessor::~PDCWrapperAudioProcessor()
{
    setEditorHooks ({}, {});
    parameterMapper_.detachFromHostedPlugin();
    hostManager_.unloadPlugin();
}

void PDCWrapperAudioProcessor::setEditorHooks (std::function<void()> beforePluginChange,
                                               std::function<void()> afterPluginChange)
{
    const juce::SpinLock::ScopedLockType lock (editorHookLock_);
    beforePluginChangeHook_ = std::move (beforePluginChange);
    afterPluginChangeHook_ = std::move (afterPluginChange);
}

void PDCWrapperAudioProcessor::syncBridgeIdParameterFromReceiver()
{
    if (bridgeIdParam_ == nullptr)
        return;

    const int currentId = udpReceiver_.getBridgeId();
    if (bridgeIdParam_->get() == currentId)
        return;

    isUpdatingBridgeIdParam_.store (true, std::memory_order_release);
    const float normalised = bridgeIdParam_->convertTo0to1 (static_cast<float> (currentId));
    bridgeIdParam_->setValueNotifyingHost (normalised);
    isUpdatingBridgeIdParam_.store (false, std::memory_order_release);
}

void PDCWrapperAudioProcessor::onBridgeIdParameterChanged (int newDesiredId)
{
    if (isUpdatingBridgeIdParam_.load (std::memory_order_acquire))
        return;

    const int actualId = udpReceiver_.claimOrReassignBridgeId (newDesiredId);
    if (actualId != newDesiredId)
    {
        // Collision occurred; push the newly assigned unique ID back to host asynchronously
        if (juce::MessageManager::getInstanceWithoutCreating() != nullptr)
        {
            juce::MessageManager::callAsync ([this]()
            {
                syncBridgeIdParameterFromReceiver();
            });
        }
    }
}

void PDCWrapperAudioProcessor::prepareToPlay (double sampleRate, int samplesPerBlock)
{
    const double safeSr = (sampleRate > 0.0) ? sampleRate : 44100.0;
    currentSampleRate_.store (safeSr, std::memory_order_relaxed);

    hostManager_.prepareToPlay (safeSr, samplesPerBlock, getBusesLayout());
}

void PDCWrapperAudioProcessor::releaseResources()
{
    hostManager_.releaseResources();
}

bool PDCWrapperAudioProcessor::isBusesLayoutSupported (const BusesLayout& layouts) const
{
    // Main output must be stereo (or mono)
    const auto mainOut = layouts.getMainOutputChannelSet();
    if (mainOut != juce::AudioChannelSet::stereo() && mainOut != juce::AudioChannelSet::mono())
        return false;

    // Main input must match main output (or be disabled for synths)
    const auto mainIn = layouts.getMainInputChannelSet();
    if (! mainIn.isDisabled() && mainIn != mainOut)
        return false;

    // Optional Sidechain input bus (index 1) may be disabled, mono, or stereo
    if (layouts.inputBuses.size() > 1)
    {
        const auto sidechain = layouts.inputBuses[1];
        if (! sidechain.isDisabled()
            && sidechain != juce::AudioChannelSet::stereo()
            && sidechain != juce::AudioChannelSet::mono())
        {
            return false;
        }
    }

    return true;
}

void PDCWrapperAudioProcessor::processBlock (juce::AudioBuffer<float>& buffer,
                                             juce::MidiBuffer& midiMessages)
{
    // Strictly lock-free & allocation-free audio thread!
    juce::ScopedNoDenormals noDenormals;

    const double upstreamLatencyMs = udpReceiver_.getUpstreamLatencyMs();
    const double sr = currentSampleRate_.load (std::memory_order_relaxed);

    shiftedPlayHead_.updateFromHost (getPlayHead(), upstreamLatencyMs, sr);
    hostManager_.processBlockLockFree (buffer, midiMessages, &shiftedPlayHead_);
}

double PDCWrapperAudioProcessor::getTailLengthSeconds() const
{
    if (auto* hosted = hostManager_.getHostedPlugin())
        return hosted->getTailLengthSeconds();
    return 0.0;
}

bool PDCWrapperAudioProcessor::loadHostedPlugin (const juce::PluginDescription& description,
                                                 juce::String& outErrorMessage,
                                                 const juce::MemoryBlock* stateToRestore)
{
    std::function<void()> beforeHook;
    std::function<void()> afterHook;
    {
        const juce::SpinLock::ScopedLockType lock (editorHookLock_);
        beforeHook = beforePluginChangeHook_;
        afterHook = afterPluginChangeHook_;
    }

    // 1. Destroy any active hosted editor BEFORE swapping/unloading the hosted instance
    if (beforeHook)
        beforeHook();

    // 2. Detach parameter listeners cleanly before unload
    parameterMapper_.detachFromHostedPlugin();

    // 3. Load and swap hosted plugin safely
    const bool loaded = hostManager_.loadPlugin (description, getBusesLayout(), outErrorMessage, stateToRestore);

    // 4. Re-attach parameter mapper to newly hosted plugin
    if (loaded)
        parameterMapper_.attachToHostedPlugin (hostManager_.getHostedPlugin());

    // 5. Notify editor to embed the new hosted plugin UI & resize
    if (afterHook)
        afterHook();

    return loaded;
}

void PDCWrapperAudioProcessor::unloadHostedPlugin()
{
    std::function<void()> beforeHook;
    std::function<void()> afterHook;
    {
        const juce::SpinLock::ScopedLockType lock (editorHookLock_);
        beforeHook = beforePluginChangeHook_;
        afterHook = afterPluginChangeHook_;
    }

    if (beforeHook)
        beforeHook();

    parameterMapper_.detachFromHostedPlugin();
    hostManager_.unloadPlugin();

    if (afterHook)
        afterHook();
}

void PDCWrapperAudioProcessor::getStateInformation (juce::MemoryBlock& destData)
{
    auto root = std::make_unique<juce::XmlElement> ("PDCWrapperState");
    root->setAttribute ("version", 1);

    // 1. Bridge_ID (subject to duplicate collision check on restore)
    root->setAttribute ("bridgeId", udpReceiver_.getBridgeId());

    // 2. Hosted PluginDescription XML + binary state
    if (auto desc = hostManager_.getHostedPluginDescription())
    {
        if (auto descXml = desc->createXml())
        {
            auto* pluginWrapper = root->createNewChildElement ("HostedPlugin");
            pluginWrapper->addChildElement (descXml.release());
        }

        juce::MemoryBlock hostedState;
        if (hostManager_.saveHostedPluginState (hostedState) && hostedState.getSize() > 0)
        {
            auto* stateEl = root->createNewChildElement ("HostedPluginState");
            stateEl->addTextElement (hostedState.toBase64Encoding());
        }
    }

    // 3. Active "Map" parameter assignments (Slot Index -> Hosted Parameter Index)
    if (auto mappingsXml = parameterMapper_.saveMappingsToXml())
        root->addChildElement (mappingsXml.release());

    copyXmlToBinary (*root, destData);
}

void PDCWrapperAudioProcessor::setStateInformation (const void* data, int sizeInBytes)
{
    auto root = getXmlFromBinary (data, sizeInBytes);
    if (root == nullptr || ! root->hasTagName ("PDCWrapperState"))
        return;

    // 1. Restore Bridge_ID with process-wide duplicate collision protection (Ctrl+D / Cmd+D safe!)
    const int savedBridgeId = root->getIntAttribute ("bridgeId", 0);
    udpReceiver_.claimOrReassignBridgeId (savedBridgeId);
    syncBridgeIdParameterFromReceiver();

    // 2. Restore hosted plugin & its binary state
    std::optional<juce::PluginDescription> descToLoad;
    if (auto* hostedWrapper = root->getChildByName ("HostedPlugin"))
    {
        if (auto* descEl = hostedWrapper->getFirstChildElement())
        {
            juce::PluginDescription parsed;
            if (parsed.loadFromXml (*descEl))
                descToLoad = parsed;
        }
    }

    juce::MemoryBlock hostedBinaryState;
    if (auto* stateEl = root->getChildByName ("HostedPluginState"))
    {
        const juce::String b64 = stateEl->getAllSubText().trim();
        if (b64.isNotEmpty())
            hostedBinaryState.fromBase64Encoding (b64);
    }

    // Capture mappings XML before potential async dispatch
    std::unique_ptr<juce::XmlElement> savedMappings;
    if (auto* mappingsEl = root->getChildByName ("ParameterMappings"))
        savedMappings = std::make_unique<juce::XmlElement> (*mappingsEl);

    auto applyPluginAndMappings = [this,
                                   descToLoad,
                                   hostedBinaryState = std::move (hostedBinaryState),
                                   savedMappings = std::shared_ptr<juce::XmlElement> (std::move (savedMappings))]()
    {
        if (descToLoad.has_value())
        {
            juce::String err;
            const auto* statePtr = hostedBinaryState.getSize() > 0 ? &hostedBinaryState : nullptr;
            if (loadHostedPlugin (*descToLoad, err, statePtr) && savedMappings != nullptr)
                parameterMapper_.restoreMappingsFromXml (*savedMappings);
        }
        else
        {
            unloadHostedPlugin();
        }
    };

    if (auto* mm = juce::MessageManager::getInstanceWithoutCreating())
    {
        if (mm->isThisTheMessageThread())
            applyPluginAndMappings();
        else
            juce::MessageManager::callAsync (std::move (applyPluginAndMappings));
    }
    else
    {
        applyPluginAndMappings();
    }
}

juce::AudioProcessorEditor* PDCWrapperAudioProcessor::createEditor()
{
    return new PDCWrapperAudioProcessorEditor (*this);
}

} // namespace pdc

// JUCE Plugin Factory Entrypoint
juce::AudioProcessor* JUCE_CALLTYPE createPluginFilter()
{
    return new pdc::PDCWrapperAudioProcessor();
}
