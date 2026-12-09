#include "WirelessBatteryModuleInstanceData.h"

#include <QUrl>

namespace
{
const QString DATA_CLASS_ID = QStringLiteral("com.pitikapp.plugins.windowscontrols.wirelessbattery.data");
}

WirelessBatteryModuleInstanceData::WirelessBatteryModuleInstanceData()
    : PitikappModuleInstanceData(DATA_CLASS_ID)
{
    setClientParameter(QStringLiteral("ColorMode"), 0);
    setClientParameter(QStringLiteral("CustomColor"), QStringLiteral("#0078D7"));
    setClientData(QStringLiteral("Devices"), QVariantList{});
    setClientData(QStringLiteral("Available"), false);
}

PitikappModuleDataInfo WirelessBatteryModuleInstanceData::ModuleDataInfo()
{
    PitikappModuleDataInfo info(DATA_CLASS_ID);
    info.setParameterEditionWidgetPath(
        QUrl(QStringLiteral("qrc:/com.pitikapp.plugins.windowscontrols/WirelessBatteryParameters.qml")));
    info.setClientDataDisplayWidgetPath(
        QUrl(QStringLiteral("qrc:/com.pitikapp.plugins.windowscontrols/WirelessBatteryData.qml")));
    return info;
}
