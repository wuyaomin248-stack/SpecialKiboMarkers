#pragma once
#include "cabbird/sdk/il2cpp.hpp"
#include "cabbird/sdk/localization.hpp"
#include <memory>
#include <string>
#include <string_view>

namespace special_kibo {
enum class ScanPhase { Idle, Queued, Preparing, Scanning, Suspended, Complete, Cancelled, MapChanged, Failed, Partial };
struct ScanSnapshot {
    ScanPhase phase{};
    std::int32_t map{};
    std::size_t completed{}, total{};
    std::string error;
    std::size_t unresolved{};
};
class MapScan final {
public:
    MapScan(const cabbird::sdk::Host&, const cabbird::sdk::Localizer&);
    ~MapScan();
    void Request();
    void Cancel() noexcept;
    [[nodiscard]] ScanSnapshot Snapshot() const;
    void Tick(const cabbird::sdk::il2cpp::Context&, std::string_view markerError = {}) noexcept;
    CabbirdStatusV1 Cleanup(const cabbird::sdk::il2cpp::Context&) noexcept;
    [[nodiscard]] bool Stopped() const noexcept;
    [[nodiscard]] bool InProgress() const noexcept;
private:
    struct Impl;
    std::unique_ptr<Impl> impl_;
};
} // namespace special_kibo
