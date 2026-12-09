#pragma once

#include "PitikappModuleDataInfo.h"
#include "PitikappModuleInstanceData.h"

class ClockModuleInstanceData final : public PitikappModuleInstanceData
{
public:
    ClockModuleInstanceData();
    static PitikappModuleDataInfo ModuleDataInfo();
};
