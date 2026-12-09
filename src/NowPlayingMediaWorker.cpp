#include "NowPlayingMediaWorker.h"

#include <QBuffer>
#include <QByteArray>
#include <QImage>
#include <QTimer>

#include <Windows.h>

#include <winrt/Windows.Foundation.h>
#include <winrt/Windows.Foundation.Collections.h>
#include <winrt/Windows.Media.Control.h>
#include <winrt/Windows.Storage.Streams.h>
#include <winrt/base.h>

#include <vector>

using namespace winrt;
using namespace Windows::Media::Control;
using namespace Windows::Storage::Streams;

namespace
{
bool sendMediaKey(WORD virtualKey)
{
    INPUT inputs[2]{};
    inputs[0].type = INPUT_KEYBOARD;
    inputs[0].ki.wVk = virtualKey;
    inputs[1].type = INPUT_KEYBOARD;
    inputs[1].ki.wVk = virtualKey;
    inputs[1].ki.dwFlags = KEYEVENTF_KEYUP;
    return SendInput(2, inputs, sizeof(INPUT)) == 2;
}

GlobalSystemMediaTransportControlsSession activeSession()
{
    const auto manager = GlobalSystemMediaTransportControlsSessionManager::RequestAsync().get();
    const auto sessions = manager.GetSessions();
    for (const auto &session : sessions)
    {
        if (session.GetPlaybackInfo().PlaybackStatus()
            == GlobalSystemMediaTransportControlsSessionPlaybackStatus::Playing)
            return session;
    }
    return manager.GetCurrentSession();
}
}

void NowPlayingMediaWorker::start()
{
    try
    {
        winrt::init_apartment(winrt::apartment_type::multi_threaded);
        m_comInitialized = true;
    }
    catch (const winrt::hresult_error &)
    {
        emit snapshotReady({{QStringLiteral("Available"), false}});
    }

    m_timer = new QTimer(this);
    m_timer->setInterval(1500);
    connect(m_timer, &QTimer::timeout, this, &NowPlayingMediaWorker::poll);
    poll();
    m_timer->start();
}

void NowPlayingMediaWorker::stop()
{
    if (m_timer)
        m_timer->stop();
    if (m_comInitialized)
    {
        winrt::uninit_apartment();
        m_comInitialized = false;
    }
}

void NowPlayingMediaWorker::poll()
{
    QVariantMap snapshot{
        {QStringLiteral("Available"), true},
        {QStringLiteral("Playing"), false},
        {QStringLiteral("Title"), QString{}},
        {QStringLiteral("Artist"), QString{}},
        {QStringLiteral("Album"), QString{}},
        {QStringLiteral("Artwork"), QString{}},
        {QStringLiteral("PreviousEnabled"), false},
        {QStringLiteral("NextEnabled"), false},
        {QStringLiteral("ToggleEnabled"), false},
        {QStringLiteral("RepeatEnabled"), false},
        {QStringLiteral("RepeatMode"), 0},
        {QStringLiteral("ShuffleEnabled"), false},
        {QStringLiteral("ShuffleActive"), false}
    };

    try
    {
        const auto active = activeSession();

        if (active)
        {
            const auto properties = active.TryGetMediaPropertiesAsync().get();
            const QString title = QString::fromStdWString(properties.Title().c_str());
            const QString artist = QString::fromStdWString(properties.Artist().c_str());
            const QString album = QString::fromStdWString(properties.AlbumTitle().c_str());
            snapshot.insert(QStringLiteral("Title"), title);
            snapshot.insert(QStringLiteral("Artist"), artist);
            snapshot.insert(QStringLiteral("Album"), album);
            const auto playbackInfo = active.GetPlaybackInfo();
            const auto controls = playbackInfo.Controls();
            snapshot.insert(QStringLiteral("Playing"), playbackInfo.PlaybackStatus()
                            == GlobalSystemMediaTransportControlsSessionPlaybackStatus::Playing);
            snapshot.insert(QStringLiteral("PreviousEnabled"), controls.IsPreviousEnabled());
            snapshot.insert(QStringLiteral("NextEnabled"), controls.IsNextEnabled());
            snapshot.insert(QStringLiteral("ToggleEnabled"), !title.isEmpty());
            snapshot.insert(QStringLiteral("RepeatEnabled"), controls.IsRepeatEnabled());
            const auto repeatMode = playbackInfo.AutoRepeatMode();
            snapshot.insert(QStringLiteral("RepeatMode"), repeatMode ? static_cast<int>(repeatMode.Value()) : 0);
            snapshot.insert(QStringLiteral("ShuffleEnabled"), controls.IsShuffleEnabled());
            const auto shuffleActive = playbackInfo.IsShuffleActive();
            snapshot.insert(QStringLiteral("ShuffleActive"), shuffleActive ? shuffleActive.Value() : false);
            const QString trackKey = title + QLatin1Char('|') + artist + QLatin1Char('|') + album;
            if (trackKey != m_lastTrackKey)
            {
                m_lastTrackKey = trackKey;
                m_lastArtwork.clear();
            }

            const auto thumbnail = properties.Thumbnail();
            if (thumbnail)
            {
                const auto stream = thumbnail.OpenReadAsync().get();
                const uint64_t streamSize = stream.Size();
                if (streamSize > 0 && streamSize <= 5 * 1024 * 1024)
                {
                    auto reader = DataReader(stream.GetInputStreamAt(0));
                    const uint32_t byteCount = reader.LoadAsync(static_cast<uint32_t>(streamSize)).get();
                    std::vector<uint8_t> bytes(byteCount);
                    reader.ReadBytes(winrt::array_view<uint8_t>(bytes));
                    const QImage image = QImage::fromData(bytes.data(), static_cast<int>(bytes.size()));
                        if (!image.isNull())
                    {
                        QByteArray png;
                        QBuffer output(&png);
                        output.open(QIODevice::WriteOnly);
                        image.save(&output, "PNG");
                        m_lastArtwork = QStringLiteral("data:image/png;base64,")
                                + QString::fromLatin1(png.toBase64());
                    }
                }
            }
            snapshot.insert(QStringLiteral("Artwork"), m_lastArtwork);
        }
        else
        {
            m_lastArtwork.clear();
            m_lastTrackKey.clear();
        }
    }
    catch (const winrt::hresult_error &)
    {
        snapshot.insert(QStringLiteral("Available"), false);
    }

    emit snapshotReady(snapshot);
}

