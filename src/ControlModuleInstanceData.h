#pragma once

#include "PitikappModuleDataInfo.h"
#include "PitikappModuleInstanceData.h"

class ControlModuleInstanceData final : public PitikappModuleInstanceData
{
public:
    explicit ControlModuleInstanceData(const QString &controlType);
    static PitikappModuleDataInfo ModuleDataInfo();
};
