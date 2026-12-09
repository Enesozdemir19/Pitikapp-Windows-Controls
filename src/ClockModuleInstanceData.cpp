#include "ClockModuleInstanceData.h"

#include <QUrl>

namespace
{
const QString DATA_CLASS_ID = QStringLiteral("com.pitikapp.plugins.windowscontrols.clock.data");
}

ClockModuleInstanceData::ClockModuleInstanceData()
    : PitikappModuleInstanceData(DATA_CLASS_ID)
{
    setClientParameter(QStringLiteral("ClockStyle"), 0);
    setClientParameter(QStringLiteral("ClockTypeface"), 0);
    setClientParameter(QStringLiteral("TimeFormat"), 1);
    setClientParameter(QStringLiteral("ShowDate"), true);
    setClientParameter(QStringLiteral("ColorMode"), 0);
    setClientParameter(QStringLiteral("CustomColor"), QStringLiteral("#0078D7"));
}

PitikappModuleDataInfo ClockModuleInstanceData::ModuleDataInfo()
{
    PitikappModuleDataInfo info(DATA_CLASS_ID);
    info.setParameterEditionWidgetPath(
        QUrl(QStringLiteral("qrc:/com.pitikapp.plugins.windowscontrols/ClockParameters.qml")));
    info.setClientDataDisplayWidgetPath(
        QUrl(QStringLiteral("qrc:/com.pitikapp.plugins.windowscontrols/ClockData.qml")));
    info.addClientFile(QUrl(QStringLiteral("qrc:/com.pitikapp.plugins.windowscontrols/CormorantGaramond.ttf")));
    info.addClientFile(QUrl(QStringLiteral("qrc:/com.pitikapp.plugins.windowscontrols/UnifrakturCook-Bold.ttf")));
    info.addClientFile(QUrl(QStringLiteral("qrc:/com.pitikapp.plugins.windowscontrols/Monoton-Regular.ttf")));
    info.addClientFile(QUrl(QStringLiteral("qrc:/com.pitikapp.plugins.windowscontrols/Caveat.ttf")));
    return info;
}
