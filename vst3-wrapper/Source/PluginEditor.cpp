#include "PluginEditor.h"

#include <algorithm>
#include <map>

namespace pdc
{

namespace
{
const juce::Colour kBgDark          { 0xff16171b };
const juce::Colour kBarBg           { 0xff1d1f26 };
const juce::Colour kBarBorder       { 0xff2d303b };
const juce::Colour kBtnBg           { 0xff282b35 };
const juce::Colour kBtnHover        { 0xff343846 };
const juce::Colour kTextPrimary     { 0xfff1f3f7 };
const juce::Colour kTextMuted       { 0xff8b90a0 };
const juce::Colour kAccentAmber     { 0xfff59e0b };
const juce::Colour kStatusOnline    { 0xff22c55e };
const juce::Colour kStatusOffline   { 0xff6b7280 };

class RightClickTextButton final : public juce::TextButton
{
public:
    using juce::TextButton::TextButton;
    std::function<void()> onRightClick;

    void mouseUp (const juce::MouseEvent& e) override
    {
        if (e.mods.isPopupMenu() && onRightClick)
        {
            onRightClick();
            return;
        }
        juce::TextButton::mouseUp (e);
    }
};
} // namespace

// =============================================================================
// PopoutHostWindow: Clean Native OS Window Hosting Only the Hosted Plugin UI
// =============================================================================

class PDCWrapperAudioProcessorEditor::PopoutHostWindow final : public juce::DocumentWindow
{
public:
    PopoutHostWindow (const juce::String& title, std::function<void()> onCloseRequested)
        : juce::DocumentWindow (title, kBgDark, juce::DocumentWindow::closeButton | juce::DocumentWindow::minimiseButton),
          onCloseRequested_ (std::move (onCloseRequested))
    {
        setUsingNativeTitleBar (true);
        setResizable (false, false);
        setAlwaysOnTop (true);
    }

