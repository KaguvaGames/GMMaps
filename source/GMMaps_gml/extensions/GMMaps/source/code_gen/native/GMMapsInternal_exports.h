// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMMaps_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMMaps_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__maps_get_version();
GMEXPORT double __EXT_NATIVE__maps_is_supported();
GMEXPORT char* __EXT_NATIVE__maps_last_error();
GMEXPORT double __EXT_NATIVE__maps_set_gui_size(double width, double height);
GMEXPORT double __EXT_NATIVE__maps_shutdown();
GMEXPORT double __EXT_NATIVE__maps_create(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__maps_destroy(double map);
GMEXPORT double __EXT_NATIVE__maps_is_valid(double map);
GMEXPORT double __EXT_NATIVE__maps_set_rect(double map, double x, double y, double width, double height);
GMEXPORT double __EXT_NATIVE__maps_set_visible(double map, double visible);
GMEXPORT double __EXT_NATIVE__maps_is_ready(double map);
GMEXPORT double __EXT_NATIVE__maps_set_camera(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__maps_get_camera(double map, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__maps_fit_bounds(double map, double south, double west, double north, double east, double padding, double duration_ms);
GMEXPORT double __EXT_NATIVE__maps_set_zoom_limits(double map, double min_zoom, double max_zoom);
GMEXPORT double __EXT_NATIVE__maps_set_type(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__maps_set_style_url(double map, char* url);
GMEXPORT double __EXT_NATIVE__maps_set_gestures(double map, double scroll, double zoom, double rotate, double tilt);
GMEXPORT double __EXT_NATIVE__maps_set_controls(double map, double compass, double scale_bar);
GMEXPORT double __EXT_NATIVE__maps_set_user_location(double map, double show, double follow);
GMEXPORT double __EXT_NATIVE__maps_gui_to_world(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__maps_world_to_gui(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__maps_marker_add(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__maps_marker_update(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__maps_marker_set_position(double map, double marker, double latitude, double longitude);
GMEXPORT double __EXT_NATIVE__maps_marker_set_image(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__maps_marker_clear_image(double map, double marker);
GMEXPORT double __EXT_NATIVE__maps_marker_remove(double map, double marker);
GMEXPORT double __EXT_NATIVE__maps_polyline_add(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__maps_polygon_add(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__maps_circle_add(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__maps_shape_set_points(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__maps_circle_set(double map, double shape, double latitude, double longitude, double radius);
GMEXPORT double __EXT_NATIVE__maps_shape_set_style(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__maps_shape_remove(double map, double shape);
GMEXPORT double __EXT_NATIVE__maps_clear(double map);
GMEXPORT double __EXT_NATIVE__maps_location_permission_status();
GMEXPORT double __EXT_NATIVE__maps_location_permission_request(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__maps_geocode(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__maps_reverse_geocode(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__maps_snapshot(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__maps_snapshot_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__maps_snapshot_free(double request);

