// Run production scan and UI callbacks against a failing SDK cleanup boundary.
#include "cabbird/sdk/il2cpp.hpp"
#include "cabbird/sdk/localization.hpp"
#include <memory>
#include <string>
#define private public
#include "map_scan.hpp"
#undef private
#include "map_scan.cpp"
#include "plugin.cpp"
#include <chrono>
#include <cstdio>
#include <cstdlib>

namespace recovery_test {
using namespace cabbird::sdk;
unsigned checks{}, releases{}, roots{}, retryButtons{};
bool releaseFails{true}, clickRetry{};
#define CHECK(value) do { ++checks; if (!(value)) { std::fprintf(stderr, "FAIL %d: %s\n", __LINE__, #value); std::exit(1); } } while (false)
void CABBIRD_CALL Log(void*, std::uint32_t, CabbirdStringViewV1) {}
CabbirdStatusV1 CABBIRD_CALL ReleaseHook(void*, CabbirdGenerationHandleV1) {
    ++releases;
    return {static_cast<std::uint32_t>(releaseFails ? CABBIRD_STATUS_V1_FAILED : CABBIRD_STATUS_V1_NOT_FOUND), 0, {}};
}
void CABBIRD_CALL FreeRoot(CabbirdIl2CppGCHandleV1) { ++roots; }
Object* CABBIRD_CALL Invoke(const Method*, void*, void**, Object**) {
    static bool created = false;
    return reinterpret_cast<Object*>(&created);
}
void* CABBIRD_CALL Unbox(Object* object) { return object; }
void CABBIRD_CALL Text(void*, CabbirdStringViewV1) {}
void CABBIRD_CALL SameLine(void*, float, float) {}
int CABBIRD_CALL Button(void*, CabbirdStringViewV1 label, float, float, int enabled) {
    if (std::string_view(label.data, label.size) != "Retry cleanup" || !enabled) return 0;
    ++retryButtons;
    return clickRetry;
}
CabbirdStatusV1 CABBIRD_CALL WindowState(void*, CabbirdGenerationHandleV1, CabbirdWindowStateV1* out) {
    out->open = 1; return Ok();
}
CabbirdStatusV1 CABBIRD_CALL BeginWindow(void*, CabbirdGenerationHandleV1, std::uint32_t, std::int32_t* out) {
    *out = 1; return Ok();
}
CabbirdStatusV1 CABBIRD_CALL EndWindow(void*, CabbirdGenerationHandleV1) { return Ok(); }
}

