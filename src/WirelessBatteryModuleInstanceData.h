#pragma once

#include "PitikappModuleDataInfo.h"
#include "PitikappModuleInstanceData.h"

class WirelessBatteryModuleInstanceData final : public PitikappModuleInstanceData
{
public:
    WirelessBatteryModuleInstanceData();
    static PitikappModuleDataInfo ModuleDataInfo();
};
