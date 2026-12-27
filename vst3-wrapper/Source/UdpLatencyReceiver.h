#pragma once

#include <juce_core/juce_core.h>
#include <atomic>
#include <cstddef>
#include <cstdint>
#include <mutex>
#include <set>

namespace pdc
{

/**
 * Manages a unique Bridge_ID (1..9999) across all live PDC_Wrapper instances
 * in the host process, listens for /pdc <Bridge_ID> <latency_ms> UDP/OSC
 * packets on 127.0.0.1:47110 with SO_REUSEADDR enabled, and exposes the
 * received upstream latency via lock-free std::atomic<double> for the audio thread.
 */
class UdpLatencyReceiver
{
public:
    static constexpr uint16_t kDefaultPort = 47110;
    static constexpr int kMinBridgeId = 1;
    static constexpr int kMaxBridgeId = 9999;
    static constexpr int64_t kHeartbeatTimeoutMs = 3000;

    explicit UdpLatencyReceiver (uint16_t port = kDefaultPort, int preferredBridgeId = 0);
    ~UdpLatencyReceiver();

    UdpLatencyReceiver (const UdpLatencyReceiver&) = delete;
    UdpLatencyReceiver& operator= (const UdpLatencyReceiver&) = delete;

    // --- Bridge_ID Management (Duplicate Protection) ---

    /** Returns this instance's current unique Bridge_ID (1..9999). */
    int getBridgeId() const noexcept { return bridgeId_.load (std::memory_order_relaxed); }

    /**
     * Attempts to adopt `desiredId` (e.g. during setStateInformation / track duplication).
     * If `desiredId` collides with another live instance in this process, automatically
     * assigns and registers a new unused random ID in [1, 9999].
     * Returns the final active Bridge_ID owned by this instance.
     */
    int claimOrReassignBridgeId (int desiredId);

    // --- Lock-Free Audio-Thread & UI Accessors ---

    /** Lock-free read of the latest upstream PDC latency in milliseconds. */
    double getUpstreamLatencyMs() const noexcept
    {
        return upstreamLatencyMs_.load (std::memory_order_relaxed);
    }

    /** Returns true if a valid heartbeat was received within `timeoutMs` (default 3000ms). */
    bool isBridgeOnline (int64_t timeoutMs = kHeartbeatTimeoutMs) const noexcept;

    /** Returns the millisecond timestamp of the last received packet for this Bridge_ID, or 0. */
    int64_t getLastHeartbeatTimeMs() const noexcept
    {
        return lastHeartbeatTimeMs_.load (std::memory_order_relaxed);
    }

    /** Directly injects a latency reading (primarily for unit tests). */
    void applyIncomingLatency (double latencyMs) noexcept;

    // --- Static Registry Inspection & Packet Parser ---

    static bool isBridgeIdActive (int bridgeId);
    static size_t getActiveBridgeIdCount();

    /**
     * Zero-allocation parser supporting both:
     *   1. Binary OSC 1.0 packets from Max's [udpsend] (address "/pdc", types ,if / ,id / ,ii / ,ff / ,fd, and #bundle)
     *   2. Plain-text ASCII UDP packets: "/pdc <Bridge_ID> <latency_ms>"
     */
    static bool parsePdcPacket (const uint8_t* data, size_t size, int& outBridgeId, double& outLatencyMs) noexcept;

private:
    class SharedPortListener;

    static int allocateUniqueIdLocked (int preferredId);
    static std::mutex& getRegistryMutex();
    static std::set<int>& getActiveIds();

    uint16_t port_ = kDefaultPort;
    std::atomic<int> bridgeId_ { 0 };
    std::atomic<double> upstreamLatencyMs_ { 0.0 };
    std::atomic<int64_t> lastHeartbeatTimeMs_ { 0 };
};

} // namespace pdc
