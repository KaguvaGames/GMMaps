// GMMaps: state shared by every backend (last error, GUI size, request ids, finished snapshots).
// Thread-safe: every function here takes its own lock.
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "native/GMMapsInternal_native.h"

namespace gmmaps
{
    constexpr const char* kVersion = "1.0.0";
    constexpr int kMaxMaps = 16;
    constexpr int kMaxSnapshots = 32;          // finished snapshots waiting for maps_snapshot_read
    constexpr int kMaxPendingRequests = 8;     // geocodes / snapshots running at once
    constexpr int kMaxImageSide = 2048;

    // MapsError values as plain ints (the generated enum is gm_enums::MapsError)
    enum Err : std::int32_t
    {
        Ok = 0,
        InvalidHandle = -1,
        InvalidArgument = -2,
        Unsupported = -3,
        NoView = -4,
        Busy = -5,
        NotFound = -6,
        Network = -7,
        PermissionDenied = -8,
        Failed = -9,
        Cancelled = -10,
        LimitReached = -11
    };

    // Last error: fail() stores the message and returns the code, ok() clears it.
    std::int32_t fail(std::int32_t code, const std::string& message);
    std::int32_t ok();
    std::string last_error();

    // GUI size set by maps_set_gui_size (0, 0 = window pixels)
    void set_gui_size(double w, double h);
    void get_gui_size(double& w, double& h);

    // Request ids for geocoding / snapshots (> 0, never reused while the game runs)
    std::int32_t next_request_id();

    // Finished snapshots: RGBA pixels kept until maps_snapshot_read / maps_snapshot_free / shutdown.
    // store returns false when kMaxSnapshots are already waiting.
    bool snapshot_store(std::int32_t request, std::int32_t width, std::int32_t height, std::vector<std::uint8_t>&& rgba);
    std::int32_t snapshot_read(std::int32_t request, void* dest, std::uint64_t dest_size, std::int32_t offset);
    std::int32_t snapshot_free(std::int32_t request);
    int snapshot_count();
    void snapshot_clear();

    // Validation helpers
    bool valid_lat(double v);
    bool valid_lon(double v);
    bool finite(double v);

    // GameMaker colour (0xBBGGRR) -> components 0..1
    void gm_color_to_rgb(double gm_color, double& r, double& g, double& b);

    // Web-map zoom <-> meters per point at a latitude (256-point tiles)
    double meters_per_point(double latitude, double zoom);
    double zoom_for_meters_per_point(double latitude, double mpp);

    // Ready-made failure payloads
    gm_structs::MapsGeocodeResult geocode_failure(std::int32_t request, std::int32_t error, const std::string& message);
    gm_structs::MapsSnapshotResult snapshot_failure(std::int32_t request, std::int32_t error, const std::string& message);
    gm_structs::MapsPoint point_failure(std::int32_t error);
    gm_structs::MapsEvent make_event(std::int32_t type, std::int32_t map);
}
