#include "NowPlayingModuleInstanceData.h"

#include <QUrl>

namespace
{
const QString DATA_CLASS_ID = QStringLiteral("com.pitikapp.plugins.windowscontrols.nowplaying.data");
}

NowPlayingModuleInstanceData::NowPlayingModuleInstanceData()
    : PitikappModuleInstanceData(DATA_CLASS_ID)
{
    setClientParameter(QStringLiteral("ColorMode"), 0);
    setClientParameter(QStringLiteral("CustomColor"), QStringLiteral("#0078D7"));
    setClientData(QStringLiteral("Available"), false);
    setClientData(QStringLiteral("Title"), QString{});
    setClientData(QStringLiteral("Artist"), QString{});
    setClientData(QStringLiteral("Album"), QString{});
    setClientData(QStringLiteral("Playing"), false);
    setClientData(QStringLiteral("Artwork"), QString{});
    setClientData(QStringLiteral("PreviousEnabled"), false);
    setClientData(QStringLiteral("NextEnabled"), false);
    setClientData(QStringLiteral("ToggleEnabled"), false);
    setClientData(QStringLiteral("RepeatEnabled"), false);
    setClientData(QStringLiteral("RepeatMode"), 0);
    setClientData(QStringLiteral("ShuffleEnabled"), false);
    setClientData(QStringLiteral("ShuffleActive"), false);
    setClientData(QStringLiteral("MediaAction"), QString{});
    setClientData(QStringLiteral("Command"), -1);
}

PitikappModuleDataInfo NowPlayingModuleInstanceData::ModuleDataInfo()
{
    PitikappModuleDataInfo info(DATA_CLASS_ID);
    info.setParameterEditionWidgetPath(
        QUrl(QStringLiteral("qrc:/com.pitikapp.plugins.windowscontrols/NowPlayingParameters.qml")));
    info.setClientDataDisplayWidgetPath(
        QUrl(QStringLiteral("qrc:/com.pitikapp.plugins.windowscontrols/NowPlayingData.qml")));
    info.addClientFile(QUrl(QStringLiteral("qrc:/com.pitikapp.plugins.windowscontrols/previous.svg")));
    info.addClientFile(QUrl(QStringLiteral("qrc:/com.pitikapp.plugins.windowscontrols/play.svg")));
    info.addClientFile(QUrl(QStringLiteral("qrc:/com.pitikapp.plugins.windowscontrols/pause.svg")));
    info.addClientFile(QUrl(QStringLiteral("qrc:/com.pitikapp.plugins.windowscontrols/next.svg")));
    return info;
}