    void closeButtonPressed() override
    {
        if (onCloseRequested_)
            onCloseRequested_();
    }

private:
    std::function<void()> onCloseRequested_;
};

// =============================================================================
// TopBarComponent: 24px Dark Top Bar (or 8px Hover-Reveal Strip When Collapsed)
// =============================================================================

class PDCWrapperAudioProcessorEditor::TopBarComponent final : public juce::Component,
                                                              public juce::SettableTooltipClient
{
public:
    TopBarComponent (std::function<void()> onLoadClicked,
                     std::function<void()> onMapToggled,
                     std::function<void()> onMapRightClick,
                     std::function<void()> onPopoutClicked,
                     std::function<void()> onHideBarClicked,
                     std::function<void (bool)> onHoverChanged)
        : onHoverChanged_ (std::move (onHoverChanged))
    {
        // [Load Plugin] button
        styleButton (loadButton_, "Load Plugin...");
        loadButton_.onClick = std::move (onLoadClicked);
        addAndMakeVisible (loadButton_);

        // [Map (0/32)] toggle button (highlights amber when active, right-click clears maps)
        styleButton (mapButton_, "Map (0/32)");
        mapButton_.setClickingTogglesState (true);
        mapButton_.setColour (juce::TextButton::buttonOnColourId, kAccentAmber);
        mapButton_.setColour (juce::TextButton::textColourOnId, juce::Colour (0xff141418));
        mapButton_.setTooltip ("Toggle Map Mode to bind hosted plugin parameters. Right-click to Clear Maps.");
        mapButton_.onClick = std::move (onMapToggled);
        mapButton_.onRightClick = std::move (onMapRightClick);
        addAndMakeVisible (mapButton_);

        // [Pop-out] icon button
        styleButton (popoutButton_, "Pop");
        popoutButton_.setTooltip ("Pop out hosted plugin UI into a clean OS window / re-embed");
        popoutButton_.onClick = std::move (onPopoutClicked);
        addAndMakeVisible (popoutButton_);

        // [Hide Bar] chevron button
        styleButton (hideButton_, "^");
        hideButton_.setTooltip ("Collapse top bar to 8px hover-reveal strip");
        hideButton_.onClick = std::move (onHideBarClicked);
        addAndMakeVisible (hideButton_);

        addMouseListener (this, true);
    }

    void setCollapsedVisual (bool collapsedStripOnly)
    {
        collapsedStripOnly_ = collapsedStripOnly;
        const bool showControls = ! collapsedStripOnly_;
        loadButton_.setVisible (showControls);
        mapButton_.setVisible (showControls);
        popoutButton_.setVisible (showControls);
        hideButton_.setVisible (showControls);
        repaint();
    }

    void setPluginName (const juce::String& name)
    {
        loadButton_.setButtonText (name.isNotEmpty() ? name : "Load Plugin...");
    }

    void setMapState (bool active, int mappedCount)
    {
        mapButton_.setToggleState (active, juce::dontSendNotification);
        mapButton_.setButtonText ("Map (" + juce::String (mappedCount) + "/" + juce::String (ParameterMapper::kNumSlots) + ")");
    }

    void setPopoutState (bool poppedOut, bool hasHostedPlugin)
    {
        popoutButton_.setEnabled (hasHostedPlugin);
        popoutButton_.setButtonText (poppedOut ? "Dock" : "Pop");
        popoutButton_.setColour (juce::TextButton::buttonColourId,
                                 poppedOut ? juce::Colour (0xff3b82f6) : kBtnBg);
    }

    void setCollapseChevron (bool collapsed)
    {
        hideButton_.setButtonText (collapsed ? "v" : "^");
        hideButton_.setTooltip (collapsed ? "Pin top bar open" : "Collapse top bar to 8px hover-reveal strip");
    }

    void setBridgeStatus (bool online, double latencyMs, int bridgeId)
    {
        bridgeOnline_ = online;
        latencyMs_ = latencyMs;
        bridgeId_ = bridgeId;
        setTooltip ("PDC Wrapper Bridge_ID: #" + juce::String (bridgeId_)
                    + (online ? " (Connected to M4L Bridge)" : " (Waiting for PDC_Bridge.amxd on Master)"));
        repaint();
    }

    void paint (juce::Graphics& g) override
    {
        auto bounds = getLocalBounds();
        g.fillAll (kBarBg);

        if (collapsedStripOnly_)
        {
            // Minimal 8px hover-reveal indicator strip with centered subtle grab handle
            g.setColour (kBarBorder);
            g.drawHorizontalLine (bounds.getBottom() - 1, 0.0f, static_cast<float> (bounds.getWidth()));

            const int pillW = 36;
            const int pillH = 3;
            auto pill = juce::Rectangle<int> ((bounds.getWidth() - pillW) / 2,
                                              (bounds.getHeight() - pillH) / 2,
                                              pillW,
                                              pillH);
            g.setColour (bridgeOnline_ ? kStatusOnline.withAlpha (0.75f) : kTextMuted.withAlpha (0.5f));
            g.fillRoundedRectangle (pill.toFloat(), 1.5f);
            return;
        }

        // Bottom hairline divider
        g.setColour (kBarBorder);
        g.drawHorizontalLine (bounds.getBottom() - 1, 0.0f, static_cast<float> (bounds.getWidth()));

        // Draw PDC Status Indicator (green/grey dot + readout) in the status region
        if (! statusArea_.isEmpty())
        {
            auto dotArea = statusArea_.removeFromLeft (12);
            const float dotSize = 7.0f;
            const float dotX = static_cast<float> (dotArea.getCentreX()) - dotSize * 0.5f;
            const float dotY = static_cast<float> (dotArea.getCentreY()) - dotSize * 0.5f;

            g.setColour (bridgeOnline_ ? kStatusOnline : kStatusOffline);
            g.fillEllipse (dotX, dotY, dotSize, dotSize);

            g.setColour (bridgeOnline_ ? kTextPrimary : kTextMuted);
            g.setFont (juce::FontOptions (11.0f, juce::Font::plain));

            juce::String statusText;
            if (bridgeOnline_)
            {
                const juce::String formattedMs = juce::String (latencyMs_, 1);
                statusText = (latencyMs_ > 0.05) ? ("PDC: -" + formattedMs + " ms") : "PDC: 0.0 ms";
            }
            else
            {
                statusText = "Bridge Offline";
            }

            g.drawFittedText (statusText, statusArea_, juce::Justification::centredLeft, 1);
        }
    }

    void resized() override
    {
        auto area = getLocalBounds().reduced (4, 2);
        if (collapsedStripOnly_ || area.getHeight() < 12)
        {
            statusArea_ = {};
            return;
        }

        const int rightHideW = 22;
        const int rightPopW = 40;
        const int mapBtnW = 78;
        const int loadBtnW = juce::jlimit (100, 190, area.getWidth() / 3);

        loadButton_.setBounds (area.removeFromLeft (loadBtnW));
        area.removeFromLeft (4);

        mapButton_.setBounds (area.removeFromLeft (mapBtnW));
        area.removeFromLeft (6);

        hideButton_.setBounds (area.removeFromRight (rightHideW));
        area.removeFromRight (4);

        popoutButton_.setBounds (area.removeFromRight (rightPopW));
        area.removeFromRight (6);

        statusArea_ = area;
    }

    void mouseEnter (const juce::MouseEvent&) override
    {
        if (onHoverChanged_)
            onHoverChanged_ (true);
    }

    void mouseExit (const juce::MouseEvent&) override
    {
        if (! isMouseOver (true) && onHoverChanged_)
            onHoverChanged_ (false);
    }

private:
    static void styleButton (juce::TextButton& btn, const juce::String& text)
    {
        btn.setButtonText (text);
        btn.setColour (juce::TextButton::buttonColourId, kBtnBg);
        btn.setColour (juce::TextButton::buttonOnColourId, kBtnHover);
        btn.setColour (juce::TextButton::textColourOffId, kTextPrimary);
        btn.setColour (juce::TextButton::textColourOnId, kTextPrimary);
        btn.setConnectedEdges (0);
    }

    juce::TextButton loadButton_;
    RightClickTextButton mapButton_;
    juce::TextButton popoutButton_;
    juce::TextButton hideButton_;
    juce::Rectangle<int> statusArea_;

    bool collapsedStripOnly_ = false;
    bool bridgeOnline_ = false;
    double latencyMs_ = 0.0;
    int bridgeId_ = 0;

    std::function<void (bool)> onHoverChanged_;
};

// =============================================================================
// PDCWrapperAudioProcessorEditor Implementation
// =============================================================================

PDCWrapperAudioProcessorEditor::PDCWrapperAudioProcessorEditor (PDCWrapperAudioProcessor& p)
    : AudioProcessorEditor (&p),
      processor_ (p)
{
    topBar_ = std::make_unique<TopBarComponent> (
        [this] { showPluginBrowserMenu(); },
        [this]
        {
            const bool next = ! processor_.getParameterMapper().isMapModeEnabled();
            processor_.getParameterMapper().setMapModeEnabled (next);
            updateTopBarReadouts();
        },
        [this] { showMapContextMenu(); },
        [this] { togglePopoutWindow(); },
        [this] { toggleBarCollapsed(); },
        [this] (bool hovered) { setHoverRevealed (hovered); });

    addAndMakeVisible (*topBar_);

    processor_.setEditorHooks (
        [this] { detachHostedEditor(); },
        [this] { attachHostedEditor(); });

    processor_.getParameterMapper().setOnMappingsChanged ([this]
    {
        updateTopBarReadouts();
    });

    processor_.getHostManager().setOnScanStateChanged ([this]
    {
        repaint();
    });

    attachHostedEditor();
    updateTopBarReadouts();
    startTimerHz (10);
}

PDCWrapperAudioProcessorEditor::~PDCWrapperAudioProcessorEditor()
{
    stopTimer();
    processor_.setEditorHooks ({}, {});
    processor_.getParameterMapper().setOnMappingsChanged ({});
    processor_.getHostManager().setOnScanStateChanged ({});
    detachHostedEditor();
}

int PDCWrapperAudioProcessorEditor::getLayoutBarHeight() const noexcept
{
    return isBarCollapsed_ ? kCollapsedStripHeight : kExpandedBarHeight;
}

void PDCWrapperAudioProcessorEditor::detachHostedEditor()
{
    if (popoutWindow_ != nullptr)
    {
        popoutWindow_->clearContentComponent();
        popoutWindow_.reset();
    }

    if (hostedEditor_ != nullptr)
    {
        removeChildComponent (hostedEditor_.get());
        hostedEditor_.reset();
    }

    isPoppedOut_ = false;
}

void PDCWrapperAudioProcessorEditor::attachHostedEditor()
{
    detachHostedEditor();
    lastErrorBanner_.clear();

    if (auto* hosted = processor_.getHostManager().getHostedPlugin())
    {
        JUCE_BEGIN_IGNORE_WARNINGS_GCC_LIKE ("-Wdeprecated-declarations")
        JUCE_BEGIN_IGNORE_WARNINGS_MSVC (4996)
        auto* rawEditor = hosted->createEditorIfNeeded();
        JUCE_END_IGNORE_WARNINGS_MSVC
        JUCE_END_IGNORE_WARNINGS_GCC_LIKE

        if (rawEditor != nullptr)
        {
            hostedEditor_.reset (rawEditor);
            addAndMakeVisible (*hostedEditor_);
        }
        else
        {
            // Fallback generic editor if a plugin has no custom native GUI
            hostedEditor_ = std::make_unique<juce::GenericAudioProcessorEditor> (*hosted);
            addAndMakeVisible (*hostedEditor_);
        }
    }

    // Keep topBar_ above hostedEditor_ so collapsed hover-reveal renders cleanly on top
    if (topBar_ != nullptr)
        topBar_->toFront (false);

    syncEditorWindowSize();
    updateTopBarReadouts();
    repaint();
}

void PDCWrapperAudioProcessorEditor::togglePopoutWindow()
{
    if (hostedEditor_ == nullptr)
        return;

    if (isPoppedOut_)
    {
        reembedFromPopout();
        return;
    }

    // Move native hosted editor cleanly into an undecorated wrapper-free OS DocumentWindow
    removeChildComponent (hostedEditor_.get());
    isPoppedOut_ = true;

    auto desc = processor_.getHostManager().getHostedPluginDescription();
    const juce::String windowTitle = desc.has_value() ? desc->name : "Hosted Plugin";

    popoutWindow_ = std::make_unique<PopoutHostWindow> (
        windowTitle,
        [this]
        {
            juce::MessageManager::callAsync ([this] { reembedFromPopout(); });
        });

    // DocumentWindow does not take ownership so PDCWrapperAudioProcessorEditor retains safe lifetime control
    popoutWindow_->setContentNonOwned (hostedEditor_.get(), true);
    popoutWindow_->centreWithSize (std::max (200, hostedEditor_->getWidth()),
                                   std::max (120, hostedEditor_->getHeight()));
    popoutWindow_->setVisible (true);

    syncEditorWindowSize();
    updateTopBarReadouts();
    repaint();
}

void PDCWrapperAudioProcessorEditor::reembedFromPopout()
{
    if (! isPoppedOut_)
        return;

    if (popoutWindow_ != nullptr)
    {
        popoutWindow_->clearContentComponent();
        popoutWindow_.reset();
    }

    isPoppedOut_ = false;

    if (hostedEditor_ != nullptr)
    {
        addAndMakeVisible (*hostedEditor_);
        if (topBar_ != nullptr)
            topBar_->toFront (false);
    }

    syncEditorWindowSize();
    updateTopBarReadouts();
    repaint();
}

void PDCWrapperAudioProcessorEditor::toggleBarCollapsed()
{
    isBarCollapsed_ = ! isBarCollapsed_;
    isHoverRevealed_ = false;

    if (topBar_ != nullptr)
    {
        topBar_->setCollapseChevron (isBarCollapsed_);
        topBar_->setCollapsedVisual (isBarCollapsed_);
    }

    syncEditorWindowSize();
}

void PDCWrapperAudioProcessorEditor::setHoverRevealed (bool revealed)
{
    if (! isBarCollapsed_)
        return;

    if (isHoverRevealed_ == revealed)
        return;

    isHoverRevealed_ = revealed;
    if (topBar_ != nullptr)
    {
        topBar_->setCollapsedVisual (! isHoverRevealed_);
        const int visualH = isHoverRevealed_ ? kExpandedBarHeight : kCollapsedStripHeight;
        topBar_->setBounds (0, 0, getWidth(), visualH);
        topBar_->toFront (false);
    }
}

void PDCWrapperAudioProcessorEditor::syncEditorWindowSize()
{
    const juce::ScopedValueSetter<bool> guard (isUpdatingSize_, true);
    const int barH = getLayoutBarHeight();

    if (hostedEditor_ != nullptr && ! isPoppedOut_)
    {
        const int targetW = std::max (340, hostedEditor_->getWidth());
        const int targetH = std::max (120, hostedEditor_->getHeight()) + barH;
        setSize (targetW, targetH);
    }
    else if (isPoppedOut_)
    {
        setSize (380, barH + 56);
    }
    else
    {
        setSize (kDefaultEmptyWidth, kDefaultEmptyHeight);
    }

    resized();
}

void PDCWrapperAudioProcessorEditor::paint (juce::Graphics& g)
{
    g.fillAll (kBgDark);

    const int barH = getLayoutBarHeight();
    auto body = getLocalBounds().withTrimmedTop (barH);

    if (isPoppedOut_)
    {
        g.setColour (kTextMuted);
        g.setFont (juce::FontOptions (12.0f));
        g.drawFittedText ("Hosted plugin UI is open in pop-out window. Click [Dock] to return.",
                          body.reduced (14, 6),
                          juce::Justification::centred,
                          2);
        return;
    }

    if (hostedEditor_ == nullptr)
    {
        auto centerArea = body.reduced (28, 24);
        g.setColour (kTextPrimary);
        g.setFont (juce::FontOptions (16.0f, juce::Font::bold));
        g.drawFittedText ("Universal Ableton PDC Wrapper",
                          centerArea.removeFromTop (28),
                          juce::Justification::centred,
                          1);

        g.setColour (kTextMuted);
        g.setFont (juce::FontOptions (12.0f));
        g.drawFittedText ("Click [Load Plugin...] above to wrap any VST3/AU plugin with live PDC transport compensation.",
                          centerArea.removeFromTop (40),
                          juce::Justification::centred,
                          2);

        const auto& hostMgr = processor_.getHostManager();
        if (hostMgr.isScanning())
        {
            const float progress = hostMgr.getScanProgress();
            auto barRect = centerArea.removeFromTop (14).withSizeKeepingCentre (280, 8).toFloat();
            g.setColour (kBtnBg);
            g.fillRoundedRectangle (barRect, 4.0f);
            g.setColour (kAccentAmber);
            g.fillRoundedRectangle (barRect.withWidth (barRect.getWidth() * juce::jlimit (0.0f, 1.0f, progress)), 4.0f);

            g.setColour (kTextMuted);
            g.setFont (juce::FontOptions (10.5f));
            const juce::String scanName = hostMgr.getCurrentlyScanningPluginName();
            g.drawFittedText ("Scanning: " + (scanName.isNotEmpty() ? scanName : "Searching plugin folders..."),
                              centerArea.removeFromTop (22),
                              juce::Justification::centred,
                              1);
        }
        else
        {
            const int count = hostMgr.getKnownPluginList().getNumTypes();
            g.setColour (kTextMuted);
            g.setFont (juce::FontOptions (11.0f));
            g.drawFittedText (juce::String (count) + " cached plugins  |  Bridge ID #"
                                  + juce::String (processor_.getBridgeId()),
                              centerArea.removeFromTop (24),
                              juce::Justification::centred,
                              1);
        }

        if (lastErrorBanner_.isNotEmpty())
        {
            g.setColour (juce::Colour (0xffef4444));
            g.setFont (juce::FontOptions (11.0f));
            g.drawFittedText (lastErrorBanner_,
                              centerArea.removeFromBottom (26),
                              juce::Justification::centred,
                              2);
        }
    }
}

void PDCWrapperAudioProcessorEditor::resized()
{
    const int layoutBarH = getLayoutBarHeight();
    const int visualBarH = (isBarCollapsed_ && ! isHoverRevealed_)
                               ? kCollapsedStripHeight
                               : kExpandedBarHeight;

    if (topBar_ != nullptr)
        topBar_->setBounds (0, 0, getWidth(), visualBarH);

    if (hostedEditor_ != nullptr && ! isPoppedOut_)
    {
        const juce::ScopedValueSetter<bool> guard (isUpdatingSize_, true);
        hostedEditor_->setTopLeftPosition (0, layoutBarH);
    }
}

void PDCWrapperAudioProcessorEditor::childBoundsChanged (juce::Component* child)
{
    if (isUpdatingSize_ || isPoppedOut_ || child == nullptr || child != hostedEditor_.get())
        return;

    const juce::ScopedValueSetter<bool> guard (isUpdatingSize_, true);
    const int barH = getLayoutBarHeight();
    const int newW = std::max (340, child->getWidth());
    const int newH = std::max (120, child->getHeight()) + barH;

    if (getWidth() != newW || getHeight() != newH)
        setSize (newW, newH);

    if (topBar_ != nullptr)
    {
        const int visualBarH = (isBarCollapsed_ && ! isHoverRevealed_)
                                   ? kCollapsedStripHeight
                                   : kExpandedBarHeight;
        topBar_->setBounds (0, 0, getWidth(), visualBarH);
    }
    child->setTopLeftPosition (0, barH);
}

void PDCWrapperAudioProcessorEditor::mouseEnter (const juce::MouseEvent&) {}
void PDCWrapperAudioProcessorEditor::mouseExit (const juce::MouseEvent&) {}
void PDCWrapperAudioProcessorEditor::mouseMove (const juce::MouseEvent&) {}

void PDCWrapperAudioProcessorEditor::timerCallback()
{
    updateTopBarReadouts();
}

void PDCWrapperAudioProcessorEditor::updateTopBarReadouts()
{
    if (topBar_ == nullptr)
        return;

    const auto& udp = processor_.getUdpReceiver();
    topBar_->setBridgeStatus (udp.isBridgeOnline(), udp.getUpstreamLatencyMs(), udp.getBridgeId());

    const auto& mapper = processor_.getParameterMapper();
    topBar_->setMapState (mapper.isMapModeEnabled(), mapper.getMappedCount());

    auto desc = processor_.getHostManager().getHostedPluginDescription();
    topBar_->setPluginName (desc.has_value() ? desc->name : juce::String());
    topBar_->setPopoutState (isPoppedOut_, hostedEditor_ != nullptr);
}

void PDCWrapperAudioProcessorEditor::showMapContextMenu()
{
    juce::PopupMenu menu;
    const int mappedCount = processor_.getParameterMapper().getMappedCount();
    menu.addSectionHeader ("Parameter Map Bank (" + juce::String (mappedCount) + "/32)");
    menu.addItem (1, "Clear All Maps", mappedCount > 0);

    menu.showMenuAsync (juce::PopupMenu::Options().withTargetComponent (topBar_.get()),
                        [this] (int result)
                        {
                            if (result == 1)
                            {
                                processor_.getParameterMapper().clearAllMappings();
                                updateTopBarReadouts();
                            }
                        });
}

void PDCWrapperAudioProcessorEditor::showPluginBrowserMenu()
{
    juce::PopupMenu menu;

    auto& hostMgr = processor_.getHostManager();
    const bool scanning = hostMgr.isScanning();

    menu.addItem (1, scanning ? "Scanning Plugins..." : "Scan for Plugins...", ! scanning);

    if (hostMgr.getHostedPlugin() != nullptr)
    {
        menu.addItem (2, "Unload Current Plugin");
        menu.addItem (3, "Clear All Parameter Maps", processor_.getParameterMapper().getMappedCount() > 0);
    }

    menu.addSeparator();

    const auto types = hostMgr.getKnownPluginList().getTypes();
    if (types.isEmpty())
    {
        menu.addItem (-1, "(No plugins cached — click Scan for Plugins...)", false);
    }
    else
    {
        // Group plugins cleanly by Manufacturer
        std::map<juce::String, std::vector<int>> byManufacturer;
        for (int i = 0; i < types.size(); ++i)
        {
            const juce::String mfr = types[i].manufacturerName.isNotEmpty()
                                         ? types[i].manufacturerName
                                         : "Other";
            byManufacturer[mfr].push_back (i);
        }

        constexpr int kPluginIdBase = 1000;
        for (const auto& [mfr, indices] : byManufacturer)
        {
            juce::PopupMenu sub;
            for (int idx : indices)
            {
                const auto& desc = types[idx];
                const juce::String label = desc.name + " [" + desc.pluginFormatName + "]";
                sub.addItem (kPluginIdBase + idx, label);
            }
            menu.addSubMenu (mfr, sub);
        }
    }

    menu.showMenuAsync (
        juce::PopupMenu::Options().withTargetComponent (topBar_.get()),
        [this, types] (int result)
        {
            if (result == 1)
            {
                processor_.getHostManager().startBackgroundScan();
                repaint();
            }
            else if (result == 2)
            {
                processor_.unloadHostedPlugin();
            }
            else if (result == 3)
            {
                processor_.getParameterMapper().clearAllMappings();
                updateTopBarReadouts();
            }
            else if (result >= 1000)
            {
                const int idx = result - 1000;
                if (idx >= 0 && idx < types.size())
                {
                    juce::String err;
                    if (! processor_.loadHostedPlugin (types[idx], err))
                    {
                        lastErrorBanner_ = "Failed to load " + types[idx].name + ": " + err;
                        repaint();
                    }
                }
            }
        });
}

} // namespace pdc
