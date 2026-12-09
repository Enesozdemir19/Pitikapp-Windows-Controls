#include "ControlModuleInstance.h"

#include <QDebug>
#include <QFileInfo>
#include <QProcess>
#include <QRegularExpression>
#include <QStandardPaths>
#include <QStringList>
#include <QVariantMap>

#include <windows.h>
#include <mmdeviceapi.h>
#include <endpointvolume.h>
#include <physicalmonitorenumerationapi.h>
#include <highlevelmonitorconfigurationapi.h>

#include <algorithm>
#include <vector>

namespace
{
class ComApartment final
{
public:
    ComApartment()
        : m_result(CoInitializeEx(nullptr, COINIT_MULTITHREADED)),
          m_uninitialize(SUCCEEDED(m_result))
    {
    }

    ~ComApartment()
    {
        if (m_uninitialize)
        {
            CoUninitialize();
        }
    }

    bool isUsable() const
    {
        return SUCCEEDED(m_result) || m_result == RPC_E_CHANGED_MODE;
    }

private:
    HRESULT m_result;
    bool m_uninitialize;
};

bool withDefaultEndpoint(IAudioEndpointVolume **endpoint)
{
    *endpoint = nullptr;
    IMMDeviceEnumerator *enumerator = nullptr;
    IMMDevice *device = nullptr;
    HRESULT result = CoCreateInstance(__uuidof(MMDeviceEnumerator), nullptr, CLSCTX_ALL,
                                      __uuidof(IMMDeviceEnumerator),
                                      reinterpret_cast<void **>(&enumerator));
    if (SUCCEEDED(result))
    {
        result = enumerator->GetDefaultAudioEndpoint(eRender, eConsole, &device);
    }
    if (SUCCEEDED(result))
    {
        result = device->Activate(__uuidof(IAudioEndpointVolume), CLSCTX_ALL, nullptr,
                                  reinterpret_cast<void **>(endpoint));
    }

    if (device)
    {
        device->Release();
    }
    if (enumerator)
    {
        enumerator->Release();
    }

    return SUCCEEDED(result) && *endpoint != nullptr;
}

int readSystemVolume()
{
    ComApartment apartment;
    if (!apartment.isUsable())
    {
        return -1;
    }

    IAudioEndpointVolume *endpoint = nullptr;
    if (!withDefaultEndpoint(&endpoint))
    {
        return -1;
    }

    float level = 0.0f;
    const HRESULT result = endpoint->GetMasterVolumeLevelScalar(&level);
    endpoint->Release();
    return SUCCEEDED(result) ? qBound(0, qRound(level * 100.0f), 100) : -1;
}

bool writeSystemVolume(int level)
{
    ComApartment apartment;
    if (!apartment.isUsable())
    {
        return false;
    }

    IAudioEndpointVolume *endpoint = nullptr;
    if (!withDefaultEndpoint(&endpoint))
    {
        return false;
    }

    const float scalar = static_cast<float>(qBound(0, level, 100)) / 100.0f;
    const HRESULT result = endpoint->SetMasterVolumeLevelScalar(scalar, nullptr);
    endpoint->Release();
    return SUCCEEDED(result);
}

QString twinkleTrayExecutable()
{
    QString executable = QStandardPaths::findExecutable(QStringLiteral("Twinkle-Tray.exe"));
    if (executable.isEmpty())
    {
        executable = QStandardPaths::findExecutable(QStringLiteral("Twinkle Tray.exe"));
    }
    if (executable.isEmpty())
    {
        const QString packagedAlias = qEnvironmentVariable("LOCALAPPDATA")
            + QStringLiteral("/Microsoft/WindowsApps/Twinkle-Tray.exe");
        if (QFileInfo::exists(packagedAlias))
        {
            executable = packagedAlias;
        }
    }
    return executable;
}

bool runTwinkleTray(const QStringList &arguments, QByteArray *output = nullptr)
{
    const QString executable = twinkleTrayExecutable();
    if (executable.isEmpty())
    {
        qWarning() << "Twinkle Tray command line was not found";
        return false;
    }

    QProcess process;
    process.setProcessChannelMode(QProcess::MergedChannels);
    process.start(executable, arguments);
    if (!process.waitForStarted(1500) || !process.waitForFinished(3000))
    {
        process.kill();
        process.waitForFinished();
        qWarning() << "Twinkle Tray command timed out" << arguments;
        return false;
    }

    const QByteArray result = process.readAll();
    if (output)
    {
        *output = result;
    }
    if (process.exitStatus() != QProcess::NormalExit || process.exitCode() != 0)
    {
        qWarning() << "Twinkle Tray command failed:" << arguments << result;
        return false;
    }
    return true;
}

QVariantList readDisplayControls()
{
    QByteArray output;
    if (!runTwinkleTray({QStringLiteral("--List")}, &output))
    {
        return {};
    }

    QString text = QString::fromLocal8Bit(output);
    text.remove(QRegularExpression(QStringLiteral("\\x1B\\[[0-9;]*m")));
    QVariantList controls;
    QVariantMap current;
    const auto finishMonitor = [&]()
    {
        if (current.contains(QStringLiteral("Id"))
            && current.contains(QStringLiteral("Name"))
            && current.contains(QStringLiteral("Level")))
        {
            controls.append(current);
        }
        current.clear();
    };

    const QStringList lines = text.split(QRegularExpression(QStringLiteral("\\r?\\n")));
    for (const QString &rawLine : lines)
    {
        const QString line = rawLine.trimmed();
        const qsizetype separator = line.indexOf(QLatin1Char(':'));
        if (separator < 0)
        {
            if (line.isEmpty())
            {
                finishMonitor();
            }
            continue;
        }

        const QString key = line.left(separator).trimmed();
        const QString value = line.mid(separator + 1).trimmed();
        if (key == QStringLiteral("MonitorNum") && !current.isEmpty())
        {
            finishMonitor();
        }
        if (key == QStringLiteral("MonitorID"))
        {
            current.insert(QStringLiteral("Id"), value);
        }
        else if (key == QStringLiteral("Name"))
        {
            current.insert(QStringLiteral("Name"), value);
        }
        else if (key == QStringLiteral("Brightness"))
        {
            bool ok = false;
            const int level = value.toInt(&ok);
            if (ok)
            {
                current.insert(QStringLiteral("Level"), qBound(0, level, 100));
            }
        }
    }
    finishMonitor();
    return controls;
}

bool writeDisplayBrightness(const QString &monitorId, int level)
{
    QByteArray output;
    const QStringList arguments{
        QStringLiteral("--MonitorID=%1").arg(monitorId),
        QStringLiteral("--Set=%1").arg(qBound(0, level, 100))
    };
    const bool succeeded = runTwinkleTray(arguments, &output);
    qInfo() << "Twinkle Tray brightness request:" << arguments
            << "succeeded:" << succeeded << "response:" << output;
    return succeeded;
}
}

