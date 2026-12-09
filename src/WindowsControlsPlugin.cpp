#include "ControlModuleInstance.h"
#include "WirelessBatteryModuleInstance.h"
#include "WirelessBatteryModuleInstanceData.h"
#include "NowPlayingModuleInstance.h"
#include "NowPlayingModuleInstanceData.h"
#include "ClockModuleInstanceData.h"
#include "ClockModuleInstance.h"
#include "PitikappPlugin.h"

#include <QUrl>

namespace
{
const QString PLUGIN_ID = QStringLiteral("com.pitikapp.plugins.windowscontrols");
const QString MODULE_VOLUME_ID = PLUGIN_ID + QStringLiteral(".volume");
const QString MODULE_BRIGHTNESS_ID = PLUGIN_ID + QStringLiteral(".brightness");
const QString MODULE_WIRELESS_BATTERY_ID = PLUGIN_ID + QStringLiteral(".wirelessbattery");
const QString MODULE_NOW_PLAYING_ID = PLUGIN_ID + QStringLiteral(".nowplaying");
const QString MODULE_CLOCK_ID = PLUGIN_ID + QStringLiteral(".clock");

class WindowsControlsPlugin final : public PitikappPlugin
{
public:
    WindowsControlsPlugin();
    PitikappModuleInstance *createModuleInstance(const QString &moduleId) override;

private:
    PitikappModuleInfo m_volumeInfo;
    PitikappModuleInfo m_brightnessInfo;
    PitikappModuleInfo m_wirelessBatteryInfo;
    PitikappModuleInfo m_nowPlayingInfo;
    PitikappModuleInfo m_clockInfo;
};

WindowsControlsPlugin::WindowsControlsPlugin()
    : PitikappPlugin(PLUGIN_ID, QStringLiteral("Windows Controls")),
      m_volumeInfo(MODULE_VOLUME_ID, QStringLiteral("Volume")),
      m_brightnessInfo(MODULE_BRIGHTNESS_ID, QStringLiteral("Brightness")),
      m_wirelessBatteryInfo(MODULE_WIRELESS_BATTERY_ID, QStringLiteral("Wireless Battery")),
      m_nowPlayingInfo(MODULE_NOW_PLAYING_ID, QStringLiteral("Now Playing")),
      m_clockInfo(MODULE_CLOCK_ID, QStringLiteral("Clock"))
{
    setValid(true);
    setVisible(true);
    setDescription(QStringLiteral("Windows volume, display brightness, battery, and now playing widgets."));
    setIcon(QUrl(QStringLiteral("qrc:/com.pitikapp.plugins.windowscontrols/PluginIcon.png")));

    registerModuleDataClass(ControlModuleInstanceData::ModuleDataInfo());
    registerModuleDataClass(WirelessBatteryModuleInstanceData::ModuleDataInfo());
    registerModuleDataClass(NowPlayingModuleInstanceData::ModuleDataInfo());
    registerModuleDataClass(ClockModuleInstanceData::ModuleDataInfo());

    m_volumeInfo.setValid(true);
    m_volumeInfo.setVisible(true);
    m_volumeInfo.setDescription(QStringLiteral("Adjust the Windows default audio output volume."));
    m_volumeInfo.setIcon(QUrl(QStringLiteral("qrc:/com.pitikapp.plugins.windowscontrols/ModuleIcon.png")));
    registerModuleClass(&m_volumeInfo);

    m_brightnessInfo.setValid(true);
    m_brightnessInfo.setVisible(true);
    m_brightnessInfo.setDescription(
        QStringLiteral("Adjust brightness on connected monitors that support DDC/CI."));
    m_brightnessInfo.setIcon(QUrl(QStringLiteral("qrc:/com.pitikapp.plugins.windowscontrols/ModuleIcon.png")));
    registerModuleClass(&m_brightnessInfo);

    m_wirelessBatteryInfo.setValid(true);
    m_wirelessBatteryInfo.setVisible(true);
    m_wirelessBatteryInfo.setDescription(
        QStringLiteral("Show live battery levels reported by Wireless Battery / BatteryHub."));
    m_wirelessBatteryInfo.setIcon(QUrl(QStringLiteral("qrc:/com.pitikapp.plugins.windowscontrols/ModuleIcon.png")));
    registerModuleClass(&m_wirelessBatteryInfo);

    m_nowPlayingInfo.setValid(true);
    m_nowPlayingInfo.setVisible(true);
    m_nowPlayingInfo.setDescription(
        QStringLiteral("Display the current Windows media session and its album artwork."));
    m_nowPlayingInfo.setIcon(QUrl(QStringLiteral("qrc:/com.pitikapp.plugins.windowscontrols/ModuleIcon.png")));
    registerModuleClass(&m_nowPlayingInfo);

    m_clockInfo.setValid(true);
    m_clockInfo.setVisible(true);
    m_clockInfo.setDescription(QStringLiteral("A customizable clock with optional date and seconds."));
    m_clockInfo.setIcon(QUrl(QStringLiteral("qrc:/com.pitikapp.plugins.windowscontrols/ModuleIcon.png")));
    registerModuleClass(&m_clockInfo);
}

PitikappModuleInstance *WindowsControlsPlugin::createModuleInstance(const QString &moduleId)
{
    if (moduleId == MODULE_VOLUME_ID)
    {
        return new ControlModuleInstance(ControlType::Volume);
    }
    if (moduleId == MODULE_BRIGHTNESS_ID)
    {
        return new ControlModuleInstance(ControlType::Brightness);
    }
    if (moduleId == MODULE_WIRELESS_BATTERY_ID)
    {
        return new WirelessBatteryModuleInstance();
    }
    if (moduleId == MODULE_NOW_PLAYING_ID)
    {
        return new NowPlayingModuleInstance();
    }
    if (moduleId == MODULE_CLOCK_ID)
    {
        return new ClockModuleInstance();
    }
    return nullptr;
}

WindowsControlsPlugin *instance = nullptr;
}

extern "C" PitikappPlugin *getPitikappPluginInstance()
{
    if (!instance)
    {
        instance = new WindowsControlsPlugin();
    }
    return instance;
}
