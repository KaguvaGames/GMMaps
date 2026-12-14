// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName};
import ${YYAndroidPackageName}.GMExtWire.GMFunction;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.enums.*;
import ${YYAndroidPackageName}.records.*;

import java.util.Optional;
import java.util.List;

public interface GMMapsInterface {
    public String maps_get_version();
    public boolean maps_is_supported();
    public String maps_last_error();
    public int maps_set_gui_size(double width, double height);
    public void maps_shutdown();
    public int maps_create(double x, double y, double width, double height, java.util.Optional<MapsOptions> options, GMFunction callback);
    public int maps_destroy(int map);
    public boolean maps_is_valid(int map);
    public int maps_set_rect(int map, double x, double y, double width, double height);
    public int maps_set_visible(int map, boolean visible);
    public boolean maps_is_ready(int map);
    public int maps_set_camera(int map, MapsCamera camera, int duration_ms);
    public java.util.Optional<MapsCamera> maps_get_camera(int map);
    public int maps_fit_bounds(int map, double south, double west, double north, double east, double padding, int duration_ms);
    public int maps_set_zoom_limits(int map, double min_zoom, double max_zoom);
    public int maps_set_type(int map, MapsType type);
    public int maps_set_style_url(int map, String url);
    public int maps_set_gestures(int map, boolean scroll, boolean zoom, boolean rotate, boolean tilt);
    public int maps_set_controls(int map, boolean compass, boolean scale_bar);
    public int maps_set_user_location(int map, boolean show, boolean follow);
    public MapsPoint maps_gui_to_world(int map, double x, double y);
    public MapsPoint maps_world_to_gui(int map, double latitude, double longitude);
    public int maps_marker_add(int map, MapsMarker marker);
    public int maps_marker_update(int map, int marker, MapsMarker changes);
    public int maps_marker_set_position(int map, int marker, double latitude, double longitude);
    public int maps_marker_set_image(int map, int marker, java.nio.ByteBuffer buffer, int offset, int width, int height, double scale);
    public int maps_marker_clear_image(int map, int marker);
    public int maps_marker_remove(int map, int marker);
    public int maps_polyline_add(int map, java.util.List<Double> points, java.util.Optional<MapsShapeStyle> style);
    public int maps_polygon_add(int map, java.util.List<Double> points, java.util.Optional<MapsShapeStyle> style);
    public int maps_circle_add(int map, double latitude, double longitude, double radius, java.util.Optional<MapsShapeStyle> style);
    public int maps_shape_set_points(int map, int shape, java.util.List<Double> points);
    public int maps_circle_set(int map, int shape, double latitude, double longitude, double radius);
    public int maps_shape_set_style(int map, int shape, MapsShapeStyle style);
    public int maps_shape_remove(int map, int shape);
    public int maps_clear(int map);
    public int maps_location_permission_status();
    public int maps_location_permission_request(GMFunction callback);
    public int maps_geocode(String address, int max_results, GMFunction callback);
    public int maps_reverse_geocode(double latitude, double longitude, int max_results, GMFunction callback);
    public int maps_snapshot(MapsSnapshotOptions options, GMFunction callback);
    public int maps_snapshot_read(int request, java.nio.ByteBuffer buffer, int offset);
    public int maps_snapshot_free(int request);
}