#include "UdpLatencyReceiver.h"

#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <cstring>
#include <map>
#include <memory>
#include <random>
#include <vector>

#if JUCE_WINDOWS
    #ifndef NOMINMAX
        #define NOMINMAX
    #endif
    #ifndef WIN32_LEAN_AND_MEAN
        #define WIN32_LEAN_AND_MEAN
    #endif
    #include <winsock2.h>
    #include <ws2tcpip.h>
    using NativeSocket = SOCKET;
    static constexpr NativeSocket kInvalidSocket = INVALID_SOCKET;
    static inline void closeNativeSocket (NativeSocket s) { ::closesocket (s); }
#else
    #include <arpa/inet.h>
    #include <netinet/in.h>
    #include <poll.h>
    #include <sys/socket.h>
    #include <unistd.h>
    using NativeSocket = int;
    static constexpr NativeSocket kInvalidSocket = -1;
    static inline void closeNativeSocket (NativeSocket s) { ::close (s); }
#endif

namespace pdc
{

namespace
{

#if JUCE_WINDOWS
struct WinsockInitializer
{
    WinsockInitializer()
    {
        WSADATA wsa {};
        ::WSAStartup (MAKEWORD (2, 2), &wsa);
    }
    ~WinsockInitializer()
    {
        ::WSACleanup();
    }
};

void ensureWinsockInitialized()
{
    static WinsockInitializer init;
}
#else
void ensureWinsockInitialized() {}
#endif

inline uint32_t readBigEndianU32 (const uint8_t* ptr) noexcept
{
    return (static_cast<uint32_t> (ptr[0]) << 24)
         | (static_cast<uint32_t> (ptr[1]) << 16)
         | (static_cast<uint32_t> (ptr[2]) << 8)
         | static_cast<uint32_t> (ptr[3]);
}

inline uint64_t readBigEndianU64 (const uint8_t* ptr) noexcept
{
    return (static_cast<uint64_t> (readBigEndianU32 (ptr)) << 32)
         | static_cast<uint64_t> (readBigEndianU32 (ptr + 4));
}

inline float readBigEndianFloat (const uint8_t* ptr) noexcept
{
    const uint32_t bits = readBigEndianU32 (ptr);
    float value = 0.0f;
    std::memcpy (&value, &bits, sizeof (value));
    return value;
}

inline double readBigEndianDouble (const uint8_t* ptr) noexcept
{
    const uint64_t bits = readBigEndianU64 (ptr);
    double value = 0.0;
    std::memcpy (&value, &bits, sizeof (value));
    return value;
}

inline size_t align4 (size_t offset) noexcept
{
    return (offset + 3u) & ~size_t (3u);
}

bool parseOscMessage (const uint8_t* data, size_t size, int& outBridgeId, double& outLatencyMs) noexcept
{
    // Minimum "/pdc\0\0\0\0" (8) + ",if\0" (4) + 2*4 bytes = 20 bytes
    if (size < 20)
        return false;

    // Verify address pattern == "/pdc" with null termination
    if (std::memcmp (data, "/pdc\0", 5) != 0)
        return false;

    size_t pos = 8; // "/pdc" + null padded to 4-byte boundary = 8 bytes
    if (pos >= size || data[pos] != ',')
        return false;

    // Locate end of type-tag string
    size_t tagEnd = pos;
    while (tagEnd < size && data[tagEnd] != '\0')
        ++tagEnd;

    if (tagEnd >= size)
        return false;

    const size_t numArgs = tagEnd - (pos + 1);
    if (numArgs < 2)
        return false;

    const char tag0 = static_cast<char> (data[pos + 1]);
    const char tag1 = static_cast<char> (data[pos + 2]);

    pos = align4 (tagEnd + 1);

    // Argument 0: Bridge_ID (int32 or float32)
    int parsedId = 0;
    if (tag0 == 'i')
    {
        if (pos + 4 > size)
            return false;
        parsedId = static_cast<int> (static_cast<int32_t> (readBigEndianU32 (data + pos)));
        pos += 4;
    }
    else if (tag0 == 'f')
    {
        if (pos + 4 > size)
            return false;
        parsedId = static_cast<int> (std::lround (readBigEndianFloat (data + pos)));
        pos += 4;
    }
    else
    {
        return false;
    }

    // Argument 1: latency_ms (float32, float64, or int32)
    double parsedLatency = 0.0;
    if (tag1 == 'f')
    {
        if (pos + 4 > size)
            return false;
        parsedLatency = static_cast<double> (readBigEndianFloat (data + pos));
    }
    else if (tag1 == 'd')
    {
        if (pos + 8 > size)
            return false;
        parsedLatency = readBigEndianDouble (data + pos);
    }
    else if (tag1 == 'i')
    {
        if (pos + 4 > size)
            return false;
        parsedLatency = static_cast<double> (static_cast<int32_t> (readBigEndianU32 (data + pos)));
    }
    else
    {
        return false;
    }

    if (parsedId < UdpLatencyReceiver::kMinBridgeId || parsedId > UdpLatencyReceiver::kMaxBridgeId)
        return false;
    if (! std::isfinite (parsedLatency))
        return false;

    outBridgeId = parsedId;
    outLatencyMs = std::max (0.0, parsedLatency);
    return true;
}

bool parseAsciiMessage (const uint8_t* data, size_t size, int& outBridgeId, double& outLatencyMs) noexcept
{
    if (size < 8 || size >= 128)
        return false;

    // Expect "/pdc <id> <latency_ms>"
    if (std::memcmp (data, "/pdc ", 5) != 0)
        return false;

    char buf[128];
    std::memcpy (buf, data, size);
    buf[size] = '\0';

    const char* p = buf + 5;
    char* endId = nullptr;
    const long idVal = std::strtol (p, &endId, 10);
    if (endId == p || (*endId != ' ' && *endId != '\t'))
        return false;

    char* endLatency = nullptr;
    const double latencyVal = std::strtod (endId, &endLatency);
    if (endLatency == endId || ! std::isfinite (latencyVal))
        return false;

    if (idVal < UdpLatencyReceiver::kMinBridgeId || idVal > UdpLatencyReceiver::kMaxBridgeId)
        return false;

    outBridgeId = static_cast<int> (idVal);
    outLatencyMs = std::max (0.0, latencyVal);
    return true;
}

} // namespace

// =============================================================================
// Process-Wide Shared Port Listener (SO_REUSEADDR + Zero Packet Loss Multi-Instance)
// =============================================================================

class UdpLatencyReceiver::SharedPortListener : public juce::Thread
{
public:
    explicit SharedPortListener (uint16_t port)
        : juce::Thread ("PDC_UDP_Listener_" + juce::String (port)),
          port_ (port)
    {
        ensureWinsockInitialized();
        startThread (juce::Thread::Priority::normal);
    }

