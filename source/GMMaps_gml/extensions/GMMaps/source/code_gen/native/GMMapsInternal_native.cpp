// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMMapsInternal_native.h"
#include "GMMapsInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMMaps_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMMaps_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__maps_get_version()
{
    static std::string __result;
    __result = maps_get_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__maps_is_supported()
{
    auto&& __result = maps_is_supported();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__maps_last_error()
{
    static std::string __result;
    __result = maps_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__maps_set_gui_size(double width, double height)
{
    auto&& __result = maps_set_gui_size(static_cast<double>(width), static_cast<double>(height));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_shutdown()
{
    maps_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE__maps_create(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: width, type: Float64
    double width = gm::wire::codec::readValue<double>(__br);

    // field: height, type: Float64
    double height = gm::wire::codec::readValue<double>(__br);

    // field: options, type: optional<struct MapsOptions>
    std::optional<gm_structs::MapsOptions> options = gm::wire::codec::readOptional<gm_structs::MapsOptions>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = maps_create(x, y, width, height, options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_destroy(double map)
{
    auto&& __result = maps_destroy(static_cast<std::int32_t>(map));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_is_valid(double map)
{
    auto&& __result = maps_is_valid(static_cast<std::int32_t>(map));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_set_rect(double map, double x, double y, double width, double height)
{
    auto&& __result = maps_set_rect(static_cast<std::int32_t>(map), static_cast<double>(x), static_cast<double>(y), static_cast<double>(width), static_cast<double>(height));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_set_visible(double map, double visible)
{
    auto&& __result = maps_set_visible(static_cast<std::int32_t>(map), static_cast<bool>(visible));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_is_ready(double map)
{
    auto&& __result = maps_is_ready(static_cast<std::int32_t>(map));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_set_camera(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: map, type: Int32
    std::int32_t map = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: camera, type: struct MapsCamera
    gm_structs::MapsCamera camera = gm::wire::codec::readValue<gm_structs::MapsCamera>(__br);

    // field: duration_ms, type: Int32
    std::int32_t duration_ms = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = maps_set_camera(map, camera, duration_ms);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_get_camera(double map, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = maps_get_camera(static_cast<std::int32_t>(map));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct MapsCamera>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__maps_fit_bounds(double map, double south, double west, double north, double east, double padding, double duration_ms)
{
    auto&& __result = maps_fit_bounds(static_cast<std::int32_t>(map), static_cast<double>(south), static_cast<double>(west), static_cast<double>(north), static_cast<double>(east), static_cast<double>(padding), static_cast<std::int32_t>(duration_ms));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_set_zoom_limits(double map, double min_zoom, double max_zoom)
{
    auto&& __result = maps_set_zoom_limits(static_cast<std::int32_t>(map), static_cast<double>(min_zoom), static_cast<double>(max_zoom));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_set_type(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: map, type: Int32
    std::int32_t map = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: type, type: enum MapsType
    gm_enums::MapsType type = gm::wire::codec::readValue<gm_enums::MapsType>(__br);

    auto&& __result = maps_set_type(map, type);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_set_style_url(double map, char* url)
{
    auto&& __result = maps_set_style_url(static_cast<std::int32_t>(map), url);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_set_gestures(double map, double scroll, double zoom, double rotate, double tilt)
{
    auto&& __result = maps_set_gestures(static_cast<std::int32_t>(map), static_cast<bool>(scroll), static_cast<bool>(zoom), static_cast<bool>(rotate), static_cast<bool>(tilt));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_set_controls(double map, double compass, double scale_bar)
{
    auto&& __result = maps_set_controls(static_cast<std::int32_t>(map), static_cast<bool>(compass), static_cast<bool>(scale_bar));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_set_user_location(double map, double show, double follow)
{
    auto&& __result = maps_set_user_location(static_cast<std::int32_t>(map), static_cast<bool>(show), static_cast<bool>(follow));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_gui_to_world(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: map, type: Int32
    std::int32_t map = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    auto&& __result = maps_gui_to_world(map, x, y);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct MapsPoint
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__maps_world_to_gui(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: map, type: Int32
    std::int32_t map = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: latitude, type: Float64
    double latitude = gm::wire::codec::readValue<double>(__br);

    // field: longitude, type: Float64
    double longitude = gm::wire::codec::readValue<double>(__br);

    auto&& __result = maps_world_to_gui(map, latitude, longitude);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct MapsPoint
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__maps_marker_add(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: map, type: Int32
    std::int32_t map = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: marker, type: struct MapsMarker
    gm_structs::MapsMarker marker = gm::wire::codec::readValue<gm_structs::MapsMarker>(__br);

    auto&& __result = maps_marker_add(map, marker);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_marker_update(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: map, type: Int32
    std::int32_t map = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: marker, type: Int32
    std::int32_t marker = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: changes, type: struct MapsMarker
    gm_structs::MapsMarker changes = gm::wire::codec::readValue<gm_structs::MapsMarker>(__br);

    auto&& __result = maps_marker_update(map, marker, changes);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_marker_set_position(double map, double marker, double latitude, double longitude)
{
    auto&& __result = maps_marker_set_position(static_cast<std::int32_t>(map), static_cast<std::int32_t>(marker), static_cast<double>(latitude), static_cast<double>(longitude));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_marker_set_image(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: map, type: Int32
    std::int32_t map = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: marker, type: Int32
    std::int32_t marker = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: scale, type: Float64
    double scale = gm::wire::codec::readValue<double>(__br);

    auto&& __result = maps_marker_set_image(map, marker, buffer, offset, width, height, scale);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_marker_clear_image(double map, double marker)
{
    auto&& __result = maps_marker_clear_image(static_cast<std::int32_t>(map), static_cast<std::int32_t>(marker));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_marker_remove(double map, double marker)
{
    auto&& __result = maps_marker_remove(static_cast<std::int32_t>(map), static_cast<std::int32_t>(marker));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_polyline_add(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: map, type: Int32
    std::int32_t map = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: points, type: Float64[]
    std::vector<double> points = gm::wire::codec::readVector<double>(__br);

    // field: style, type: optional<struct MapsShapeStyle>
    std::optional<gm_structs::MapsShapeStyle> style = gm::wire::codec::readOptional<gm_structs::MapsShapeStyle>(__br);

    auto&& __result = maps_polyline_add(map, points, style);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_polygon_add(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: map, type: Int32
    std::int32_t map = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: points, type: Float64[]
    std::vector<double> points = gm::wire::codec::readVector<double>(__br);

    // field: style, type: optional<struct MapsShapeStyle>
    std::optional<gm_structs::MapsShapeStyle> style = gm::wire::codec::readOptional<gm_structs::MapsShapeStyle>(__br);

    auto&& __result = maps_polygon_add(map, points, style);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_circle_add(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: map, type: Int32
    std::int32_t map = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: latitude, type: Float64
    double latitude = gm::wire::codec::readValue<double>(__br);

    // field: longitude, type: Float64
    double longitude = gm::wire::codec::readValue<double>(__br);

    // field: radius, type: Float64
    double radius = gm::wire::codec::readValue<double>(__br);

    // field: style, type: optional<struct MapsShapeStyle>
    std::optional<gm_structs::MapsShapeStyle> style = gm::wire::codec::readOptional<gm_structs::MapsShapeStyle>(__br);

    auto&& __result = maps_circle_add(map, latitude, longitude, radius, style);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_shape_set_points(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: map, type: Int32
    std::int32_t map = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: shape, type: Int32
    std::int32_t shape = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: points, type: Float64[]
    std::vector<double> points = gm::wire::codec::readVector<double>(__br);

    auto&& __result = maps_shape_set_points(map, shape, points);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_circle_set(double map, double shape, double latitude, double longitude, double radius)
{
    auto&& __result = maps_circle_set(static_cast<std::int32_t>(map), static_cast<std::int32_t>(shape), static_cast<double>(latitude), static_cast<double>(longitude), static_cast<double>(radius));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_shape_set_style(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: map, type: Int32
    std::int32_t map = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: shape, type: Int32
    std::int32_t shape = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: style, type: struct MapsShapeStyle
    gm_structs::MapsShapeStyle style = gm::wire::codec::readValue<gm_structs::MapsShapeStyle>(__br);

    auto&& __result = maps_shape_set_style(map, shape, style);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_shape_remove(double map, double shape)
{
    auto&& __result = maps_shape_remove(static_cast<std::int32_t>(map), static_cast<std::int32_t>(shape));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_clear(double map)
{
    auto&& __result = maps_clear(static_cast<std::int32_t>(map));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_location_permission_status()
{
    auto&& __result = maps_location_permission_status();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_location_permission_request(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = maps_location_permission_request(callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_geocode(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: address, type: String
    std::string_view address = gm::wire::codec::readValue<std::string_view>(__br);

    // field: max_results, type: Int32
    std::int32_t max_results = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = maps_geocode(address, max_results, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_reverse_geocode(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: latitude, type: Float64
    double latitude = gm::wire::codec::readValue<double>(__br);

    // field: longitude, type: Float64
    double longitude = gm::wire::codec::readValue<double>(__br);

    // field: max_results, type: Int32
    std::int32_t max_results = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = maps_reverse_geocode(latitude, longitude, max_results, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_snapshot(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: options, type: struct MapsSnapshotOptions
    gm_structs::MapsSnapshotOptions options = gm::wire::codec::readValue<gm_structs::MapsSnapshotOptions>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = maps_snapshot(options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_snapshot_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: request, type: Int32
    std::int32_t request = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = maps_snapshot_read(request, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__maps_snapshot_free(double request)
{
    auto&& __result = maps_snapshot_free(static_cast<std::int32_t>(request));
    return static_cast<double>(__result);
}

