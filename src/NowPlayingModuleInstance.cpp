#include "NowPlayingModuleInstance.h"
#include "NowPlayingMediaWorker.h"

#include <QMetaObject>
#include <QDebug>
#include <QDir>
#include <QFile>
#include <QDateTime>

#include <Windows.h>

namespace
{
void appendMediaDiagnostic(const QString &line)
{
    const QString root = qEnvironmentVariable("LOCALAPPDATA")
            + QStringLiteral("/Pitikapp Remote Dashboard/log");
    QDir().mkpath(root);
    QFile file(root + QStringLiteral("/windows_controls_media.txt"));
    if (file.open(QIODevice::WriteOnly | QIODevice::Append | QIODevice::Text))
    {
        const QByteArray row = (QDateTime::currentDateTime().toString(Qt::ISODateWithMs)
                                + QStringLiteral(" ") + line + QLatin1Char('\n')).toUtf8();
        file.write(row);
    }
}

void sendWindowsMediaKey(WORD virtualKey)
{
    INPUT input{};
    input.type = INPUT_KEYBOARD;
    input.ki.wVk = virtualKey;
    const UINT keyDownSent = SendInput(1, &input, sizeof(INPUT));
    input.ki.dwFlags = KEYEVENTF_KEYUP;
    const UINT keyUpSent = SendInput(1, &input, sizeof(INPUT));
    qInfo() << "Now Playing SendInput key:" << virtualKey
            << "down/up:" << keyDownSent << keyUpSent << "error:" << GetLastError();
    appendMediaDiagnostic(QStringLiteral("SendInput vk=%1 down=%2 up=%3")
                          .arg(virtualKey).arg(keyDownSent).arg(keyUpSent));
}
}

NowPlayingModuleInstance::NowPlayingModuleInstance()
    : PitikappModuleInstance(&m_data)
{
    m_worker = new NowPlayingMediaWorker();
    m_worker->moveToThread(&m_workerThread);
    QObject::connect(&m_workerThread, &QThread::started, m_worker, &NowPlayingMediaWorker::start);
    QObject::connect(m_worker, &NowPlayingMediaWorker::snapshotReady, &m_relay,
                     [this](const QVariantMap &snapshot) {
        for (auto it = snapshot.cbegin(); it != snapshot.cend(); ++it)
        {
            if (m_data.getClientData(it.key()) != it.value())
                m_data.setClientData(it.key(), it.value());
        }
    });
    QObject::connect(&m_workerThread, &QThread::finished, m_worker, &QObject::deleteLater);
    m_workerThread.start();
}

NowPlayingModuleInstance::~NowPlayingModuleInstance()
{
    if (m_workerThread.isRunning())
    {
        if (m_worker)
            QMetaObject::invokeMethod(m_worker, "stop", Qt::BlockingQueuedConnection);
        m_workerThread.quit();
        m_workerThread.wait();
    }
}

void NowPlayingModuleInstance::processData(const QVariantMap &data)
{
    qInfo() << "Now Playing received client data:" << data;
    appendMediaDiagnostic(QStringLiteral("processData keys=%1 command=%2")
                          .arg(data.keys().join(QLatin1Char(',')))
                          .arg(data.value(QStringLiteral("Command")).toString()));
    if (data.contains(QStringLiteral("Command")))
    {
        const int command = data.value(QStringLiteral("Command")).toInt();
        switch (command)
        {
        case 0: sendWindowsMediaKey(VK_MEDIA_PREV_TRACK); return;
        case 1: sendWindowsMediaKey(VK_MEDIA_PLAY_PAUSE); return;
        case 2: sendWindowsMediaKey(VK_MEDIA_NEXT_TRACK); return;
        default: break;
        }
    }

    const QString action = data.value(QStringLiteral("MediaAction")).toString().section(QLatin1Char(':'), 0, 0);
    if (!m_worker || action.isEmpty())
        return;
    QMetaObject::invokeMethod(m_worker, [worker = m_worker, action]() {
        worker->performAction(action);
    }, Qt::QueuedConnection);
}
