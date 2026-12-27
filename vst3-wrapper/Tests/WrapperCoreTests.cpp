#include "ParameterMapper.h"
#include "ShiftedPlayHead.h"
#include "UdpLatencyReceiver.h"

#include <juce_audio_processors/juce_audio_processors.h>
#include <juce_core/juce_core.h>

#include <cmath>
#include <cstring>
#include <iostream>
#include <memory>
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
#else
    #include <arpa/inet.h>
    #include <netinet/in.h>
    #include <sys/socket.h>
    #include <unistd.h>
#endif

namespace
{

int gFailures = 0;

void check (bool condition, const char* msg)
{
    if (! condition)
    {
        std::cerr << "FAIL: " << msg << "\n";
        ++gFailures;
    }
}

void checkNear (double actual, double expected, double eps, const char* msg)
{
    if (std::abs (actual - expected) > eps)
    {
        std::cerr << "FAIL: " << msg << " (actual=" << actual << ", expected=" << expected << ")\n";
        ++gFailures;
    }
}

std::vector<uint8_t> buildOscPacketIF (int32_t bridgeId, float latencyMs)
{
    std::vector<uint8_t> pkt;
    // "/pdc\0\0\0\0"
    const uint8_t addr[8] = { '/', 'p', 'd', 'c', 0, 0, 0, 0 };
    const uint8_t tags[4] = { ',', 'i', 'f', 0 };
    pkt.insert (pkt.end(), addr, addr + 8);
    pkt.insert (pkt.end(), tags, tags + 4);

    auto appendBe32 = [&pkt] (uint32_t v)
    {
        pkt.push_back (static_cast<uint8_t> ((v >> 24) & 0xff));
        pkt.push_back (static_cast<uint8_t> ((v >> 16) & 0xff));
        pkt.push_back (static_cast<uint8_t> ((v >> 8) & 0xff));
        pkt.push_back (static_cast<uint8_t> (v & 0xff));
    };

    appendBe32 (static_cast<uint32_t> (bridgeId));
    uint32_t fbits = 0;
    std::memcpy (&fbits, &latencyMs, sizeof (fbits));
    appendBe32 (fbits);
    return pkt;
}

void sendLoopbackUdp (uint16_t port, const uint8_t* data, size_t size)
{
    auto sock = ::socket (AF_INET, SOCK_DGRAM, IPPROTO_UDP);
    sockaddr_in dst {};
    dst.sin_family = AF_INET;
    dst.sin_port = htons (port);
    dst.sin_addr.s_addr = htonl (INADDR_LOOPBACK);
   #if JUCE_WINDOWS
    ::sendto (sock, reinterpret_cast<const char*> (data), static_cast<int> (size), 0,
              reinterpret_cast<const sockaddr*> (&dst), sizeof (dst));
    ::closesocket (sock);
   #else
    ::sendto (sock, reinterpret_cast<const char*> (data), size, 0,
              reinterpret_cast<const sockaddr*> (&dst), sizeof (dst));
    ::close (sock);
   #endif
}

class DummyProcessor final : public juce::AudioProcessor
{
public:
    DummyProcessor() = default;
    const juce::String getName() const override { return "Dummy"; }
    void prepareToPlay (double, int) override {}
    void releaseResources() override {}
    using juce::AudioProcessor::processBlock;
    void processBlock (juce::AudioBuffer<float>&, juce::MidiBuffer&) override {}
    juce::AudioProcessorEditor* createEditor() override { return nullptr; }
    bool hasEditor() const override { return false; }
    bool acceptsMidi() const override { return false; }
    bool producesMidi() const override { return false; }
    double getTailLengthSeconds() const override { return 0.0; }
    int getNumPrograms() override { return 1; }
    int getCurrentProgram() override { return 0; }
    void setCurrentProgram (int) override {}
    const juce::String getProgramName (int) override { return {}; }
    void changeProgramName (int, const juce::String&) override {}
    void getStateInformation (juce::MemoryBlock&) override {}
    void setStateInformation (const void*, int) override {}
};

void testBridgeIdCollisionAndLifecycle()
{
    constexpr uint16_t testPort = 47118;
    const size_t baseCount = pdc::UdpLatencyReceiver::getActiveBridgeIdCount();

    {
        pdc::UdpLatencyReceiver r1 (testPort, 4242);
        check (r1.getBridgeId() == 4242, "Preferred Bridge_ID 4242 should be granted");
        check (pdc::UdpLatencyReceiver::isBridgeIdActive (4242), "ID 4242 should be registered active");

        // Second instance requesting same ID (simulates Ctrl+D / Cmd+D duplication)
        pdc::UdpLatencyReceiver r2 (testPort, 0);
        const int reassigned = r2.claimOrReassignBridgeId (4242);
        check (reassigned != 4242, "Colliding Bridge_ID 4242 must be reassigned to a new unique ID");
        check (reassigned >= 1 && reassigned <= 9999, "Reassigned ID must be in [1, 9999]");
        check (r2.getBridgeId() == reassigned, "Receiver must store reassigned ID");
        check (pdc::UdpLatencyReceiver::getActiveBridgeIdCount() == baseCount + 2,
               "Two live receivers must occupy 2 active IDs");
    }

    check (! pdc::UdpLatencyReceiver::isBridgeIdActive (4242), "Destructor must release Bridge_ID 4242");
    check (pdc::UdpLatencyReceiver::getActiveBridgeIdCount() == baseCount,
           "Active Bridge_ID count must return to baseline after destruction");
}

void testOscParsingAndLiveUdpDispatch()
{
    // Unit-test binary OSC parser
    auto osc = buildOscPacketIF (1234, 37.25f);
    int id = 0;
    double ms = 0.0;
    check (pdc::UdpLatencyReceiver::parsePdcPacket (osc.data(), osc.size(), id, ms),
           "OSC ,if packet must parse");
    check (id == 1234, "OSC parsed ID must equal 1234");
    checkNear (ms, 37.25, 1e-4, "OSC parsed latency must equal 37.25 ms");

    // Unit-test plain-text ASCII fallback parser
    const char* ascii = "/pdc 5678 19.875\n";
    check (pdc::UdpLatencyReceiver::parsePdcPacket (
               reinterpret_cast<const uint8_t*> (ascii), std::strlen (ascii), id, ms),
           "ASCII /pdc packet must parse");
    check (id == 5678, "ASCII parsed ID must equal 5678");
    checkNear (ms, 19.875, 1e-6, "ASCII parsed latency must equal 19.875 ms");

    // Live loopback UDP multi-instance dispatch on shared SO_REUSEADDR port
    constexpr uint16_t livePort = 47119;
    pdc::UdpLatencyReceiver instA (livePort, 2001);
    pdc::UdpLatencyReceiver instB (livePort, 2002);

    // Give background thread a brief moment to bind
    juce::Thread::sleep (80);

    auto pktA = buildOscPacketIF (2001, 24.5f);
    auto pktB = buildOscPacketIF (2002, 61.25f);
    for (int i = 0; i < 3; ++i)
    {
        sendLoopbackUdp (livePort, pktA.data(), pktA.size());
        sendLoopbackUdp (livePort, pktB.data(), pktB.size());
        juce::Thread::sleep (30);
    }

    check (instA.isBridgeOnline(), "Instance A should report online after UDP heartbeat");
    check (instB.isBridgeOnline(), "Instance B should report online after UDP heartbeat");
    checkNear (instA.getUpstreamLatencyMs(), 24.5, 1e-3, "Instance A must receive 24.5 ms");
    checkNear (instB.getUpstreamLatencyMs(), 61.25, 1e-3, "Instance B must receive 61.25 ms");
}

void testShiftedPlayHeadMath()
{
    juce::AudioPlayHead::PositionInfo hostPos;
    hostPos.setTimeInSamples (48000);          // 1.000 s at 48 kHz
    hostPos.setTimeInSeconds (1.0);
    hostPos.setBpm (120.0);                    // 2 beats/sec -> 500 ms per beat
    hostPos.setPpqPosition (4.05);             // Just past bar 2 start (bar 2 starts at PPQ 4.0)
    hostPos.setPpqPositionOfLastBarStart (4.0);
    hostPos.setTimeSignature (juce::AudioPlayHead::TimeSignature { 4, 4 });

    // Shift back by 50 ms (= 2400 samples at 48 kHz, = 0.1 beats at 120 BPM)
    auto shifted = pdc::ShiftedPlayHead::computeShiftedPosition (hostPos, 50.0, 48000.0);

    check (shifted.getTimeInSamples().hasValue() && *shifted.getTimeInSamples() == 45600,
           "timeInSamples must shift by 2400 samples (48000 - 2400 = 45600)");
    check (shifted.getTimeInSeconds().hasValue(), "timeInSeconds must be present");
    checkNear (*shifted.getTimeInSeconds(), 0.95, 1e-6, "timeInSeconds must equal 0.95");
    check (shifted.getPpqPosition().hasValue(), "ppqPosition must be present");
    checkNear (*shifted.getPpqPosition(), 3.95, 1e-6, "ppqPosition must shift by 0.1 beats (4.05 -> 3.95)");
    check (shifted.getPpqPositionOfLastBarStart().hasValue(), "ppqPositionOfLastBarStart must be present");
    checkNear (*shifted.getPpqPositionOfLastBarStart(), 0.0, 1e-6,
               "ppqPositionOfLastBarStart must step back one bar (4.0 -> 0.0) when shifted PPQ crosses bar boundary");

    // Verify zero clamping when latency exceeds current timeline position
    auto clamped = pdc::ShiftedPlayHead::computeShiftedPosition (hostPos, 5000.0, 48000.0);
    check (*clamped.getTimeInSamples() == 0, "Shifted samples must clamp at 0");
    checkNear (*clamped.getPpqPosition(), 0.0, 1e-9, "Shifted PPQ must clamp at 0.0");
}

void testParameterMapperBidirectionalAndSerialization()
{
    DummyProcessor wrapperProc;
    pdc::ParameterMapper mapper (wrapperProc);
    mapper.registerParameters();

    check (wrapperProc.getParameters().size() == 32, "ParameterMapper must register 32 Map slots");
    check (mapper.getSlotDisplayName (0) == "Map 1", "Unmapped slot 0 must be named 'Map 1'");

    // Create a mock hosted plugin with 2 parameters
    DummyProcessor hostedProc;
    auto* cutoffParam = new juce::AudioParameterFloat (juce::ParameterID { "cutoff", 1 }, "Filter Cutoff", 0.0f, 1.0f, 0.25f);
    auto* resoParam = new juce::AudioParameterFloat (juce::ParameterID { "reso", 1 }, "Resonance", 0.0f, 1.0f, 0.5f);
    hostedProc.addParameter (cutoffParam);
    hostedProc.addParameter (resoParam);

    mapper.attachToHostedPlugin (&hostedProc);
    mapper.setMapModeEnabled (true);

    // Simulate user twisting "Filter Cutoff" in hosted plugin UI
    cutoffParam->setValueNotifyingHost (0.75f);

    check (mapper.getMappedCount() == 1, "Touching hosted param in Map Mode must bind slot 0");
    check (mapper.getHostedParamIndexForSlot (0) == 0, "Slot 0 must point to hosted param 0");
    check (mapper.getSlotDisplayName (0) == "Filter Cutoff", "Slot 0 display name must mirror hosted param name");
    checkNear (wrapperProc.getParameters()[0]->getValue(), 0.75f, 1e-5,
               "Wrapper Map 1 value must sync to 0.75 from hosted plugin");

    // Turn Map Mode OFF and verify reverse sync (Ableton automation -> Hosted plugin)
    mapper.setMapModeEnabled (false);
    wrapperProc.getParameters()[0]->setValueNotifyingHost (0.33f);
    checkNear (cutoffParam->get(), 0.33f, 1e-5,
               "Automating wrapper Map 1 must forward 0.33 to hosted Cutoff param");

    // Verify unmapped param does NOT auto-bind while Map Mode is OFF
    resoParam->setValueNotifyingHost (0.9f);
    check (mapper.getMappedCount() == 1, "Unmapped param must not auto-bind while Map Mode is OFF");

    // Verify XML serialization & restore
    auto xml = mapper.saveMappingsToXml();
    check (xml != nullptr, "saveMappingsToXml must return valid XML");

    mapper.clearAllMappings();
    check (mapper.getMappedCount() == 0, "clearAllMappings must reset mapped count to 0");
    check (mapper.getSlotDisplayName (0) == "Map 1", "clearAllMappings must restore default name 'Map 1'");

    mapper.restoreMappingsFromXml (*xml);
    check (mapper.getMappedCount() == 1, "restoreMappingsFromXml must restore 1 mapping");
    check (mapper.getHostedParamIndexForSlot (0) == 0, "Restored slot 0 must point to hosted param 0");
    check (mapper.getSlotDisplayName (0) == "Filter Cutoff", "Restored slot 0 must have name 'Filter Cutoff'");

    mapper.detachFromHostedPlugin();
}

} // namespace

int main()
{
    testBridgeIdCollisionAndLifecycle();
    testOscParsingAndLiveUdpDispatch();
    testShiftedPlayHeadMath();
    testParameterMapperBidirectionalAndSerialization();

    if (gFailures > 0)
    {
        std::cerr << gFailures << " test assertion(s) failed.\n";
        return 1;
    }

    std::cout << "PASS: All PDC_Wrapper C++ core tests passed!\n";
    return 0;
}
