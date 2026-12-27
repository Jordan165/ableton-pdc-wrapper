#pragma once

#include <juce_audio_processors/juce_audio_processors.h>
#include <array>
#include <atomic>
#include <functional>

namespace pdc
{

/**
 * Manages a bank of 32 generic automatable parameters ("Map 1" .. "Map 32")
 * exposed by PDC_Wrapper to Ableton Live (Configure-style mapping).
 *
 * When Map Mode is ON, touching any parameter in the hosted plugin binds that
 * parameter to the next available Map slot, updates Ableton's displayed parameter
 * name via updateHostDisplay(), and syncs values bidirectionally.
 *
 * Audio-thread automation dispatch from wrapper slots to hosted parameters is
 * completely lock-free using atomic parameter pointers and quiescent detachment.
 */
class ParameterMapper final : public juce::AudioProcessorParameter::Listener
{
public:
    static constexpr int kNumSlots = 32;

    explicit ParameterMapper (juce::AudioProcessor& ownerProcessor);
    ~ParameterMapper() override;

    ParameterMapper (const ParameterMapper&) = delete;
    ParameterMapper& operator= (const ParameterMapper&) = delete;

    /** Registers all 32 generic Map parameters on the owner AudioProcessor. Call once in ctor. */
    void registerParameters();

    // --- Hosted Plugin Attachment ---

    /** Attaches parameter listeners to a newly loaded hosted plugin (message thread). */
    void attachToHostedPlugin (juce::AudioProcessor* hostedPlugin);

    /** Safely detaches all listeners and clears atomic hosted pointers BEFORE unloading plugin. */
    void detachFromHostedPlugin();

    // --- Map Mode & Slot Control ---

    void setMapModeEnabled (bool enabled) noexcept;
    bool isMapModeEnabled() const noexcept { return mapModeEnabled_.load (std::memory_order_relaxed); }

    /** Manually binds a specific slot [0..31] to a hosted parameter index. Returns true on success. */
    bool bindSlot (int slotIndex, int hostedParamIndex);

    /** Finds the first unmapped slot and binds it to hostedParamIndex. Returns slot index or -1. */
    int bindNextAvailableSlot (int hostedParamIndex);

    /** Clears all 32 parameter mappings and resets display names to "Map 1" .. "Map 32". */
    void clearAllMappings();

    /** Returns count of currently mapped slots (0..32). */
    int getMappedCount() const noexcept;

    /** Returns the hosted parameter index bound to `slotIndex`, or -1 if unmapped. */
    int getHostedParamIndexForSlot (int slotIndex) const noexcept;

    /** Returns the display label currently assigned to `slotIndex`. */
    juce::String getSlotDisplayName (int slotIndex) const;

    /** Optional UI notification callback invoked asynchronously when mappings change. */
    void setOnMappingsChanged (std::function<void()> callback);

    // --- Serialization (.adv preset & Live Set state) ---

    std::unique_ptr<juce::XmlElement> saveMappingsToXml() const;
    void restoreMappingsFromXml (const juce::XmlElement& xml);

    // --- juce::AudioProcessorParameter::Listener overrides ---
    void parameterValueChanged (int parameterIndex, float newValue) override;
    void parameterGestureChanged (int parameterIndex, bool gestureIsStarting) override;

private:
    class MappedSlotParameter;

    void onWrapperSlotChanged (int slotIndex, float newValue) noexcept;
    void notifyHostAndUiAsync();
    int findSlotForHostedParam (int hostedParamIndex) const noexcept;
    void refreshSlotLabel (int slotIndex, juce::AudioProcessorParameter* hostedParam);

    juce::AudioProcessor& owner_;
    std::array<MappedSlotParameter*, kNumSlots> slots_ {};

    std::atomic<bool> mapModeEnabled_ { false };
    std::atomic<int> dispatchBusyCount_ { 0 };

    // Lock-free lookup arrays for audio-thread / automation-thread sync
    std::array<std::atomic<int>, kNumSlots> slotToHostedIndex_;
    std::array<std::atomic<juce::AudioProcessorParameter*>, kNumSlots> slotToHostedParam_;

    // Re-entrancy guard preventing bidirectional feedback loops
    std::atomic<bool> isSyncing_ { false };

    juce::AudioProcessor* hostedPlugin_ = nullptr;
    juce::SpinLock callbackLock_;
    std::function<void()> onMappingsChanged_;
};

} // namespace pdc
