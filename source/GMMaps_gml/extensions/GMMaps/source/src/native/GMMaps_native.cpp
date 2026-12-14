// GMMaps on platforms without a native map view (Windows, Linux).
// Apple platforms use src/apple/GMMaps_apple.mm instead of this file (see src/CMakeLists.txt); Android is Java and
// HTML5 is JavaScript. Every call returns MapsError.Unsupported; async calls still answer their callback once, and a
// failed maps_create sends one Error event (map 0), the same as on the other platforms.

#include "GMMaps_native.h"
#include "common/maps_common.h"

using namespace gm::wire;
using namespace gm_structs;
using namespace gm_enums;

namespace
{
    std::int32_t unsupported(const char* fn)
    {
        return gmmaps::fail(gmmaps::Unsupported, std::string(fn) + ": GMMaps has no map view on this platform");
    }
}

std::string maps_get_version() { return std::string("GMMaps ") + gmmaps::kVersion + " (no map view)"; }
bool maps_is_supported() { return false; }
std::string maps_last_error() { return gmmaps::last_error(); }

std::int32_t maps_set_gui_size(double width, double height)
{
    if (!gmmaps::finite(width) || !gmmaps::finite(height) || width < 0 || height < 0)
        return gmmaps::fail(gmmaps::InvalidArgument, "maps_set_gui_size: width and height must be >= 0");
    gmmaps::set_gui_size(width, height);
    return gmmaps::ok();
}

void maps_shutdown() { gmmaps::snapshot_clear(); }

std::int32_t maps_create(double, double, double, double, const std::optional<MapsOptions>&, const GMFunction& callback)
{
    std::int32_t err = unsupported("maps_create");
    MapsEvent e = gmmaps::make_event((std::int32_t)MapsEventType::Error, 0);
    e.error = err;
    e.message = gmmaps::last_error();
    callback.call(e);
    return err;
}

std::int32_t maps_destroy(std::int32_t) { return unsupported("maps_destroy"); }
bool maps_is_valid(std::int32_t) { return false; }
std::int32_t maps_set_rect(std::int32_t, double, double, double, double) { return unsupported("maps_set_rect"); }
std::int32_t maps_set_visible(std::int32_t, bool) { return unsupported("maps_set_visible"); }
bool maps_is_ready(std::int32_t) { return false; }
std::int32_t maps_set_camera(std::int32_t, const MapsCamera&, std::int32_t) { return unsupported("maps_set_camera"); }
std::optional<MapsCamera> maps_get_camera(std::int32_t)
{
    unsupported("maps_get_camera");
    return std::nullopt;
}
std::int32_t maps_fit_bounds(std::int32_t, double, double, double, double, double, std::int32_t) { return unsupported("maps_fit_bounds"); }
std::int32_t maps_set_zoom_limits(std::int32_t, double, double) { return unsupported("maps_set_zoom_limits"); }
std::int32_t maps_set_type(std::int32_t, MapsType) { return unsupported("maps_set_type"); }
std::int32_t maps_set_style_url(std::int32_t, std::string_view) { return unsupported("maps_set_style_url"); }
std::int32_t maps_set_gestures(std::int32_t, bool, bool, bool, bool) { return unsupported("maps_set_gestures"); }
std::int32_t maps_set_controls(std::int32_t, bool, bool) { return unsupported("maps_set_controls"); }
std::int32_t maps_set_user_location(std::int32_t, bool, bool) { return unsupported("maps_set_user_location"); }
MapsPoint maps_gui_to_world(std::int32_t, double, double) { return gmmaps::point_failure(unsupported("maps_gui_to_world")); }
MapsPoint maps_world_to_gui(std::int32_t, double, double) { return gmmaps::point_failure(unsupported("maps_world_to_gui")); }
std::int32_t maps_marker_add(std::int32_t, const MapsMarker&) { return unsupported("maps_marker_add"); }
std::int32_t maps_marker_update(std::int32_t, std::int32_t, const MapsMarker&) { return unsupported("maps_marker_update"); }
std::int32_t maps_marker_set_position(std::int32_t, std::int32_t, double, double) { return unsupported("maps_marker_set_position"); }
std::int32_t maps_marker_set_image(std::int32_t, std::int32_t, GMBuffer, std::int32_t, std::int32_t, std::int32_t, double) { return unsupported("maps_marker_set_image"); }
std::int32_t maps_marker_clear_image(std::int32_t, std::int32_t) { return unsupported("maps_marker_clear_image"); }
std::int32_t maps_marker_remove(std::int32_t, std::int32_t) { return unsupported("maps_marker_remove"); }
std::int32_t maps_polyline_add(std::int32_t, const std::vector<double>&, const std::optional<MapsShapeStyle>&) { return unsupported("maps_polyline_add"); }
std::int32_t maps_polygon_add(std::int32_t, const std::vector<double>&, const std::optional<MapsShapeStyle>&) { return unsupported("maps_polygon_add"); }
std::int32_t maps_circle_add(std::int32_t, double, double, double, const std::optional<MapsShapeStyle>&) { return unsupported("maps_circle_add"); }
std::int32_t maps_shape_set_points(std::int32_t, std::int32_t, const std::vector<double>&) { return unsupported("maps_shape_set_points"); }
std::int32_t maps_circle_set(std::int32_t, std::int32_t, double, double, double) { return unsupported("maps_circle_set"); }
std::int32_t maps_shape_set_style(std::int32_t, std::int32_t, const MapsShapeStyle&) { return unsupported("maps_shape_set_style"); }
std::int32_t maps_shape_remove(std::int32_t, std::int32_t) { return unsupported("maps_shape_remove"); }
std::int32_t maps_clear(std::int32_t) { return unsupported("maps_clear"); }

std::int32_t maps_location_permission_status() { return (std::int32_t)MapsLocationPermission::Restricted; }

std::int32_t maps_location_permission_request(const GMFunction& callback)
{
    std::int32_t err = unsupported("maps_location_permission_request");
    MapsPermissionResult r{};
    r.status = (std::int32_t)MapsLocationPermission::Restricted;
    r.error = err;
    r.message = gmmaps::last_error();
    callback.call(r);
    return err;
}

std::int32_t maps_geocode(std::string_view, std::int32_t, const GMFunction& callback)
{
    std::int32_t err = unsupported("maps_geocode");
    callback.call(gmmaps::geocode_failure(0, err, gmmaps::last_error()));
    return err;
}

std::int32_t maps_reverse_geocode(double, double, std::int32_t, const GMFunction& callback)
{
    std::int32_t err = unsupported("maps_reverse_geocode");
    callback.call(gmmaps::geocode_failure(0, err, gmmaps::last_error()));
    return err;
}

std::int32_t maps_snapshot(const MapsSnapshotOptions&, const GMFunction& callback)
{
    std::int32_t err = unsupported("maps_snapshot");
    callback.call(gmmaps::snapshot_failure(0, err, gmmaps::last_error()));
    return err;
}

std::int32_t maps_snapshot_read(std::int32_t request, GMBuffer buffer, std::int32_t offset)
{
    return gmmaps::snapshot_read(request, buffer.data(), buffer.length(), offset);
}

std::int32_t maps_snapshot_free(std::int32_t request) { return gmmaps::snapshot_free(request); }
