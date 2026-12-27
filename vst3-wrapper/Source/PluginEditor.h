#pragma once

#include "PluginProcessor.h"

#include <juce_gui_basics/juce_gui_basics.h>
#include <memory>

namespace pdc
{

/**
 * Native hosted-plugin editor view with:
 *   - Thin 24px dark top bar ([Load Plugin], [Map (X/32)], PDC status indicator, [Pop-out], [Hide Bar])
 *   - Collapsible 8px hover-reveal strip for 100% native UI focus
 *   - Clean OS DocumentWindow pop-out mode with zero wrapper chrome
 *   - Dynamic childBoundsChanged() resizing matching hostedWidth x (hostedHeight + topBarHeight)
 */
class PDCWrapperAudioProcessorEditor final : public juce::AudioProcessorEditor,
                                             private juce::Timer
{
public:
    static constexpr int kExpandedBarHeight = 24;
    static constexpr int kCollapsedStripHeight = 8;
    static constexpr int kDefaultEmptyWidth = 540;
    static constexpr int kDefaultEmptyHeight = 260;

    explicit PDCWrapperAudioProcessorEditor (PDCWrapperAudioProcessor& processor);
    ~PDCWrapperAudioProcessorEditor() override;

    // juce::Component overrides
    void paint (juce::Graphics& g) override;
    void resized() override;
    void childBoundsChanged (juce::Component* child) override;
    void mouseEnter (const juce::MouseEvent& event) override;
    void mouseExit (const juce::MouseEvent& event) override;
    void mouseMove (const juce::MouseEvent& event) override;

private:
    class TopBarComponent;
    class PopoutHostWindow;

    void timerCallback() override;

    void detachHostedEditor();
    void attachHostedEditor();
    void togglePopoutWindow();
    void reembedFromPopout();
    void toggleBarCollapsed();
    void setHoverRevealed (bool revealed);

    void showPluginBrowserMenu();
    void showMapContextMenu();

    int getLayoutBarHeight() const noexcept;
    void syncEditorWindowSize();
    void updateTopBarReadouts();

    PDCWrapperAudioProcessor& processor_;

    std::unique_ptr<TopBarComponent> topBar_;
    std::unique_ptr<juce::AudioProcessorEditor> hostedEditor_;
    std::unique_ptr<PopoutHostWindow> popoutWindow_;

    bool isBarCollapsed_ = false;
    bool isHoverRevealed_ = false;
    bool isPoppedOut_ = false;
    bool isUpdatingSize_ = false;

    juce::String lastErrorBanner_;

    JUCE_DECLARE_NON_COPYABLE_WITH_LEAK_DETECTOR (PDCWrapperAudioProcessorEditor)
};

} // namespace pdc
