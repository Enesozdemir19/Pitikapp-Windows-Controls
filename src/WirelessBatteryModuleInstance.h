#pragma once

#include "PitikappModuleInstance.h"
#include "WirelessBatteryModuleInstanceData.h"

#include <QProcess>
#include <QTimer>

class WirelessBatteryModuleInstance final : public PitikappModuleInstance
{
public:
    WirelessBatteryModuleInstance();
    void processData(const QVariantMap &data) override;

private:
    void refresh();
    void acceptOutput(const QByteArray &output);

    WirelessBatteryModuleInstanceData m_data;
    QProcess m_process;
    QTimer m_pollTimer;
};
