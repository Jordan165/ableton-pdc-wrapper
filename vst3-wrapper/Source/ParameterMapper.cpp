#include "ParameterMapper.h"

#include <algorithm>

namespace pdc
{

// =============================================================================
// MappedSlotParameter: AudioParameterFloat with Dynamic Host-Visible Name
// =============================================================================

class ParameterMapper::MappedSlotParameter final : public juce::AudioParameterFloat
{
public:
    MappedSlotParameter (ParameterMapper& mapper, int slotIndex)
        : juce::AudioParameterFloat (
              juce::ParameterID { "map_" + juce::String (slotIndex + 1), 1 },
              "Map " + juce::String (slotIndex + 1),
              juce::NormalisableRange<float> (0.0f, 1.0f, 0.0f),
              0.0f),
          mapper_ (mapper),
          slotIndex_ (slotIndex),
          defaultName_ ("Map " + juce::String (slotIndex + 1))
    {
    }

    void setDynamicName (const juce::String& newName)
    {
        const juce::SpinLock::ScopedLockType lock (nameLock_);
        dynamicName_ = newName;
    }

    void clearDynamicName()
    {
        const juce::SpinLock::ScopedLockType lock (nameLock_);
        dynamicName_.clear();
    }

    juce::String getCurrentDisplayName() const
    {
        const juce::SpinLock::ScopedLockType lock (nameLock_);
        return dynamicName_.isNotEmpty() ? dynamicName_ : defaultName_;
    }

    juce::String getName (int maximumStringLength) const override
    {
        return getCurrentDisplayName().substring (0, maximumStringLength);
    }

