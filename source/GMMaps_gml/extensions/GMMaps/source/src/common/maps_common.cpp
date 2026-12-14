#include "common/maps_common.h"

#include <cmath>
#include <cstring>
#include <map>
#include <mutex>

namespace gmmaps
{
    namespace
    {
        std::mutex g_error_mutex;
        std::string g_last_error;

        std::mutex g_gui_mutex;
        double g_gui_w = 0.0, g_gui_h = 0.0;

        std::mutex g_request_mutex;
        std::int32_t g_next_request = 1;

        struct Snapshot
        {
            std::int32_t width = 0, height = 0;
            std::vector<std::uint8_t> rgba;
        };
        std::mutex g_snap_mutex;
        std::map<std::int32_t, Snapshot> g_snapshots;

        constexpr double kEarthCircumference = 40075016.68557849; // meters, WGS 84 equator
        constexpr double kPi = 3.14159265358979323846;
    }

    std::int32_t fail(std::int32_t code, const std::string& message)
    {
        std::lock_guard<std::mutex> lock(g_error_mutex);
        g_last_error = message;
        return code;
    }

    std::int32_t ok()
    {
        std::lock_guard<std::mutex> lock(g_error_mutex);
        g_last_error.clear();
        return Ok;
    }

    std::string last_error()
    {
        std::lock_guard<std::mutex> lock(g_error_mutex);
        return g_last_error;
    }

    void set_gui_size(double w, double h)
    {
        std::lock_guard<std::mutex> lock(g_gui_mutex);
        g_gui_w = w;
        g_gui_h = h;
    }

    void get_gui_size(double& w, double& h)
    {
        std::lock_guard<std::mutex> lock(g_gui_mutex);
        w = g_gui_w;
        h = g_gui_h;
    }

    std::int32_t next_request_id()
    {
        std::lock_guard<std::mutex> lock(g_request_mutex);
        std::int32_t id = g_next_request++;
        if (g_next_request >= 0x7fffffff) g_next_request = 1;
        return id;
    }

    bool snapshot_store(std::int32_t request, std::int32_t width, std::int32_t height, std::vector<std::uint8_t>&& rgba)
    {
        std::lock_guard<std::mutex> lock(g_snap_mutex);
        if ((int)g_snapshots.size() >= kMaxSnapshots) return false;
        Snapshot s;
        s.width = width;
        s.height = height;
        s.rgba = std::move(rgba);
        g_snapshots[request] = std::move(s);
        return true;
    }

    std::int32_t snapshot_read(std::int32_t request, void* dest, std::uint64_t dest_size, std::int32_t offset)
    {
        std::lock_guard<std::mutex> lock(g_snap_mutex);
        auto it = g_snapshots.find(request);
        if (it == g_snapshots.end())
            return fail(InvalidHandle, "maps_snapshot_read: no finished snapshot with id " + std::to_string(request));
        if (dest == nullptr || offset < 0)
            return fail(InvalidArgument, "maps_snapshot_read: bad buffer or offset");
        const std::uint64_t need = it->second.rgba.size();
        if ((std::uint64_t)offset + need > dest_size)
            return fail(InvalidArgument, "maps_snapshot_read: the buffer needs " + std::to_string(need) +
                                             " bytes after the offset (width * height * 4)");
        std::memcpy(static_cast<std::uint8_t*>(dest) + offset, it->second.rgba.data(), (size_t)need);
        g_snapshots.erase(it);
        ok();
        return (std::int32_t)need;
    }

    std::int32_t snapshot_free(std::int32_t request)
    {
        std::lock_guard<std::mutex> lock(g_snap_mutex);
        if (g_snapshots.erase(request) == 0)
            return fail(InvalidHandle, "maps_snapshot_free: no finished snapshot with id " + std::to_string(request));
        return ok();
    }

    int snapshot_count()
    {
        std::lock_guard<std::mutex> lock(g_snap_mutex);
        return (int)g_snapshots.size();
    }

    void snapshot_clear()
    {
        std::lock_guard<std::mutex> lock(g_snap_mutex);
        g_snapshots.clear();
    }

    bool finite(double v) { return std::isfinite(v); }
    bool valid_lat(double v) { return std::isfinite(v) && v >= -90.0 && v <= 90.0; }
    bool valid_lon(double v) { return std::isfinite(v) && v >= -180.0 && v <= 180.0; }

    void gm_color_to_rgb(double gm_color, double& r, double& g, double& b)
    {
        std::uint32_t c = std::isfinite(gm_color) ? (std::uint32_t)((std::int64_t)gm_color & 0xffffff) : 0;
        r = (double)(c & 0xff) / 255.0;
        g = (double)((c >> 8) & 0xff) / 255.0;
        b = (double)((c >> 16) & 0xff) / 255.0;
    }

    double meters_per_point(double latitude, double zoom)
    {
        return kEarthCircumference * std::cos(latitude * kPi / 180.0) / (256.0 * std::pow(2.0, zoom));
    }

    double zoom_for_meters_per_point(double latitude, double mpp)
    {
        if (!(mpp > 0.0)) return 22.0;
        return std::log2(kEarthCircumference * std::cos(latitude * kPi / 180.0) / (256.0 * mpp));
    }

    gm_structs::MapsGeocodeResult geocode_failure(std::int32_t request, std::int32_t error, const std::string& message)
    {
        gm_structs::MapsGeocodeResult r{};
        r.request = request;
        r.error = error;
        r.message = message;
        return r;
    }

    gm_structs::MapsSnapshotResult snapshot_failure(std::int32_t request, std::int32_t error, const std::string& message)
    {
        gm_structs::MapsSnapshotResult r{};
        r.request = request;
        r.error = error;
        r.message = message;
        return r;
    }

    gm_structs::MapsPoint point_failure(std::int32_t error)
    {
        gm_structs::MapsPoint p{};
        p.error = error;
        return p;
    }

    gm_structs::MapsEvent make_event(std::int32_t type, std::int32_t map)
    {
        gm_structs::MapsEvent e{};
        e.type = type;
        e.map = map;
        return e;
    }
}
