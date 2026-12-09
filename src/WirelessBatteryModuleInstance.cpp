#include "WirelessBatteryModuleInstance.h"

#include <QDir>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QStandardPaths>

namespace
{
QString batteryHubPath()
{
    const QString localAppData = qEnvironmentVariable("LOCALAPPDATA");
    const QString installedPath = QDir(localAppData).filePath(
        QStringLiteral("Programs/BatteryHub/BatteryHub.exe"));
    if (QFileInfo::exists(installedPath))
        return installedPath;

    const QString path = QStandardPaths::findExecutable(QStringLiteral("BatteryHub.exe"));
    if (!path.isEmpty())
        return path;

    return QStandardPaths::findExecutable(QStringLiteral("BatteryHub"));
}
}

WirelessBatteryModuleInstance::WirelessBatteryModuleInstance()
    : PitikappModuleInstance(&m_data)
{
    m_process.setProgram(batteryHubPath());
    m_process.setArguments({QStringLiteral("--json")});
    m_process.setProcessChannelMode(QProcess::SeparateChannels);

    QObject::connect(&m_process, &QProcess::finished, [this](int exitCode, QProcess::ExitStatus status) {
        const QByteArray output = m_process.readAllStandardOutput();
        if (status == QProcess::NormalExit && exitCode == 0)
            acceptOutput(output);
        else
            m_data.setClientData(QStringLiteral("Available"), false);
    });
    QObject::connect(&m_process, &QProcess::errorOccurred, [this](QProcess::ProcessError) {
        m_data.setClientData(QStringLiteral("Available"), false);
    });

    m_pollTimer.setInterval(5000);
    QObject::connect(&m_pollTimer, &QTimer::timeout, [this]() { refresh(); });
    m_pollTimer.start();
    refresh();
}

void WirelessBatteryModuleInstance::processData(const QVariantMap &)
{
}

void WirelessBatteryModuleInstance::refresh()
{
    if (m_process.state() != QProcess::NotRunning)
        return;

    const QString program = batteryHubPath();
    if (program.isEmpty())
    {
        m_data.setClientData(QStringLiteral("Available"), false);
        return;
    }

    m_process.setProgram(program);
    m_process.start();
}

void WirelessBatteryModuleInstance::acceptOutput(const QByteArray &output)
{
    QJsonParseError error;
    const QJsonDocument document = QJsonDocument::fromJson(output, &error);
    if (error.error != QJsonParseError::NoError || !document.isArray())
    {
        m_data.setClientData(QStringLiteral("Available"), false);
        return;
    }

    QVariantList devices;
    for (const QJsonValue &value : document.array())
    {
        if (!value.isObject())
            continue;
        const QJsonObject device = value.toObject();
        QVariantMap entry;
        entry.insert(QStringLiteral("Name"), device.value(QStringLiteral("name")).toString());
        entry.insert(QStringLiteral("Via"), device.value(QStringLiteral("via")).toString());
        entry.insert(QStringLiteral("Kind"), device.value(QStringLiteral("kind")).toString());
        entry.insert(QStringLiteral("Percent"), device.value(QStringLiteral("percent")).toInt(-1));
        entry.insert(QStringLiteral("Level"), device.value(QStringLiteral("level")).toString());
        entry.insert(QStringLiteral("Detail"), device.value(QStringLiteral("detail")).toString());
        entry.insert(QStringLiteral("Charging"), device.value(QStringLiteral("charging")).toBool());
        entry.insert(QStringLiteral("Asleep"), device.value(QStringLiteral("asleep")).toBool());
        entry.insert(QStringLiteral("Connected"), device.value(QStringLiteral("connected")).toBool());
        entry.insert(QStringLiteral("Millivolts"), device.value(QStringLiteral("millivolts")).toInt());
        devices.append(entry);
    }

    m_data.setClientData(QStringLiteral("Devices"), devices);
    m_data.setClientData(QStringLiteral("Available"), true);
}
