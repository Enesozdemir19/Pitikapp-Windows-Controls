#pragma once

#include "ControlModuleInstanceData.h"
#include "PitikappModuleInstance.h"

#include <QTimer>

enum class ControlType
{
    Volume,
    Brightness
};

class ControlModuleInstance final : public PitikappModuleInstance
{
public:
    explicit ControlModuleInstance(ControlType type);
    void processData(const QVariantMap &data) override;

private:
    void refresh();
    void applyRequestedLevel();

    ControlType m_type;
    ControlModuleInstanceData m_data;
    QTimer m_applyTimer;
    QTimer m_pollTimer;
    int m_requestedLevel = 0;
    QString m_requestedMonitorId;
};
