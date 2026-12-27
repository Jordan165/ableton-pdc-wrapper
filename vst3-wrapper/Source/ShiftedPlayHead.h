#pragma once

#include <juce_audio_basics/juce_audio_basics.h>

namespace pdc
{

/**
 * Lock-free juce::AudioPlayHead proxy that subtracts upstream PDC latency
 * (in samples, seconds, and PPQ beats) from Ableton Live's transport timeline
 * before passing it to the hosted third-party plugin.
 *
 * All methods are real-time safe (zero heap allocations, zero locks).
 */
class ShiftedPlayHead final : public juce::AudioPlayHead
{
public:
    ShiftedPlayHead() = default;
    ~ShiftedPlayHead() override = default;

    /**
     * Fetches the host's current PositionInfo and computes the PDC-shifted timeline.
     * Called on the audio thread at the beginning of processBlock().
     */
    void updateFromHost (const juce::AudioPlayHead* hostPlayHead,
                         double upstreamLatencyMs,
                         double sampleRate) noexcept;

    /**
     * Pure deterministic calculation shifting a PositionInfo backwards by
     * upstreamLatencyMs at the given sampleRate.
     */
    static PositionInfo computeShiftedPosition (const PositionInfo& hostPos,
                                                double upstreamLatencyMs,
                                                double sampleRate) noexcept;

    /** Clears cached position (e.g. when no host PlayHead is provided). */
    void clear() noexcept { hasValidPosition_ = false; }

    // juce::AudioPlayHead overrides
    juce::Optional<PositionInfo> getPosition() const override;
    bool canControlTransport() override { return false; }

private:
    PositionInfo cachedPosition_;
    bool hasValidPosition_ = false;
};

} // namespace pdc