    ~SharedPortListener() override
    {
        signalThreadShouldExit();
        closeSocketSafe();
        stopThread (1000);
    }

    void addSubscriber (UdpLatencyReceiver* receiver)
    {
        std::lock_guard<std::mutex> lock (subscribersMutex_);
        if (std::find (subscribers_.begin(), subscribers_.end(), receiver) == subscribers_.end())
            subscribers_.push_back (receiver);
    }

    size_t removeSubscriber (UdpLatencyReceiver* receiver)
    {
        std::lock_guard<std::mutex> lock (subscribersMutex_);
        subscribers_.erase (std::remove (subscribers_.begin(), subscribers_.end(), receiver),
                            subscribers_.end());
        return subscribers_.size();
    }

    static std::shared_ptr<SharedPortListener> acquire (uint16_t port, UdpLatencyReceiver* receiver)
    {
        std::lock_guard<std::mutex> lock (getHubMutex());
        auto& map = getHubMap();
        auto it = map.find (port);
        std::shared_ptr<SharedPortListener> listener;

        if (it != map.end())
            listener = it->second.lock();

        if (! listener)
        {
            listener = std::make_shared<SharedPortListener> (port);
            map[port] = listener;
        }

        listener->addSubscriber (receiver);
        return listener;
    }

    static void release (uint16_t port, UdpLatencyReceiver* receiver)
    {
        std::shared_ptr<SharedPortListener> holder;
        {
            std::lock_guard<std::mutex> lock (getHubMutex());
            auto& map = getHubMap();
            auto it = map.find (port);
            if (it != map.end())
            {
                holder = it->second.lock();
                if (holder && holder->removeSubscriber (receiver) == 0)
                    map.erase (it);
            }
        }
        // holder is destroyed outside hub mutex if this was the last subscriber
    }

private:
    static std::mutex& getHubMutex()
    {
        static std::mutex m;
        return m;
    }

    static std::map<uint16_t, std::weak_ptr<SharedPortListener>>& getHubMap()
    {
        static std::map<uint16_t, std::weak_ptr<SharedPortListener>> m;
        return m;
    }

    bool openAndBindSocket()
    {
        NativeSocket s = ::socket (AF_INET, SOCK_DGRAM, IPPROTO_UDP);
        if (s == kInvalidSocket)
            return false;

        int reuse = 1;
        ::setsockopt (s, SOL_SOCKET, SO_REUSEADDR,
                      reinterpret_cast<const char*> (&reuse), sizeof (reuse));

       #if defined (SO_REUSEPORT) && ! JUCE_WINDOWS
        ::setsockopt (s, SOL_SOCKET, SO_REUSEPORT,
                      reinterpret_cast<const char*> (&reuse), sizeof (reuse));
       #endif

        sockaddr_in addr {};
        addr.sin_family = AF_INET;
        addr.sin_port = htons (port_);
        addr.sin_addr.s_addr = htonl (INADDR_LOOPBACK); // 127.0.0.1

        if (::bind (s, reinterpret_cast<const sockaddr*> (&addr), sizeof (addr)) != 0)
        {
            closeNativeSocket (s);
            return false;
        }

        std::lock_guard<std::mutex> lock (socketMutex_);
        socket_ = s;
        return true;
    }