ControlModuleInstance::ControlModuleInstance(ControlType type)
    : PitikappModuleInstance(&m_data),
      m_type(type),
      m_data(type == ControlType::Volume ? QStringLiteral("volume")
                                         : QStringLiteral("brightness"))
{
    m_applyTimer.setSingleShot(true);
    m_applyTimer.setInterval(120);
    QObject::connect(&m_applyTimer, &QTimer::timeout,
                     [this]() { applyRequestedLevel(); });
    QObject::connect(&m_pollTimer, &QTimer::timeout,
                     [this]() { refresh(); });
    m_pollTimer.start(1000);
    refresh();
}

void ControlModuleInstance::processData(const QVariantMap &data)
{
    qInfo() << "Windows Controls received client input:" << data;
    bool ok = false;
    if (m_type == ControlType::Volume && data.contains(QStringLiteral("RequestedLevel")))
    {
        const int requested = data.value(QStringLiteral("RequestedLevel")).toInt(&ok);
        if (!ok)
            return;
        m_requestedLevel = qBound(0, requested, 100);
    }
    else if (m_type == ControlType::Brightness
             && data.contains(QStringLiteral("RequestedMonitorRequest")))
    {
        const QString request = data.value(QStringLiteral("RequestedMonitorRequest")).toString();
        const qsizetype separator = request.lastIndexOf(QLatin1Char('|'));
        if (separator <= 0)
            return;
        m_requestedMonitorId = request.left(separator);
        const int requested = request.mid(separator + 1).toInt(&ok);
        if (!ok || m_requestedMonitorId.isEmpty())
            return;
        m_requestedLevel = qBound(0, requested, 100);
    }
    else
    {
        return;
    }

    m_applyTimer.start();
}

void ControlModuleInstance::applyRequestedLevel()
{
    const bool succeeded = m_type == ControlType::Volume
        ? writeSystemVolume(m_requestedLevel)
        : writeDisplayBrightness(m_requestedMonitorId, m_requestedLevel);

    if (!succeeded)
    {
        qInfo() << "Pitikapp Windows Controls could not apply the requested level";
    }
    refresh();
}

void ControlModuleInstance::refresh()
{
    int level = -1;
    if (m_type == ControlType::Volume)
    {
        level = readSystemVolume();
    }
    else
    {
        const QVariantList monitors = readDisplayControls();
        QVariantList monitorNames;
        QVariantMap levels;
        if (!monitors.isEmpty())
        {
            int total = 0;
            for (const QVariant &monitor : monitors)
            {
                const QVariantMap entry = monitor.toMap();
                const QString id = entry.value(QStringLiteral("Id")).toString();
                monitorNames.append(QVariantMap{
                    {QStringLiteral("Id"), id},
                    {QStringLiteral("Name"), entry.value(QStringLiteral("Name"))}
                });
                const int monitorLevel = entry.value(QStringLiteral("Level")).toInt();
                levels.insert(id, monitorLevel);
                total += monitorLevel;
            }
            level = qRound(static_cast<double>(total) / monitors.size());
        }

        if (m_data.getClientData(QStringLiteral("Monitors")).toList() != monitorNames)
            m_data.setClientData(QStringLiteral("Monitors"), monitorNames);
        m_data.setClientData(QStringLiteral("MonitorLevels"), levels);
    }

    m_data.setClientData(QStringLiteral("Available"), level >= 0);
    if (level >= 0)
        m_data.setClientData(QStringLiteral("Level"), level);
}