int main() {
    using namespace recovery_test;
    using special_kibo::ScanPhase;
    CabbirdCoreServiceV1 core{}; core.log = Log;
    CabbirdHookServiceV1 hooks{}; hooks.release = ReleaseHook;
    CabbirdIl2CppApiV1 api{}; api.struct_size = sizeof(api); api.api_version = 1;
    api.il2cpp_gchandle_free = FreeRoot; api.il2cpp_runtime_invoke = Invoke; api.il2cpp_object_unbox = Unbox;
    const Runtime runtime(api);
    ::Context context(nullptr); context.core = &core;
    context.scan = std::make_unique<special_kibo::MapScan>(Host(nullptr), context.text);
    auto& scan = *context.scan;
    auto& impl = *scan.impl_;
    impl.core = &core; impl.hooks = &hooks;
    impl.available = impl.bound = impl.scanning = true; impl.busy.store(true);
    impl.hook = {1, 1};
    impl.network = reinterpret_cast<CabbirdIl2CppGCHandleV1>(1);
    impl.worldMap = reinterpret_cast<CabbirdIl2CppGCHandleV1>(2);
    impl.stateService = reinterpret_cast<CabbirdIl2CppGCHandleV1>(3);
    impl.worldCreated = reinterpret_cast<const Method*>(1);
    impl.mapId = 100; impl.centers.resize(2); impl.index = 1;

    scan.Cancel(); scan.Tick(runtime);
    CHECK(scan.Snapshot().phase == ScanPhase::Failed);
    CHECK(scan.InProgress() && !scan.Stopped() && roots == 0);
    CHECK(impl.available); // A transient cleanup fault must not disable the scanner.
    CHECK(scan.Snapshot().error.find("cleanup pending") != std::string::npos);
    const auto failedReleases = releases;
    for (unsigned i{}; i != 20; ++i) scan.Tick(runtime);
    CHECK(releases == failedReleases); // No automatic retry or scan loop.
    scan.Request(); OnScan(&context, {}, nullptr);
    CHECK(!impl.requested.load() && scan.Snapshot().phase == ScanPhase::Failed);

    CabbirdUiServiceV1 ui{}; ui.text = Text; ui.same_line = SameLine; ui.button_enabled = Button;
    CabbirdWindowServiceV1 windows{};
    windows.state = WindowState; windows.begin = BeginWindow; windows.end = EndWindow;
    context.ui = &ui; context.windows = &windows; context.window = {1, 1};
    context.running.store(true); context.hotkeyBound.store(true);
    clickRetry = true; Draw(&context, &ui); clickRetry = false;
    CHECK(retryButtons == 1 && impl.cancelRequested.load() && releases == failedReleases);
    scan.Tick(runtime);
    CHECK(scan.Snapshot().phase == ScanPhase::Failed && impl.available);
    CHECK(scan.InProgress() && !scan.Stopped() && roots == 0);

    releaseFails = false;
    clickRetry = true; Draw(&context, &ui); clickRetry = false;
    CHECK(retryButtons == 2);
    scan.Tick(runtime);
    CHECK(!scan.InProgress() && scan.Stopped() && roots == 3 && impl.available);
    CHECK(scan.Snapshot().phase == ScanPhase::Cancelled);
    CHECK(scan.Snapshot().completed == 1 && scan.Snapshot().total == 2);
    const auto cleanedReleases = releases;
    scan.Cancel(); scan.Tick(runtime);
    CHECK(roots == 3 && releases == cleanedReleases);

    OnScan(&context, {}, nullptr);
    CHECK(scan.InProgress() && scan.Snapshot().phase == ScanPhase::Queued);
    scan.Tick(runtime);
    CHECK(scan.InProgress() && scan.Snapshot().phase == ScanPhase::Preparing && impl.requested.load());
    impl.readinessWaitStarted = std::chrono::steady_clock::now() - std::chrono::seconds(31);
    scan.Tick(runtime);
    CHECK(!scan.InProgress() && scan.Snapshot().phase == ScanPhase::Failed);
    CHECK(scan.Snapshot().error.find("wait for the character") != std::string::npos);
    scan.Tick(runtime);
    CHECK(!scan.InProgress() && roots == 3 && releases == cleanedReleases);
    CHECK(Succeeded(scan.Cleanup(runtime)) && roots == 3);

    // A map transition must report failure rather than success while cleanup is pending.
    releaseFails = true;
    impl.scanning = true; impl.busy.store(true); impl.hook = {2, 1};
    impl.network = reinterpret_cast<CabbirdIl2CppGCHandleV1>(4);
    impl.mapId = 100; impl.centers.resize(3); impl.index = 2;
    scan.Tick(runtime, "marker unavailable while leaving map");
    CHECK(scan.Snapshot().phase == ScanPhase::Failed && scan.InProgress() && impl.available);
    CHECK(scan.Snapshot().error.find("hook.release") != std::string::npos && roots == 3);
    releaseFails = false; scan.Cancel(); scan.Tick(runtime);
    CHECK(scan.Stopped() && !scan.InProgress() && roots == 4);
    CHECK(scan.Snapshot().completed == 2 && scan.Snapshot().total == 3);

    OnScan(&context, {}, nullptr);
    scan.Tick(runtime, "marker metadata unavailable");
    CHECK(scan.InProgress() && impl.requested.load() && scan.Snapshot().phase == ScanPhase::Preparing);
    CHECK(scan.Stopped() && roots == 4);
    scan.Cancel(); scan.Tick(runtime);
    CHECK(!scan.InProgress() && scan.Stopped() && scan.Snapshot().phase == ScanPhase::Cancelled);

    std::printf("PASS %u recovery checks: cleanup failure, UI retry, NOT_FOUND, roots, readiness queue/timeout/cancel, manual rescan, map transition\n", checks);
}
