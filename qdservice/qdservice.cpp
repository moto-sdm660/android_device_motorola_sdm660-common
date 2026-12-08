/*
 * Stub of the Qualcomm display QService.
 *
 * The camera HAL asks the vendor service manager for "display.qservice" and
 * waits five seconds for it, twice per open/close, when it is missing. Register
 * the name and answer nothing, which is all the HAL needs to stop waiting.
 */
#include <stdio.h>
#include <binder/Binder.h>
#include <binder/IPCThreadState.h>
#include <binder/IServiceManager.h>
#include <binder/ProcessState.h>
#include <utils/String16.h>

using namespace android;

int main() {
    ProcessState::initWithDriver("/dev/vndbinder");
    sp<ProcessState> ps = ProcessState::self();
    ps->setThreadPoolMaxThreadCount(1);
    ps->startThreadPool();

    sp<IServiceManager> sm = defaultServiceManager();
    if (sm == nullptr) {
        fprintf(stderr, "qdservice: no service manager\n");
        return 2;
    }
    status_t err = sm->addService(String16("display.qservice"), sp<BBinder>::make());
    if (err != OK) {
        fprintf(stderr, "qdservice: addService failed: %d\n", err);
        return 1;
    }
    IPCThreadState::self()->joinThreadPool();
    return 0;
}
