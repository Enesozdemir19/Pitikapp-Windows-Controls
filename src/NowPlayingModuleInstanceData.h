#pragma once

#include "PitikappModuleDataInfo.h"
#include "PitikappModuleInstanceData.h"

class NowPlayingModuleInstanceData final : public PitikappModuleInstanceData
{
public:
    NowPlayingModuleInstanceData();
    static PitikappModuleDataInfo ModuleDataInfo();
};