    juce::String getText (float normalisedValue, int maximumStringLength) const override
    {
        // Forward formatted text from hosted parameter when mapped
        if (auto* hosted = mapper_.slotToHostedParam_[static_cast<size_t> (slotIndex_)].load (std::memory_order_acquire))
            return hosted->getText (normalisedValue, maximumStringLength);

        return juce::String (normalisedValue, 3).substring (0, maximumStringLength);
    }

protected:
    void valueChanged (float newValue) override
    {
        mapper_.onWrapperSlotChanged (slotIndex_, newValue);
    }

private:
    ParameterMapper& mapper_;
    int slotIndex_;
    juce::String defaultName_;
    mutable juce::SpinLock nameLock_;
    juce::String dynamicName_;
};

// =============================================================================
// ParameterMapper Implementation
// =============================================================================

ParameterMapper::ParameterMapper (juce::AudioProcessor& ownerProcessor)
    : owner_ (ownerProcessor)
{
    for (int i = 0; i < kNumSlots; ++i)
    {
        slotToHostedIndex_[static_cast<size_t> (i)].store (-1, std::memory_order_relaxed);
        slotToHostedParam_[static_cast<size_t> (i)].store (nullptr, std::memory_order_relaxed);
    }
}

ParameterMapper::~ParameterMapper()
{
    detachFromHostedPlugin();
}

void ParameterMapper::registerParameters()
{
    for (int i = 0; i < kNumSlots; ++i)
    {
        auto* slot = new MappedSlotParameter (*this, i);
        slots_[static_cast<size_t> (i)] = slot;
        owner_.addParameter (slot);
    }
}

void ParameterMapper::attachToHostedPlugin (juce::AudioProcessor* hostedPlugin)
{
    detachFromHostedPlugin();

    hostedPlugin_ = hostedPlugin;
    if (hostedPlugin_ == nullptr)
        return;

    const auto& params = hostedPlugin_->getParameters();
    for (auto* param : params)
    {
        if (param != nullptr)
            param->addListener (this);
    }
}

void ParameterMapper::detachFromHostedPlugin()
{
    // 1. Clear lock-free hosted parameter pointers first so no new automation calls enter
    for (int i = 0; i < kNumSlots; ++i)
    {
        slotToHostedParam_[static_cast<size_t> (i)].store (nullptr, std::memory_order_release);
        slotToHostedIndex_[static_cast<size_t> (i)].store (-1, std::memory_order_release);
        if (slots_[static_cast<size_t> (i)] != nullptr)
            slots_[static_cast<size_t> (i)]->clearDynamicName();
    }

    // 2. Wait briefly for any in-flight lock-free automation dispatch to finish
    int spinLimit = 200;
    while (dispatchBusyCount_.load (std::memory_order_acquire) > 0 && --spinLimit > 0)
        juce::Thread::sleep (1);

    // 3. Remove parameter listeners from hosted plugin
    if (hostedPlugin_ != nullptr)
    {
        const auto& params = hostedPlugin_->getParameters();
        for (auto* param : params)
        {
            if (param != nullptr)
                param->removeListener (this);
        }
        hostedPlugin_ = nullptr;
    }
}

void ParameterMapper::setMapModeEnabled (bool enabled) noexcept
{
    mapModeEnabled_.store (enabled, std::memory_order_relaxed);
}

int ParameterMapper::findSlotForHostedParam (int hostedParamIndex) const noexcept
{
    if (hostedParamIndex < 0)
        return -1;

    for (int i = 0; i < kNumSlots; ++i)
    {
        if (slotToHostedIndex_[static_cast<size_t> (i)].load (std::memory_order_relaxed) == hostedParamIndex)
            return i;
    }
    return -1;
}

void ParameterMapper::refreshSlotLabel (int slotIndex, juce::AudioProcessorParameter* hostedParam)
{
    auto* slot = slots_[static_cast<size_t> (slotIndex)];
    if (slot == nullptr)
        return;

    if (hostedParam != nullptr)
    {
        const juce::String hostedName = hostedParam->getName (64).trim();
        if (hostedName.isNotEmpty())
            slot->setDynamicName (hostedName);
        else
            slot->setDynamicName ("Map " + juce::String (slotIndex + 1));
    }
    else
    {
        slot->clearDynamicName();
    }
}

bool ParameterMapper::bindSlot (int slotIndex, int hostedParamIndex)
{
    if (slotIndex < 0 || slotIndex >= kNumSlots || hostedPlugin_ == nullptr)
        return false;

    const auto& params = hostedPlugin_->getParameters();
    if (hostedParamIndex < 0 || hostedParamIndex >= params.size())
        return false;

    auto* hostedParam = params[hostedParamIndex];
    if (hostedParam == nullptr)
        return false;

    // Prevent duplicate mapping of the same hosted parameter across two slots
    const int existingSlot = findSlotForHostedParam (hostedParamIndex);
    if (existingSlot >= 0 && existingSlot != slotIndex)
        return false;

    slotToHostedIndex_[static_cast<size_t> (slotIndex)].store (hostedParamIndex, std::memory_order_release);
    slotToHostedParam_[static_cast<size_t> (slotIndex)].store (hostedParam, std::memory_order_release);
    refreshSlotLabel (slotIndex, hostedParam);

    // Sync initial value from hosted parameter into wrapper slot
    if (! isSyncing_.exchange (true, std::memory_order_acq_rel))
    {
        if (auto* slot = slots_[static_cast<size_t> (slotIndex)])
            slot->setValueNotifyingHost (hostedParam->getValue());
        isSyncing_.store (false, std::memory_order_release);
    }

    notifyHostAndUiAsync();
    return true;
}

int ParameterMapper::bindNextAvailableSlot (int hostedParamIndex)
{
    const int existing = findSlotForHostedParam (hostedParamIndex);
    if (existing >= 0)
        return existing;

    for (int i = 0; i < kNumSlots; ++i)
    {
        if (slotToHostedIndex_[static_cast<size_t> (i)].load (std::memory_order_relaxed) < 0)
        {
            if (bindSlot (i, hostedParamIndex))
                return i;
            return -1;
        }
    }
    return -1;
}

void ParameterMapper::clearAllMappings()
{
    for (int i = 0; i < kNumSlots; ++i)
    {
        slotToHostedParam_[static_cast<size_t> (i)].store (nullptr, std::memory_order_release);
        slotToHostedIndex_[static_cast<size_t> (i)].store (-1, std::memory_order_release);
        if (slots_[static_cast<size_t> (i)] != nullptr)
            slots_[static_cast<size_t> (i)]->clearDynamicName();
    }

    notifyHostAndUiAsync();
}

int ParameterMapper::getMappedCount() const noexcept
{
    int count = 0;
    for (int i = 0; i < kNumSlots; ++i)
    {
        if (slotToHostedIndex_[static_cast<size_t> (i)].load (std::memory_order_relaxed) >= 0)
            ++count;
    }
    return count;
}

int ParameterMapper::getHostedParamIndexForSlot (int slotIndex) const noexcept
{
    if (slotIndex < 0 || slotIndex >= kNumSlots)
        return -1;
    return slotToHostedIndex_[static_cast<size_t> (slotIndex)].load (std::memory_order_relaxed);
}

juce::String ParameterMapper::getSlotDisplayName (int slotIndex) const
{
    if (slotIndex < 0 || slotIndex >= kNumSlots || slots_[static_cast<size_t> (slotIndex)] == nullptr)
        return {};
    return slots_[static_cast<size_t> (slotIndex)]->getCurrentDisplayName();
}

void ParameterMapper::setOnMappingsChanged (std::function<void()> callback)
{
    const juce::SpinLock::ScopedLockType lock (callbackLock_);
    onMappingsChanged_ = std::move (callback);
}

std::unique_ptr<juce::XmlElement> ParameterMapper::saveMappingsToXml() const
{
    auto root = std::make_unique<juce::XmlElement> ("ParameterMappings");

    for (int i = 0; i < kNumSlots; ++i)
    {
        const int hostedIdx = slotToHostedIndex_[static_cast<size_t> (i)].load (std::memory_order_relaxed);
        if (hostedIdx >= 0)
        {
            auto* entry = root->createNewChildElement ("Mapping");
            entry->setAttribute ("slot", i);
            entry->setAttribute ("hostedParam", hostedIdx);
            entry->setAttribute ("name", getSlotDisplayName (i));
        }
    }

    return root;
}

void ParameterMapper::restoreMappingsFromXml (const juce::XmlElement& xml)
{
    clearAllMappings();

    if (hostedPlugin_ == nullptr)
        return;

    for (auto* child : xml.getChildWithTagNameIterator ("Mapping"))
    {
        const int slot = child->getIntAttribute ("slot", -1);
        const int hostedIdx = child->getIntAttribute ("hostedParam", -1);
        if (slot >= 0 && slot < kNumSlots && hostedIdx >= 0)
            bindSlot (slot, hostedIdx);
    }
}

void ParameterMapper::parameterValueChanged (int parameterIndex, float newValue)
{
    if (isSyncing_.load (std::memory_order_acquire))
        return;

    int slotIndex = findSlotForHostedParam (parameterIndex);

    // In Map Mode, touching an unmapped hosted parameter automatically assigns the next free slot
    if (slotIndex < 0 && mapModeEnabled_.load (std::memory_order_relaxed))
    {
        slotIndex = bindNextAvailableSlot (parameterIndex);
    }

    if (slotIndex < 0)
        return;

    if (! isSyncing_.exchange (true, std::memory_order_acq_rel))
    {
        if (auto* slot = slots_[static_cast<size_t> (slotIndex)])
            slot->setValueNotifyingHost (juce::jlimit (0.0f, 1.0f, newValue));

        isSyncing_.store (false, std::memory_order_release);
    }
}

void ParameterMapper::parameterGestureChanged (int parameterIndex, bool gestureIsStarting)
{
    const int slotIndex = findSlotForHostedParam (parameterIndex);
    if (slotIndex < 0)
        return;

    if (auto* slot = slots_[static_cast<size_t> (slotIndex)])
    {
        if (gestureIsStarting)
            slot->beginChangeGesture();
        else
            slot->endChangeGesture();
    }
}

void ParameterMapper::onWrapperSlotChanged (int slotIndex, float newValue) noexcept
{
    if (slotIndex < 0 || slotIndex >= kNumSlots)
        return;

    if (isSyncing_.load (std::memory_order_acquire))
        return;

    dispatchBusyCount_.fetch_add (1, std::memory_order_acquire);

    if (auto* hosted = slotToHostedParam_[static_cast<size_t> (slotIndex)].load (std::memory_order_acquire))
    {
        if (! isSyncing_.exchange (true, std::memory_order_acq_rel))
        {
            hosted->setValue (juce::jlimit (0.0f, 1.0f, newValue));
            isSyncing_.store (false, std::memory_order_release);
        }
    }

    dispatchBusyCount_.fetch_sub (1, std::memory_order_release);
}

void ParameterMapper::notifyHostAndUiAsync()
{
    auto dispatchUpdate = [this]()
    {
        owner_.updateHostDisplay (
            juce::AudioProcessor::ChangeDetails().withParameterInfoChanged (true));

        std::function<void()> cb;
        {
            const juce::SpinLock::ScopedLockType lock (callbackLock_);
            cb = onMappingsChanged_;
        }
        if (cb)
            cb();
    };

    if (auto* mm = juce::MessageManager::getInstanceWithoutCreating())
    {
        if (mm->isThisTheMessageThread())
            dispatchUpdate();
        else
            juce::MessageManager::callAsync (std::move (dispatchUpdate));
    }
    else
    {
        dispatchUpdate();
    }
}

} // namespace pdc
