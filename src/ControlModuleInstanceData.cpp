#include "ControlModuleInstanceData.h"

#include <QUrl>

namespace
{
const QString DATA_CLASS_ID = QStringLiteral("com.pitikapp.plugins.windowscontrols.data");
}

ControlModuleInstanceData::ControlModuleInstanceData(const QString &controlType)
    : PitikappModuleInstanceData(DATA_CLASS_ID)
{
    setClientParameter(QStringLiteral("ControlType"), controlType);
    setClientParameter(QStringLiteral("Style"), 0);
    setClientParameter(QStringLiteral("Shape"), 0);
    setClientParameter(QStringLiteral("ColorMode"), 0);
    setClientParameter(QStringLiteral("CustomColor"), QStringLiteral("#0078D7"));
    setClientParameter(QStringLiteral("ControlTitle"),
                       controlType == QStringLiteral("volume")
                           ? QStringLiteral("Volume")
                           : QStringLiteral("Brightness"));
    setClientData(QStringLiteral("Level"), 0);
    setClientData(QStringLiteral("Available"), false);
    setClientData(QStringLiteral("RequestedLevel"), 0);
    setClientData(QStringLiteral("RequestedMonitorRequest"), QVariantMap{});
    setClientData(QStringLiteral("Monitors"), QVariantList{});
    setClientData(QStringLiteral("MonitorLevels"), QVariantMap{});
}

PitikappModuleDataInfo ControlModuleInstanceData::ModuleDataInfo()
{
    PitikappModuleDataInfo info(DATA_CLASS_ID);
    info.setParameterEditionWidgetPath(
        QUrl(QStringLiteral("qrc:/com.pitikapp.plugins.windowscontrols/Parameters.qml")));
    info.setClientDataDisplayWidgetPath(
        QUrl(QStringLiteral("qrc:/com.pitikapp.plugins.windowscontrols/Data.qml")));
    return info;
}
