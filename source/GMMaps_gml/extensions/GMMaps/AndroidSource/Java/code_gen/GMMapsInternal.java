// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName};

import java.nio.ByteBuffer;
import java.util.*;
import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMFunction;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;
import ${YYAndroidPackageName}.codecs.*;
import ${YYAndroidPackageName}.enums.*;

public abstract class GMMapsInternal extends RunnerSocial implements GMMapsInterface {

    private final GMExtWire.DispatchQueue __dispatch_queue = new GMExtWire.DispatchQueue();
    public double __EXT_NATIVE__GMMaps_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __dispatch_queue.fetch(__ret_buffer);
    }

    private final Deque<ByteBuffer> __buffer_queue = new ArrayDeque<>();
    public double __EXT_NATIVE__GMMaps_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        __buffer_queue.offer(__arg_buffer);
        return 0;
    }

    public String __EXT_NATIVE__maps_get_version()
    {
        String __result = maps_get_version();
        return __result;
    }

    public double __EXT_NATIVE__maps_is_supported()
    {
        boolean __result = maps_is_supported();
        return __result ? 1.0 : 0.0;
    }

    public String __EXT_NATIVE__maps_last_error()
    {
        String __result = maps_last_error();
        return __result;
    }

    public double __EXT_NATIVE__maps_set_gui_size(double width, double height)
    {
        int __result = maps_set_gui_size((double)width, (double)height);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_shutdown()
    {
        maps_shutdown();
        return 0;
    }

    public double __EXT_NATIVE__maps_create(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: x, type: Float64
        double x = GMExtWire.readF64(__arg_buffer);

        // field: y, type: Float64
        double y = GMExtWire.readF64(__arg_buffer);

        // field: width, type: Float64
        double width = GMExtWire.readF64(__arg_buffer);

        // field: height, type: Float64
        double height = GMExtWire.readF64(__arg_buffer);

        // field: options, type: optional<struct MapsOptions>
        java.util.Optional<MapsOptions> options = java.util.Optional.empty();
        if (GMExtWire.readBool(__arg_buffer))
        {
            MapsOptions __opt_options = MapsOptionsCodec.read(__arg_buffer);
            options = java.util.Optional.of(__opt_options);
        }

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = maps_create(x, y, width, height, options, callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_destroy(double map)
    {
        int __result = maps_destroy((int)map);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_is_valid(double map)
    {
        boolean __result = maps_is_valid((int)map);
        return __result ? 1.0 : 0.0;
    }

    public double __EXT_NATIVE__maps_set_rect(double map, double x, double y, double width, double height)
    {
        int __result = maps_set_rect((int)map, (double)x, (double)y, (double)width, (double)height);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_set_visible(double map, double visible)
    {
        int __result = maps_set_visible((int)map, visible != 0);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_is_ready(double map)
    {
        boolean __result = maps_is_ready((int)map);
        return __result ? 1.0 : 0.0;
    }

    public double __EXT_NATIVE__maps_set_camera(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: map, type: Int32
        int map = GMExtWire.readI32(__arg_buffer);

        // field: camera, type: struct MapsCamera
        MapsCamera camera = MapsCameraCodec.read(__arg_buffer);

        // field: duration_ms, type: Int32
        int duration_ms = GMExtWire.readI32(__arg_buffer);

        int __result = maps_set_camera(map, camera, duration_ms);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_get_camera(double map, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        java.util.Optional<MapsCamera> __result = maps_get_camera((int)map);

        GMExtWire.order(__ret_buffer);
        GMExtWire.IByteWriter __ret_buffer_writer = new GMExtWire.GMBufferWriter(__ret_buffer);
        // return: __result, type: optional<struct MapsCamera>
        GMExtWire.writeBool(__ret_buffer_writer, __result != null && __result.isPresent());
        if (__result != null && __result.isPresent())
        {
            MapsCameraCodec.write(__ret_buffer_writer, __result.get());
        }

        return 0;
    }

    public double __EXT_NATIVE__maps_fit_bounds(double map, double south, double west, double north, double east, double padding, double duration_ms)
    {
        int __result = maps_fit_bounds((int)map, (double)south, (double)west, (double)north, (double)east, (double)padding, (int)duration_ms);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_set_zoom_limits(double map, double min_zoom, double max_zoom)
    {
        int __result = maps_set_zoom_limits((int)map, (double)min_zoom, (double)max_zoom);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_set_type(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: map, type: Int32
        int map = GMExtWire.readI32(__arg_buffer);

        // field: type, type: enum MapsType
        MapsType type = MapsType.from(GMExtWire.readI32(__arg_buffer));

        int __result = maps_set_type(map, type);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_set_style_url(double map, String url)
    {
        int __result = maps_set_style_url((int)map, url);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_set_gestures(double map, double scroll, double zoom, double rotate, double tilt)
    {
        int __result = maps_set_gestures((int)map, scroll != 0, zoom != 0, rotate != 0, tilt != 0);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_set_controls(double map, double compass, double scale_bar)
    {
        int __result = maps_set_controls((int)map, compass != 0, scale_bar != 0);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_set_user_location(double map, double show, double follow)
    {
        int __result = maps_set_user_location((int)map, show != 0, follow != 0);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_gui_to_world(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: map, type: Int32
        int map = GMExtWire.readI32(__arg_buffer);

        // field: x, type: Float64
        double x = GMExtWire.readF64(__arg_buffer);

        // field: y, type: Float64
        double y = GMExtWire.readF64(__arg_buffer);

        MapsPoint __result = maps_gui_to_world(map, x, y);

        GMExtWire.order(__ret_buffer);
        GMExtWire.IByteWriter __ret_buffer_writer = new GMExtWire.GMBufferWriter(__ret_buffer);
        // return: __result, type: struct MapsPoint
        MapsPointCodec.write(__ret_buffer_writer, __result);

        return 0;
    }

    public double __EXT_NATIVE__maps_world_to_gui(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: map, type: Int32
        int map = GMExtWire.readI32(__arg_buffer);

        // field: latitude, type: Float64
        double latitude = GMExtWire.readF64(__arg_buffer);

        // field: longitude, type: Float64
        double longitude = GMExtWire.readF64(__arg_buffer);

        MapsPoint __result = maps_world_to_gui(map, latitude, longitude);

        GMExtWire.order(__ret_buffer);
        GMExtWire.IByteWriter __ret_buffer_writer = new GMExtWire.GMBufferWriter(__ret_buffer);
        // return: __result, type: struct MapsPoint
        MapsPointCodec.write(__ret_buffer_writer, __result);

        return 0;
    }

    public double __EXT_NATIVE__maps_marker_add(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: map, type: Int32
        int map = GMExtWire.readI32(__arg_buffer);

        // field: marker, type: struct MapsMarker
        MapsMarker marker = MapsMarkerCodec.read(__arg_buffer);

        int __result = maps_marker_add(map, marker);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_marker_update(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: map, type: Int32
        int map = GMExtWire.readI32(__arg_buffer);

        // field: marker, type: Int32
        int marker = GMExtWire.readI32(__arg_buffer);

        // field: changes, type: struct MapsMarker
        MapsMarker changes = MapsMarkerCodec.read(__arg_buffer);

        int __result = maps_marker_update(map, marker, changes);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_marker_set_position(double map, double marker, double latitude, double longitude)
    {
        int __result = maps_marker_set_position((int)map, (int)marker, (double)latitude, (double)longitude);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_marker_set_image(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: map, type: Int32
        int map = GMExtWire.readI32(__arg_buffer);

        // field: marker, type: Int32
        int marker = GMExtWire.readI32(__arg_buffer);

        // field: buffer, type: Buffer
        java.nio.ByteBuffer buffer = __buffer_queue.poll();

        // field: offset, type: Int32
        int offset = GMExtWire.readI32(__arg_buffer);

        // field: width, type: Int32
        int width = GMExtWire.readI32(__arg_buffer);

        // field: height, type: Int32
        int height = GMExtWire.readI32(__arg_buffer);

        // field: scale, type: Float64
        double scale = GMExtWire.readF64(__arg_buffer);

        int __result = maps_marker_set_image(map, marker, buffer, offset, width, height, scale);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_marker_clear_image(double map, double marker)
    {
        int __result = maps_marker_clear_image((int)map, (int)marker);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_marker_remove(double map, double marker)
    {
        int __result = maps_marker_remove((int)map, (int)marker);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_polyline_add(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: map, type: Int32
        int map = GMExtWire.readI32(__arg_buffer);

        // field: points, type: Float64[]
        java.util.List<Double> points = GMExtWire.readList(__arg_buffer, bb -> GMExtWire.readF64(bb));

        // field: style, type: optional<struct MapsShapeStyle>
        java.util.Optional<MapsShapeStyle> style = java.util.Optional.empty();
        if (GMExtWire.readBool(__arg_buffer))
        {
            MapsShapeStyle __opt_style = MapsShapeStyleCodec.read(__arg_buffer);
            style = java.util.Optional.of(__opt_style);
        }

        int __result = maps_polyline_add(map, points, style);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_polygon_add(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: map, type: Int32
        int map = GMExtWire.readI32(__arg_buffer);

        // field: points, type: Float64[]
        java.util.List<Double> points = GMExtWire.readList(__arg_buffer, bb -> GMExtWire.readF64(bb));

        // field: style, type: optional<struct MapsShapeStyle>
        java.util.Optional<MapsShapeStyle> style = java.util.Optional.empty();
        if (GMExtWire.readBool(__arg_buffer))
        {
            MapsShapeStyle __opt_style = MapsShapeStyleCodec.read(__arg_buffer);
            style = java.util.Optional.of(__opt_style);
        }

        int __result = maps_polygon_add(map, points, style);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_circle_add(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: map, type: Int32
        int map = GMExtWire.readI32(__arg_buffer);

        // field: latitude, type: Float64
        double latitude = GMExtWire.readF64(__arg_buffer);

        // field: longitude, type: Float64
        double longitude = GMExtWire.readF64(__arg_buffer);

        // field: radius, type: Float64
        double radius = GMExtWire.readF64(__arg_buffer);

        // field: style, type: optional<struct MapsShapeStyle>
        java.util.Optional<MapsShapeStyle> style = java.util.Optional.empty();
        if (GMExtWire.readBool(__arg_buffer))
        {
            MapsShapeStyle __opt_style = MapsShapeStyleCodec.read(__arg_buffer);
            style = java.util.Optional.of(__opt_style);
        }

        int __result = maps_circle_add(map, latitude, longitude, radius, style);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_shape_set_points(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: map, type: Int32
        int map = GMExtWire.readI32(__arg_buffer);

        // field: shape, type: Int32
        int shape = GMExtWire.readI32(__arg_buffer);

        // field: points, type: Float64[]
        java.util.List<Double> points = GMExtWire.readList(__arg_buffer, bb -> GMExtWire.readF64(bb));

        int __result = maps_shape_set_points(map, shape, points);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_circle_set(double map, double shape, double latitude, double longitude, double radius)
    {
        int __result = maps_circle_set((int)map, (int)shape, (double)latitude, (double)longitude, (double)radius);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_shape_set_style(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: map, type: Int32
        int map = GMExtWire.readI32(__arg_buffer);

        // field: shape, type: Int32
        int shape = GMExtWire.readI32(__arg_buffer);

        // field: style, type: struct MapsShapeStyle
        MapsShapeStyle style = MapsShapeStyleCodec.read(__arg_buffer);

        int __result = maps_shape_set_style(map, shape, style);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_shape_remove(double map, double shape)
    {
        int __result = maps_shape_remove((int)map, (int)shape);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_clear(double map)
    {
        int __result = maps_clear((int)map);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_location_permission_status()
    {
        int __result = maps_location_permission_status();
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_location_permission_request(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = maps_location_permission_request(callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_geocode(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: address, type: String
        String address = GMExtWire.readString(__arg_buffer);

        // field: max_results, type: Int32
        int max_results = GMExtWire.readI32(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = maps_geocode(address, max_results, callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_reverse_geocode(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: latitude, type: Float64
        double latitude = GMExtWire.readF64(__arg_buffer);

        // field: longitude, type: Float64
        double longitude = GMExtWire.readF64(__arg_buffer);

        // field: max_results, type: Int32
        int max_results = GMExtWire.readI32(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = maps_reverse_geocode(latitude, longitude, max_results, callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_snapshot(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: options, type: struct MapsSnapshotOptions
        MapsSnapshotOptions options = MapsSnapshotOptionsCodec.read(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = maps_snapshot(options, callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_snapshot_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: request, type: Int32
        int request = GMExtWire.readI32(__arg_buffer);

        // field: buffer, type: Buffer
        java.nio.ByteBuffer buffer = __buffer_queue.poll();

        // field: offset, type: Int32
        int offset = GMExtWire.readI32(__arg_buffer);

        int __result = maps_snapshot_read(request, buffer, offset);
        return (double)__result;
    }

    public double __EXT_NATIVE__maps_snapshot_free(double request)
    {
        int __result = maps_snapshot_free((int)request);
        return (double)__result;
    }

}