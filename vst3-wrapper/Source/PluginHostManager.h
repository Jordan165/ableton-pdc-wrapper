#pragma once

#include <juce_audio_processors/juce_audio_processors.h>
#include <atomic>
#include <functional>
#include <memory>
#include <mutex>

namespace pdc
{

/**
 * Manages third-party VST3 (and AU on macOS) plugin discovery, persistent
 * KnownPluginList caching, background scanning, safe instance lifecycle,
 * bus layout forwarding, hosted latency reporting, and lock-free audio processing.
 */
class PluginHostManager final : public juce::AudioProcessorListener
{
public:
    PluginHostManager();
    ~PluginHostManager() override;

    PluginHostManager (const PluginHostManager&) = delete;
    PluginHostManager& operator= (const PluginHostManager&) = delete;

    // --- Callbacks ---

    /** Called when hosted plugin reports initial or updated latency in samples. */
    void setOnLatencyChanged (std::function<void (int)> callback);

    /** Called on message thread after a hosted plugin is loaded or unloaded. */
    void setOnHostedPluginChanged (std::function<void (juce::AudioPluginInstance*)> callback);

    /** Called asynchronously on message thread when plugin scan progress or list updates. */
    void setOnScanStateChanged (std::function<void()> callback);

    // --- Plugin Discovery & Background Scanner ---

    juce::KnownPluginList& getKnownPluginList() noexcept { return knownPlugins_; }
    const juce::KnownPluginList& getKnownPluginList() const noexcept { return knownPlugins_; }

    /** Starts an asynchronous background scan of default VST3 (and AU on macOS) directories. */
    void startBackgroundScan();
    void stopBackgroundScan();

    bool isScanning() const noexcept { return isScanning_.load (std::memory_order_relaxed); }
    float getScanProgress() const noexcept { return scanProgress_.load (std::memory_order_relaxed); }
    juce::String getCurrentlyScanningPluginName() const;

    static juce::File getPluginCacheFile();

    // --- Hosted Plugin Lifecycle ---

    /**
     * Synchronously instantiates and prepares the specified plugin on the message thread,
     * swaps it into the audio thread without blocking processBlock, and returns true on success.
     */
    bool loadPlugin (const juce::PluginDescription& description,
                     const juce::AudioProcessor::BusesLayout& wrapperLayout,
                     juce::String& outErrorMessage,
                     const juce::MemoryBlock* stateToRestore = nullptr);

    /** Safely unloads the currently hosted plugin without blocking the audio thread. */
    void unloadPlugin();

    /** Returns the currently hosted plugin pointer (message thread access). */
    juce::AudioPluginInstance* getHostedPlugin() const noexcept
    {
        return activePlugin_.load (std::memory_order_acquire);
    }

    /** Returns a copy of the currently loaded PluginDescription, or std::nullopt if none. */
    std::optional<juce::PluginDescription> getHostedPluginDescription() const;

    /** Serializes the hosted plugin's binary state into `dest`. Returns true if a plugin is loaded. */
    bool saveHostedPluginState (juce::MemoryBlock& dest) const;

    // --- Audio Processing (Lock-Free Audio Thread) ---

    void prepareToPlay (double sampleRate, int maximumExpectedSamplesPerBlock,
                        const juce::AudioProcessor::BusesLayout& wrapperLayout);
    void releaseResources();

    /**
     * Lock-free, zero-allocation audio processing entry point called from processBlock().
     * Assigns `shiftedPlayHead` before invoking the hosted plugin's processBlock().
     */
    void processBlockLockFree (juce::AudioBuffer<float>& buffer,
                               juce::MidiBuffer& midiMessages,
                               juce::AudioPlayHead* shiftedPlayHead) noexcept;

    // --- juce::AudioProcessorListener overrides ---
    void audioProcessorParameterChanged (juce::AudioProcessor*, int, float) override {}
    void audioProcessorChanged (juce::AudioProcessor* processor, const ChangeDetails& details) override;

private:
    class ScannerThread;

    static bool isSelfWrapper (const juce::PluginDescription& desc);
    void loadCachedPluginList();
    void saveCachedPluginList();
    void configureHostedBusLayout (juce::AudioPluginInstance& plugin,
                                   const juce::AudioProcessor::BusesLayout& wrapperLayout);
    void waitForAudioThreadQuiescence() noexcept;
    void notifyLatencyChanged (int latencySamples);

    juce::AudioPluginFormatManager formatManager_;
    juce::KnownPluginList knownPlugins_;
    mutable std::mutex pluginListMutex_;

    // Owned hosted plugin instance (mutated only under hostLifecycleMutex_ on non-audio threads)
    mutable std::mutex hostLifecycleMutex_;
    std::unique_ptr<juce::AudioPluginInstance> ownedPlugin_;
    std::optional<juce::PluginDescription> hostedDescription_;

    // Lock-free pointer & active-reader count for processBlock()
    std::atomic<juce::AudioPluginInstance*> activePlugin_ { nullptr };
    std::atomic<int> audioBusyCount_ { 0 };

    // Prepared audio config & pre-allocated scratch channels for channel-count mismatches
    std::atomic<double> sampleRate_ { 44100.0 };
    std::atomic<int> blockSize_ { 512 };
    std::atomic<bool> isPrepared_ { false };
    juce::AudioBuffer<float> scratchBuffer_;
    std::atomic<int> lastReportedLatency_ { 0 };

    // Background scanner state
    std::unique_ptr<ScannerThread> scannerThread_;
    std::atomic<bool> isScanning_ { false };
    std::atomic<float> scanProgress_ { 0.0f };
    mutable juce::SpinLock scanNameLock_;
    juce::String currentScanPluginName_;

    // Callbacks
    juce::SpinLock callbackLock_;
    std::function<void (int)> onLatencyChanged_;
    std::function<void (juce::AudioPluginInstance*)> onHostedPluginChanged_;
    std::function<void()> onScanStateChanged_;
};

} // namespace pdc
