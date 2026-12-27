#include "ShiftedPlayHead.h"

#include <algorithm>
#include <cmath>
#include <cstdint>

namespace pdc
{

juce::AudioPlayHead::PositionInfo ShiftedPlayHead::computeShiftedPosition (
    const PositionInfo& hostPos,
    double upstreamLatencyMs,
    double sampleRate) noexcept
{
    PositionInfo shifted = hostPos;

    if (! std::isfinite (upstreamLatencyMs) || upstreamLatencyMs <= 0.0)
        return shifted;

    const double latencySeconds = upstreamLatencyMs / 1000.0;

    // 1. Shift timeInSamples
    if (sampleRate > 0.0 && std::isfinite (sampleRate))
    {
        const auto latencySamples = static_cast<int64_t> (std::llround (latencySeconds * sampleRate));
        if (auto hostSamples = shifted.getTimeInSamples())
        {
            const int64_t shiftedSamples = std::max<int64_t> (0, *hostSamples - latencySamples);
            shifted.setTimeInSamples (shiftedSamples);
        }
    }

    // 2. Shift timeInSeconds
    if (auto hostSeconds = shifted.getTimeInSeconds())
    {
        shifted.setTimeInSeconds (std::max (0.0, *hostSeconds - latencySeconds));
    }

    // 3. Shift ppqPosition and keep ppqPositionOfLastBarStart consistent across bar boundaries
    if (auto bpm = shifted.getBpm(); bpm.hasValue() && *bpm > 0.0 && std::isfinite (*bpm))
    {
        const double latencyBeats = latencySeconds * (*bpm / 60.0);

        if (auto hostPpq = shifted.getPpqPosition())
        {
            const double shiftedPpq = std::max (0.0, *hostPpq - latencyBeats);
            shifted.setPpqPosition (shiftedPpq);

            if (auto barStart = shifted.getPpqPositionOfLastBarStart())
            {
                if (*barStart > shiftedPpq)
                {
                    double beatsPerBar = 4.0;
                    if (auto ts = shifted.getTimeSignature();
                        ts.hasValue() && ts->numerator > 0 && ts->denominator > 0)
                    {
                        beatsPerBar = static_cast<double> (ts->numerator)
                                    * (4.0 / static_cast<double> (ts->denominator));
                    }

                    if (beatsPerBar > 0.0)
                    {
                        const double barsBack = std::ceil ((*barStart - shiftedPpq) / beatsPerBar);
                        shifted.setPpqPositionOfLastBarStart (
                            std::max (0.0, *barStart - barsBack * beatsPerBar));
                    }
                }
            }
        }
    }

    return shifted;
}

void ShiftedPlayHead::updateFromHost (const juce::AudioPlayHead* hostPlayHead,
                                      double upstreamLatencyMs,
                                      double sampleRate) noexcept
{
    if (hostPlayHead == nullptr)
    {
        hasValidPosition_ = false;
        return;
    }

    auto hostPos = hostPlayHead->getPosition();
    if (! hostPos.hasValue())
    {
        hasValidPosition_ = false;
        return;
    }

    cachedPosition_ = computeShiftedPosition (*hostPos, upstreamLatencyMs, sampleRate);
    hasValidPosition_ = true;
}

juce::Optional<juce::AudioPlayHead::PositionInfo> ShiftedPlayHead::getPosition() const
{
    if (! hasValidPosition_)
        return juce::nullopt;

    return cachedPosition_;
}

} // namespace pdc
