#pragma once

#include "NowPlayingModuleInstanceData.h"
#include "PitikappModuleInstance.h"

#include <QThread>

class NowPlayingMediaWorker;

class NowPlayingModuleInstance final : public PitikappModuleInstance
{
public:
    NowPlayingModuleInstance();
    ~NowPlayingModuleInstance() override;
    void processData(const QVariantMap &data) override;

private:
    NowPlayingModuleInstanceData m_data;
    QThread m_workerThread;
    NowPlayingMediaWorker *m_worker = nullptr;
    QObject m_relay;
};
