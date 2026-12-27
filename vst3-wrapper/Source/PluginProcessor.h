#pragma once

#include "ParameterMapper.h"
#include "PluginHostManager.h"
#include "ShiftedPlayHead.h"
#include "UdpLatencyReceiver.h"

#include <juce_audio_processors/juce_audio_processors.h>
#include <atomic>
#include <functional>

namespace pdc
{

/**
 * Main JUCE AudioProcessor for PDC_Wrapper.vst3.
 *
 * Strictly delegates to four decoupled subsystems:
 *   - UdpLatencyReceiver : Unique Bridge_ID (1..9999) + SO_REUSEADDR UDP/OSC listener
 *   - ShiftedPlayHead    : Lock-free AudioPlayHead shifting timeline by upstream PDC
 *   - PluginHostManager  : VST3/AU hosting, background scanner, bus layouts, latency forwarding
 *   - ParameterMapper    : 32 Configure-style Map slots with bidirectional lock-free sync
 */
class PDCWrapperAudioProcessor final : public juce::AudioProcessor
{
public:
    PDCWrapperAudioProcessor();
    ~PDCWrapperAudioProcessor() override;

    // --- juce::AudioProcessor Lifecycle ---
    void prepareToPlay (double sampleRate, int samplesPerBlock) override;
    void releaseResources() override;

    bool isBusesLayoutSupported (const BusesLayout& layouts) const override;

    using juce::AudioProcessor::processBlock;
    void processBlock (juce::AudioBuffer<float>& buffer, juce::MidiBuffer& midiMessages) override;

    // --- Editor ---
    juce::AudioProcessorEditor* createEditor() override;
    bool hasEditor() const override { return true; }

    // --- Plugin Metadata ---
    const juce::String getName() const override { return "PDC_Wrapper"; }
    bool acceptsMidi() const override { return true; }
    bool producesMidi() const override { return true; }
    bool isMidiEffect() const override { return false; }
    double getTailLengthSeconds() const override;

    // --- Programs ---
    int getNumPrograms() override { return 1; }
    int getCurrentProgram() override { return 0; }
    void setCurrentProgram (int) override {}
    const juce::String getProgramName (int) override { return {}; }
    void changeProgramName (int, const juce::String&) override {}

    // --- State Serialization (.adv preset & Ableton Live Set persistence) ---
    void getStateInformation (juce::MemoryBlock& destData) override;
    void setStateInformation (const void* data, int sizeInBytes) override;

    // --- High-Level Hosting Operations (coordinated with Editor & ParameterMapper) ---
    bool loadHostedPlugin (const juce::PluginDescription& description,
                           juce::String& outErrorMessage,
                           const juce::MemoryBlock* stateToRestore = nullptr);
    void unloadHostedPlugin();

    // --- Subsystem Accessors ---
    UdpLatencyReceiver& getUdpReceiver() noexcept { return udpReceiver_; }
    const UdpLatencyReceiver& getUdpReceiver() const noexcept { return udpReceiver_; }

    PluginHostManager& getHostManager() noexcept { return hostManager_; }
    const PluginHostManager& getHostManager() const noexcept { return hostManager_; }

    ParameterMapper& getParameterMapper() noexcept { return parameterMapper_; }
    const ParameterMapper& getParameterMapper() const noexcept { return parameterMapper_; }

    int getBridgeId() const noexcept { return udpReceiver_.getBridgeId(); }

    // --- Editor Lifecycle Hooks ---
    void setEditorHooks (std::function<void()> beforePluginChange,
                         std::function<void()> afterPluginChange);

private:
    class BridgeIdParameter;

    void syncBridgeIdParameterFromReceiver();
    void onBridgeIdParameterChanged (int newDesiredId);

    UdpLatencyReceiver udpReceiver_;
    ShiftedPlayHead shiftedPlayHead_;
    PluginHostManager hostManager_;
    ParameterMapper parameterMapper_;

    BridgeIdParameter* bridgeIdParam_ = nullptr; // owned by AudioProcessor
    std::atomic<bool> isUpdatingBridgeIdParam_ { false };
    std::atomic<double> currentSampleRate_ { 44100.0 };

    juce::SpinLock editorHookLock_;
    std::function<void()> beforePluginChangeHook_;
    std::function<void()> afterPluginChangeHook_;

    JUCE_DECLARE_NON_COPYABLE_WITH_LEAK_DETECTOR (PDCWrapperAudioProcessor)
};

} // namespace pdc