    void closeSocketSafe()
    {
        std::lock_guard<std::mutex> lock (socketMutex_);
        if (socket_ != kInvalidSocket)
        {
            closeNativeSocket (socket_);
            socket_ = kInvalidSocket;
        }
    }

    void dispatchPacket (const uint8_t* data, size_t bytesRead)
    {
        // Handle OSC #bundle containing multiple /pdc messages
        if (bytesRead >= 20 && std::memcmp (data, "#bundle\0", 8) == 0)
        {
            size_t offset = 16; // "#bundle\0" (8) + timetag (8)
            while (offset + 4 <= bytesRead)
            {
                const uint32_t elemSize = readBigEndianU32 (data + offset);
                offset += 4;
                if (elemSize == 0 || offset + elemSize > bytesRead)
                    break;
                dispatchPacket (data + offset, elemSize);
                offset += elemSize;
            }
            return;
        }

        int targetId = 0;
        double latencyMs = 0.0;
        if (! UdpLatencyReceiver::parsePdcPacket (data, bytesRead, targetId, latencyMs))
            return;

        std::lock_guard<std::mutex> lock (subscribersMutex_);
        for (auto* sub : subscribers_)
        {
            if (sub != nullptr && sub->getBridgeId() == targetId)
                sub->applyIncomingLatency (latencyMs);
        }
    }

    void run() override
    {
        uint8_t buffer[1024];

        while (! threadShouldExit())
        {
            if (socket_ == kInvalidSocket)
            {
                if (! openAndBindSocket())
                {
                    wait (250);
                    continue;
                }
            }

            NativeSocket currentSocket = kInvalidSocket;
            {
                std::lock_guard<std::mutex> lock (socketMutex_);
                currentSocket = socket_;
            }

            if (currentSocket == kInvalidSocket)
                continue;

            bool hasData = false;
           #if JUCE_WINDOWS
            fd_set readSet;
            FD_ZERO (&readSet);
            FD_SET (currentSocket, &readSet);
            timeval tv {};
            tv.tv_sec = 0;
            tv.tv_usec = 50000; // 50ms timeout for clean shutdown
            const int ready = ::select (0, &readSet, nullptr, nullptr, &tv);
            hasData = (ready > 0 && FD_ISSET (currentSocket, &readSet));
           #else
            pollfd pfd {};
            pfd.fd = currentSocket;
            pfd.events = POLLIN;
            const int ready = ::poll (&pfd, 1, 50);
            hasData = (ready > 0 && (pfd.revents & POLLIN) != 0);
           #endif

            if (! hasData || threadShouldExit())
                continue;

            const auto bytesRead = ::recvfrom (currentSocket,
                                               reinterpret_cast<char*> (buffer),
                                               sizeof (buffer),
                                               0,
                                               nullptr,
                                               nullptr);

            if (bytesRead > 0)
                dispatchPacket (buffer, static_cast<size_t> (bytesRead));
        }

        closeSocketSafe();
    }

