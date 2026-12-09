#pragma once

#include "ClockModuleInstanceData.h"
#include "PitikappModuleInstance.h"

class ClockModuleInstance final : public PitikappModuleInstance
{
public:
    ClockModuleInstance();
    void processData(const QVariantMap &data) override;

private:
    ClockModuleInstanceData m_data;
};