void NowPlayingMediaWorker::performAction(const QString &action)
{
    bool useGlobalMediaKey = false;
    WORD fallbackKey = 0;
    if (action == QStringLiteral("toggle"))
        fallbackKey = VK_MEDIA_PLAY_PAUSE;
    else if (action == QStringLiteral("previous"))
        fallbackKey = VK_MEDIA_PREV_TRACK;
    else if (action == QStringLiteral("next"))
        fallbackKey = VK_MEDIA_NEXT_TRACK;

    try
    {
        const auto session = activeSession();
        if (!session)
        {
            useGlobalMediaKey = fallbackKey != 0;
        }
        else
        {
            const auto playbackInfo = session.GetPlaybackInfo();
            const auto controls = playbackInfo.Controls();
            if (action == QStringLiteral("toggle"))
            {
                const bool isPlaying = playbackInfo.PlaybackStatus()
                        == GlobalSystemMediaTransportControlsSessionPlaybackStatus::Playing;
                bool accepted = isPlaying ? session.TryPauseAsync().get()
                                          : session.TryPlayAsync().get();
                if (!accepted)
                    accepted = session.TryTogglePlayPauseAsync().get();
                useGlobalMediaKey = !accepted;
            }
            else if (action == QStringLiteral("previous"))
            {
                const bool accepted = controls.IsPreviousEnabled() && session.TrySkipPreviousAsync().get();
                useGlobalMediaKey = !accepted;
            }
            else if (action == QStringLiteral("next"))
            {
                const bool accepted = controls.IsNextEnabled() && session.TrySkipNextAsync().get();
                useGlobalMediaKey = !accepted;
            }
            else if (action == QStringLiteral("repeat") && controls.IsRepeatEnabled())
            {
                const auto current = session.GetPlaybackInfo().AutoRepeatMode();
                const int currentMode = current ? static_cast<int>(current.Value()) : 0;
                const int nextMode = (currentMode + 1) % 3;
                session.TryChangeAutoRepeatModeAsync(static_cast<Windows::Media::MediaPlaybackAutoRepeatMode>(nextMode)).get();
            }
            else if (action == QStringLiteral("shuffle") && controls.IsShuffleEnabled())
            {
                const auto current = session.GetPlaybackInfo().IsShuffleActive();
                session.TryChangeShuffleActiveAsync(!(current && current.Value())).get();
            }
        }
    }
    catch (const winrt::hresult_error &)
    {
        useGlobalMediaKey = fallbackKey != 0;
    }

    if (useGlobalMediaKey && fallbackKey != 0)
        sendMediaKey(fallbackKey);
    poll();
}