    uint16_t port_;
    std::mutex socketMutex_;
    NativeSocket socket_ = kInvalidSocket;
    std::mutex subscribersMutex_;
    std::vector<UdpLatencyReceiver*> subscribers_;
};

// Keep one shared_ptr per UdpLatencyReceiver without exposing SharedPortListener in the header.
namespace
{
struct ListenerStore
{
    std::mutex mutex;
    std::map<const UdpLatencyReceiver*, std::shared_ptr<void>> handles;
};

ListenerStore& getListenerStore()
{
    static ListenerStore store;
    return store;
}
} // namespace

// =============================================================================
// UdpLatencyReceiver Implementation
// =============================================================================

std::mutex& UdpLatencyReceiver::getRegistryMutex()
{
    static std::mutex m;
    return m;
}

std::set<int>& UdpLatencyReceiver::getActiveIds()
{
    static std::set<int> ids;
    return ids;
}

int UdpLatencyReceiver::allocateUniqueIdLocked (int preferredId)
{
    auto& active = getActiveIds();

    if (preferredId >= kMinBridgeId && preferredId <= kMaxBridgeId && active.count (preferredId) == 0)
    {
        active.insert (preferredId);
        return preferredId;
    }

    static thread_local std::mt19937 rng (std::random_device {}());
    std::uniform_int_distribution<int> dist (kMinBridgeId, kMaxBridgeId);

    for (int attempt = 0; attempt < 64; ++attempt)
    {
        const int candidate = dist (rng);
        if (active.count (candidate) == 0)
        {
            active.insert (candidate);
            return candidate;
        }
    }

    // Deterministic fallback scan if the ID space is densely populated
    for (int candidate = kMinBridgeId; candidate <= kMaxBridgeId; ++candidate)
    {
        if (active.count (candidate) == 0)
        {
            active.insert (candidate);
            return candidate;
        }
    }

    return kMinBridgeId;
}

UdpLatencyReceiver::UdpLatencyReceiver (uint16_t port, int preferredBridgeId)
    : port_ (port)
{
    int assignedId = kMinBridgeId;
    {
        std::lock_guard<std::mutex> lock (getRegistryMutex());
        assignedId = allocateUniqueIdLocked (preferredBridgeId);
    }
    bridgeId_.store (assignedId, std::memory_order_relaxed);

    auto listener = SharedPortListener::acquire (port_, this);
    {
        auto& store = getListenerStore();
        std::lock_guard<std::mutex> lock (store.mutex);
        store.handles[this] = std::move (listener);
    }
}

UdpLatencyReceiver::~UdpLatencyReceiver()
{
    SharedPortListener::release (port_, this);
    {
        auto& store = getListenerStore();
        std::lock_guard<std::mutex> lock (store.mutex);
        store.handles.erase (this);
    }

    const int ownedId = bridgeId_.load (std::memory_order_relaxed);
    std::lock_guard<std::mutex> lock (getRegistryMutex());
    getActiveIds().erase (ownedId);
}

int UdpLatencyReceiver::claimOrReassignBridgeId (int desiredId)
{
    int finalId = kMinBridgeId;
    {
        std::lock_guard<std::mutex> lock (getRegistryMutex());
        auto& active = getActiveIds();
        const int currentId = bridgeId_.load (std::memory_order_relaxed);

        if (desiredId >= kMinBridgeId && desiredId <= kMaxBridgeId)
        {
            if (desiredId == currentId)
            {
                active.insert (currentId);
                finalId = currentId;
            }
            else if (active.count (desiredId) == 0)
            {
                active.erase (currentId);
                active.insert (desiredId);
                finalId = desiredId;
            }
            else
            {
                // Collision detected (e.g. duplicated track / plugin with Ctrl+D / Cmd+D).
                // Keep our existing unique ID if valid, or allocate a brand-new unused ID.
                active.erase (currentId);
                finalId = allocateUniqueIdLocked (0);
            }
        }
        else
        {
            if (currentId >= kMinBridgeId && currentId <= kMaxBridgeId && active.count (currentId) > 0)
            {
                finalId = currentId;
            }
            else
            {
                active.erase (currentId);
                finalId = allocateUniqueIdLocked (0);
            }
        }
    }

    if (finalId != bridgeId_.exchange (finalId, std::memory_order_relaxed))
    {
        // Reset stale latency until the M4L Bridge sends an update for the new ID
        upstreamLatencyMs_.store (0.0, std::memory_order_relaxed);
        lastHeartbeatTimeMs_.store (0, std::memory_order_relaxed);
    }

    return finalId;
}

bool UdpLatencyReceiver::isBridgeOnline (int64_t timeoutMs) const noexcept
{
    const int64_t lastMs = lastHeartbeatTimeMs_.load (std::memory_order_relaxed);
    if (lastMs <= 0)
        return false;

    const int64_t nowMs = static_cast<int64_t> (juce::Time::getMillisecondCounter());
    return (nowMs - lastMs) <= timeoutMs;
}

void UdpLatencyReceiver::applyIncomingLatency (double latencyMs) noexcept
{
    if (! std::isfinite (latencyMs))
        return;

    upstreamLatencyMs_.store (std::max (0.0, latencyMs), std::memory_order_relaxed);
    lastHeartbeatTimeMs_.store (static_cast<int64_t> (juce::Time::getMillisecondCounter()),
                                std::memory_order_relaxed);
}

bool UdpLatencyReceiver::isBridgeIdActive (int bridgeId)
{
    std::lock_guard<std::mutex> lock (getRegistryMutex());
    return getActiveIds().count (bridgeId) > 0;
}

size_t UdpLatencyReceiver::getActiveBridgeIdCount()
{
    std::lock_guard<std::mutex> lock (getRegistryMutex());
    return getActiveIds().size();
}

bool UdpLatencyReceiver::parsePdcPacket (const uint8_t* data, size_t size,
                                         int& outBridgeId, double& outLatencyMs) noexcept
{
    if (data == nullptr || size == 0)
        return false;

    if (parseOscMessage (data, size, outBridgeId, outLatencyMs))
        return true;

    return parseAsciiMessage (data, size, outBridgeId, outLatencyMs);
}

} // namespace pdc
