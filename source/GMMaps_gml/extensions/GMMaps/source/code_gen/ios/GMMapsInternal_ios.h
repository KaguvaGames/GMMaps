// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMMapsInternal : NSObject
- (char*)__EXT_NATIVE__maps_get_version;
- (double)__EXT_NATIVE__maps_is_supported;
- (char*)__EXT_NATIVE__maps_last_error;
- (double)__EXT_NATIVE__maps_set_gui_size:(double)width arg1:(double)height;
- (double)__EXT_NATIVE__maps_shutdown;
- (double)__EXT_NATIVE__maps_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__maps_destroy:(double)map;
- (double)__EXT_NATIVE__maps_is_valid:(double)map;
- (double)__EXT_NATIVE__maps_set_rect:(double)map arg1:(double)x arg2:(double)y arg3:(double)width arg4:(double)height;
- (double)__EXT_NATIVE__maps_set_visible:(double)map arg1:(double)visible;
- (double)__EXT_NATIVE__maps_is_ready:(double)map;
- (double)__EXT_NATIVE__maps_set_camera:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__maps_get_camera:(double)map arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__maps_fit_bounds:(double)map arg1:(double)south arg2:(double)west arg3:(double)north arg4:(double)east arg5:(double)padding arg6:(double)duration_ms;
- (double)__EXT_NATIVE__maps_set_zoom_limits:(double)map arg1:(double)min_zoom arg2:(double)max_zoom;
- (double)__EXT_NATIVE__maps_set_type:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__maps_set_style_url:(double)map arg1:(char*)url;
- (double)__EXT_NATIVE__maps_set_gestures:(double)map arg1:(double)scroll arg2:(double)zoom arg3:(double)rotate arg4:(double)tilt;
- (double)__EXT_NATIVE__maps_set_controls:(double)map arg1:(double)compass arg2:(double)scale_bar;
- (double)__EXT_NATIVE__maps_set_user_location:(double)map arg1:(double)show arg2:(double)follow;
- (double)__EXT_NATIVE__maps_gui_to_world:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__maps_world_to_gui:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__maps_marker_add:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__maps_marker_update:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__maps_marker_set_position:(double)map arg1:(double)marker arg2:(double)latitude arg3:(double)longitude;
- (double)__EXT_NATIVE__maps_marker_set_image:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__maps_marker_clear_image:(double)map arg1:(double)marker;
- (double)__EXT_NATIVE__maps_marker_remove:(double)map arg1:(double)marker;
- (double)__EXT_NATIVE__maps_polyline_add:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__maps_polygon_add:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__maps_circle_add:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__maps_shape_set_points:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__maps_circle_set:(double)map arg1:(double)shape arg2:(double)latitude arg3:(double)longitude arg4:(double)radius;
- (double)__EXT_NATIVE__maps_shape_set_style:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__maps_shape_remove:(double)map arg1:(double)shape;
- (double)__EXT_NATIVE__maps_clear:(double)map;
- (double)__EXT_NATIVE__maps_location_permission_status;
- (double)__EXT_NATIVE__maps_location_permission_request:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__maps_geocode:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__maps_reverse_geocode:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__maps_snapshot:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__maps_snapshot_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__maps_snapshot_free:(double)request;
- (double)__EXT_NATIVE__GMMaps_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMMaps_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

