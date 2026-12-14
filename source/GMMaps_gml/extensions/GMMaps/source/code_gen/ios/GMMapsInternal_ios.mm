// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMMapsInternal_ios.h"
#import "native/GMMapsInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMMapsInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMMapsInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__maps_get_version
{
    return __EXT_NATIVE__maps_get_version();
}
- (double)__EXT_NATIVE__maps_is_supported
{
    return __EXT_NATIVE__maps_is_supported();
}
- (char*)__EXT_NATIVE__maps_last_error
{
    return __EXT_NATIVE__maps_last_error();
}
- (double)__EXT_NATIVE__maps_set_gui_size:(double)width arg1:(double)height
{
    return __EXT_NATIVE__maps_set_gui_size(width, height);
}
- (double)__EXT_NATIVE__maps_shutdown
{
    return __EXT_NATIVE__maps_shutdown();
}
- (double)__EXT_NATIVE__maps_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__maps_create(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__maps_destroy:(double)map
{
    return __EXT_NATIVE__maps_destroy(map);
}
- (double)__EXT_NATIVE__maps_is_valid:(double)map
{
    return __EXT_NATIVE__maps_is_valid(map);
}
- (double)__EXT_NATIVE__maps_set_rect:(double)map arg1:(double)x arg2:(double)y arg3:(double)width arg4:(double)height
{
    return __EXT_NATIVE__maps_set_rect(map, x, y, width, height);
}
- (double)__EXT_NATIVE__maps_set_visible:(double)map arg1:(double)visible
{
    return __EXT_NATIVE__maps_set_visible(map, visible);
}
- (double)__EXT_NATIVE__maps_is_ready:(double)map
{
    return __EXT_NATIVE__maps_is_ready(map);
}
- (double)__EXT_NATIVE__maps_set_camera:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__maps_set_camera(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__maps_get_camera:(double)map arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__maps_get_camera(map, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__maps_fit_bounds:(double)map arg1:(double)south arg2:(double)west arg3:(double)north arg4:(double)east arg5:(double)padding arg6:(double)duration_ms
{
    return __EXT_NATIVE__maps_fit_bounds(map, south, west, north, east, padding, duration_ms);
}
- (double)__EXT_NATIVE__maps_set_zoom_limits:(double)map arg1:(double)min_zoom arg2:(double)max_zoom
{
    return __EXT_NATIVE__maps_set_zoom_limits(map, min_zoom, max_zoom);
}
- (double)__EXT_NATIVE__maps_set_type:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__maps_set_type(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__maps_set_style_url:(double)map arg1:(char*)url
{
    return __EXT_NATIVE__maps_set_style_url(map, url);
}
- (double)__EXT_NATIVE__maps_set_gestures:(double)map arg1:(double)scroll arg2:(double)zoom arg3:(double)rotate arg4:(double)tilt
{
    return __EXT_NATIVE__maps_set_gestures(map, scroll, zoom, rotate, tilt);
}
- (double)__EXT_NATIVE__maps_set_controls:(double)map arg1:(double)compass arg2:(double)scale_bar
{
    return __EXT_NATIVE__maps_set_controls(map, compass, scale_bar);
}
- (double)__EXT_NATIVE__maps_set_user_location:(double)map arg1:(double)show arg2:(double)follow
{
    return __EXT_NATIVE__maps_set_user_location(map, show, follow);
}
- (double)__EXT_NATIVE__maps_gui_to_world:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__maps_gui_to_world(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__maps_world_to_gui:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__maps_world_to_gui(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__maps_marker_add:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__maps_marker_add(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__maps_marker_update:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__maps_marker_update(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__maps_marker_set_position:(double)map arg1:(double)marker arg2:(double)latitude arg3:(double)longitude
{
    return __EXT_NATIVE__maps_marker_set_position(map, marker, latitude, longitude);
}
- (double)__EXT_NATIVE__maps_marker_set_image:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__maps_marker_set_image(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__maps_marker_clear_image:(double)map arg1:(double)marker
{
    return __EXT_NATIVE__maps_marker_clear_image(map, marker);
}
- (double)__EXT_NATIVE__maps_marker_remove:(double)map arg1:(double)marker
{
    return __EXT_NATIVE__maps_marker_remove(map, marker);
}
- (double)__EXT_NATIVE__maps_polyline_add:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__maps_polyline_add(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__maps_polygon_add:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__maps_polygon_add(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__maps_circle_add:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__maps_circle_add(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__maps_shape_set_points:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__maps_shape_set_points(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__maps_circle_set:(double)map arg1:(double)shape arg2:(double)latitude arg3:(double)longitude arg4:(double)radius
{
    return __EXT_NATIVE__maps_circle_set(map, shape, latitude, longitude, radius);
}
- (double)__EXT_NATIVE__maps_shape_set_style:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__maps_shape_set_style(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__maps_shape_remove:(double)map arg1:(double)shape
{
    return __EXT_NATIVE__maps_shape_remove(map, shape);
}
- (double)__EXT_NATIVE__maps_clear:(double)map
{
    return __EXT_NATIVE__maps_clear(map);
}
- (double)__EXT_NATIVE__maps_location_permission_status
{
    return __EXT_NATIVE__maps_location_permission_status();
}
- (double)__EXT_NATIVE__maps_location_permission_request:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__maps_location_permission_request(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__maps_geocode:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__maps_geocode(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__maps_reverse_geocode:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__maps_reverse_geocode(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__maps_snapshot:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__maps_snapshot(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__maps_snapshot_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__maps_snapshot_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__maps_snapshot_free:(double)request
{
    return __EXT_NATIVE__maps_snapshot_free(request);
}
- (double)__EXT_NATIVE__GMMaps_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMMaps_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMMaps_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMMaps_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

