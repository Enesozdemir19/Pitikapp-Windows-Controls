#pragma once

#include <QObject>
#include <QVariantMap>

class QTimer;

class NowPlayingMediaWorker final : public QObject
{
    Q_OBJECT

public slots:
    void start();
    void stop();
    void poll();
    void performAction(const QString &action);

signals:
    void snapshotReady(const QVariantMap &snapshot);

private:
    QTimer *m_timer = nullptr;
    bool m_comInitialized = false;
    QString m_lastArtwork;
    QString m_lastTrackKey;
};
