// The self-test runs as numbered steps; a step that waits for a callback polls here every frame until its deadline.
if (done) exit;
var _first = !step_started;
if (_first) { step_started = true; step_time = current_time; }
var _elapsed = (current_time - step_time) / 1000;
var _next = false;

// Android: one call to the map every frame; when the screen is rotated or resized during the run, Android's main thread
// waits for the game's frame, and the call must answer at once (Failed), never freeze the frame.
if (os_type == os_android && map > 0 && maps_is_valid(map))
{
    var _ft = get_timer();
    if (is_undefined(maps_get_camera(map))) frame_fails++;
    frame_max_ms = max(frame_max_ms, (get_timer() - _ft) / 1000);
}

if (!supported)
{
    // ---------------------------------------------------------------------------------------------------- no map view
    switch (step)
    {
        case 0:
            check("maps_is_supported() is false here", maps_is_supported() == false);
            expect("maps_set_gui_size works anyway", maps_set_gui_size(MAPS_GUI_W, global.maps_gui_h), MapsError.Ok);
            map = maps_create(10, 10, 100, 100, undefined, method(self, on_event));
            expect("maps_create -> Unsupported", map, MapsError.Unsupported);
            map = 0;
            expect("maps_destroy -> Unsupported", maps_destroy(1), MapsError.Unsupported);
            check("maps_get_camera -> undefined", is_undefined(maps_get_camera(1)));
            expect("maps_marker_add -> Unsupported", maps_marker_add(1, new MapsMarker()), MapsError.Unsupported);
            expect("maps_geocode -> Unsupported", maps_geocode("Paris", 1, function(_r) { answer("g", _r); }), MapsError.Unsupported);
            var _o = new MapsSnapshotOptions();
            _o.latitude = 0; _o.longitude = 0; _o.zoom = 1; _o.width = 8; _o.height = 8;
            expect("maps_snapshot -> Unsupported", maps_snapshot(_o, function(_r) { answer("s", _r); }), MapsError.Unsupported);
            expect("maps_location_permission_request -> Unsupported", maps_location_permission_request(function(_r) { answers[$ "perm"] = (answers[$ "perm"] ?? 0) + 1; }), MapsError.Unsupported);
            _next = true;
            break;
        case 1:
            if (_elapsed < 1) break;
            check("maps_create failure sent one Error event (map 0)", array_length(events) == 1 && events[0].type == MapsEventType.Error && events[0].map == 0, $"{array_length(events)} events");
            check("geocode callback ran once with Unsupported", (answers[$ "g0"] ?? 0) == 1);
            check("snapshot callback ran once with Unsupported", (answers[$ "s0"] ?? 0) == 1);
            check("permission callback ran once", (answers[$ "perm"] ?? 0) == 1);
            step = 99;
            step_started = false;
            break;
    }
}
else switch (step)
{
    // ---------------------------------------------------------------------------------------------------------- 0
    case 0:
        // Android: while the app starts, its main thread waits for the game's frame; calls in that frame must answer
        // Failed at once (call again later), never freeze the game. Retry until GMMaps answers.
        if (os_type == os_android && !probe_done)
        {
            var _t0 = get_timer();
            var _pr = maps_set_gui_size(MAPS_GUI_W, global.maps_gui_h);
            probe_max_ms = max(probe_max_ms, (get_timer() - _t0) / 1000);
            probe_tries++;
            if (_pr == MapsError.Failed && _elapsed < 20) break;
            probe_done = true;
            log($"     first answer after {probe_tries} frames, slowest call {round(probe_max_ms)} ms: {maps_error_name(_pr)} {_pr == MapsError.Ok ? "" : maps_last_error()}");
            check("Android: no call freezes a start-up frame (each under 1 s)", probe_max_ms < 1000, $"{round(probe_max_ms)} ms");
        }
        check("maps_get_version", string_pos("GMMaps", maps_get_version()) == 1, maps_get_version());
        check("maps_is_supported", maps_is_supported());
        expect("maps_set_gui_size", maps_set_gui_size(MAPS_GUI_W, global.maps_gui_h), MapsError.Ok);
        expect("maps_set_gui_size(-1) -> InvalidArgument", maps_set_gui_size(-1, 10), MapsError.InvalidArgument);
        maps_set_gui_size(MAPS_GUI_W, global.maps_gui_h);
        expect("maps_destroy(9999) -> InvalidHandle", maps_destroy(9999), MapsError.InvalidHandle);
        check("maps_is_valid(9999) is false", maps_is_valid(9999) == false);
        check("maps_get_camera(9999) is undefined", is_undefined(maps_get_camera(9999)));
        expect("maps_marker_add on a bad map -> InvalidHandle", maps_marker_add(9999, new MapsMarker()), MapsError.InvalidHandle);
        var _bad = maps_create(0, 0, 0, 100, undefined, method(self, on_event));
        expect("maps_create(width 0) -> InvalidArgument", _bad, MapsError.InvalidArgument);
        var _o = new MapsOptions();
        _o.latitude = 48.8566;
        _o.longitude = 2.3522;
        _o.zoom = 12;
        map = maps_create(map_rect[0], map_rect[1], map_rect[2], map_rect[3], _o, method(self, on_event));
        check("maps_create -> handle", map > 0, $"{maps_error_name(map)}: {maps_last_error()}");
        check("maps_is_valid(map)", map > 0 && maps_is_valid(map));
        _next = true;
        break;

    // ---------------------------------------------------------------------------------------------------------- 1
    case 1: // wait for Ready
        if (map <= 0) { _next = true; break; }
        var _ev = find_event(MapsEventType.Ready, map);
        var _er = find_event(MapsEventType.Error, map);
        if (!is_undefined(_ev) || !is_undefined(_er) || _elapsed > 25)
        {
            check("failed maps_create sent one Error event (map 0)", !is_undefined(find_event(MapsEventType.Error, 0)));
            check("map Ready event", !is_undefined(_ev), is_undefined(_er) ? "timeout" : _er.message);
            check("maps_is_ready", maps_is_ready(map));
            log($"ready after {string_format(_elapsed, 1, 2)} s");
            _next = true;
        }
        break;

    // ---------------------------------------------------------------------------------------------------------- 2
    case 2: // camera and conversions (jumps: no waiting)
        var _c = maps_get_camera(map);
        check("maps_get_camera start", is_struct(_c) && near(_c.latitude, 48.8566, 0.001) && near(_c.longitude, 2.3522, 0.001) && near(_c.zoom, 12, 0.05),
              is_struct(_c) ? $"{_c.latitude}, {_c.longitude} z{_c.zoom}" : "undefined");
        var _set = new MapsCamera();
        _set.zoom = 14;
        _set.bearing = 30;
        expect("maps_set_camera zoom 14 bearing 30", maps_set_camera(map, _set, 0), MapsError.Ok);
        _c = maps_get_camera(map);
        check("camera zoom 14 kept center", is_struct(_c) && near(_c.zoom, 14, 0.05) && near(_c.bearing, 30, 1) && near(_c.latitude, 48.8566, 0.001),
              is_struct(_c) ? $"{_c.latitude}, {_c.longitude} z{_c.zoom} b{_c.bearing}" : "undefined");
        _set = new MapsCamera();
        _set.latitude = 100;
        expect("maps_set_camera latitude 100 -> InvalidArgument", maps_set_camera(map, _set, 0), MapsError.InvalidArgument);
        _set = new MapsCamera();
        _set.bearing = 0;
        maps_set_camera(map, _set, 0);
        var _cx = map_rect[0] + map_rect[2] / 2, _cy = map_rect[1] + map_rect[3] / 2;
        var _p = maps_world_to_gui(map, 48.8566, 2.3522);
        check("maps_world_to_gui(center) = rect center", _p.error == MapsError.Ok && near(_p.x, _cx, 2) && near(_p.y, _cy, 2) && _p.visible, $"{_p.x},{_p.y} want {_cx},{_cy}");
        var _w = maps_gui_to_world(map, _cx, _cy);
        check("maps_gui_to_world(rect center) = center", _w.error == MapsError.Ok && near(_w.latitude, 48.8566, 0.0005) && near(_w.longitude, 2.3522, 0.0005) && _w.visible, $"{_w.latitude},{_w.longitude}");
        var _far = maps_world_to_gui(map, 35.6762, 139.6503);
        check("maps_world_to_gui(Tokyo) not visible", _far.error == MapsError.Ok && !_far.visible);
        // 1 km east at zoom 14: 2^14*256 / 40075 km * cos(lat) ~ 68.6 GUI units at 1 GUI unit = 1 point... only check direction
        var _east = maps_world_to_gui(map, 48.8566, 2.3622);
        check("east is to the right", _east.x > _p.x + 10 && near(_east.y, _p.y, 2), $"{_east.x},{_east.y}");
        _next = true;
        break;

    // ---------------------------------------------------------------------------------------------------------- 3
    case 3: // markers
        var _m = new MapsMarker();
        expect("maps_marker_add without position -> InvalidArgument", maps_marker_add(map, _m), MapsError.InvalidArgument);
        _m.latitude = 48.8584;
        _m.longitude = 2.2945;
        _m.title = "Eiffel";
        var _id = maps_marker_add(map, _m);
        check("maps_marker_add -> id", _id > 0, maps_error_name(_id));
        var _id2 = maps_marker_add(map, _m);
        check("second marker gets another id", _id2 > 0 && _id2 != _id);
        var _ch = new MapsMarker();
        _ch.title = "Tour Eiffel";
        _ch.color = c_blue;
        _ch.alpha = 0.8;
        expect("maps_marker_update", maps_marker_update(map, _id, _ch), MapsError.Ok);
        expect("maps_marker_set_position", maps_marker_set_position(map, _id, 48.86, 2.30), MapsError.Ok);
        expect("maps_marker_set_position lat 100 -> InvalidArgument", maps_marker_set_position(map, _id, 100, 2.30), MapsError.InvalidArgument);
        var _s = maps_demo_boat_surface(32);
        expect("maps_marker_set_surface", maps_marker_set_surface(map, _id, _s, 2), MapsError.Ok);
        surface_free(_s);
        var _small = buffer_create(16, buffer_fixed, 1);
        expect("maps_marker_set_image small buffer -> InvalidArgument", maps_marker_set_image(map, _id, _small, 0, 8, 8, 1), MapsError.InvalidArgument);
        buffer_delete(_small);
        _ch = new MapsMarker();
        _ch.rotation = 45;
        _ch.flat = true;
        _ch.anchor_x = 0.5;
        _ch.anchor_y = 0.5;
        expect("maps_marker_update rotation / flat", maps_marker_update(map, _id, _ch), MapsError.Ok);
        expect("maps_marker_clear_image", maps_marker_clear_image(map, _id), MapsError.Ok);
        expect("maps_marker_remove", maps_marker_remove(map, _id), MapsError.Ok);
        expect("maps_marker_remove again -> InvalidHandle", maps_marker_remove(map, _id), MapsError.InvalidHandle);
        expect("maps_marker_update removed -> InvalidHandle", maps_marker_update(map, _id, _ch), MapsError.InvalidHandle);
        _next = true;
        break;

    // ---------------------------------------------------------------------------------------------------------- 4
    case 4: // shapes
        var _st = new MapsShapeStyle();
        _st.stroke_color = c_red;
        _st.stroke_width = 4;
        var _l = maps_polyline_add(map, [48.85, 2.33, 48.86, 2.36], _st);
        check("maps_polyline_add -> id", _l > 0, maps_error_name(_l));
        expect("maps_polyline_add 1 point -> InvalidArgument", maps_polyline_add(map, [48.85, 2.33], undefined), MapsError.InvalidArgument);
        expect("maps_polyline_add odd array -> InvalidArgument", maps_polyline_add(map, [48.85, 2.33, 48.86], undefined), MapsError.InvalidArgument);
        var _pg = maps_polygon_add(map, [48.85, 2.33, 48.86, 2.36, 48.84, 2.37], undefined);
        check("maps_polygon_add -> id", _pg > 0 && _pg != _l, maps_error_name(_pg));
        expect("maps_polygon_add 2 points -> InvalidArgument", maps_polygon_add(map, [48.85, 2.33, 48.86, 2.36], undefined), MapsError.InvalidArgument);
        var _ci = maps_circle_add(map, 48.8566, 2.3522, 300, undefined);
        check("maps_circle_add -> id", _ci > 0 && _ci != _pg, maps_error_name(_ci));
        expect("maps_circle_add radius 0 -> InvalidArgument", maps_circle_add(map, 48.8566, 2.3522, 0, undefined), MapsError.InvalidArgument);
        expect("maps_shape_set_points", maps_shape_set_points(map, _l, [48.85, 2.33, 48.86, 2.36, 48.87, 2.35]), MapsError.Ok);
        expect("maps_shape_set_points on a circle -> InvalidArgument", maps_shape_set_points(map, _ci, [48.85, 2.33, 48.86, 2.36]), MapsError.InvalidArgument);
        expect("maps_circle_set", maps_circle_set(map, _ci, 48.857, 2.353, 500), MapsError.Ok);
        expect("maps_circle_set on a line -> InvalidArgument", maps_circle_set(map, _l, 48.857, 2.353, 500), MapsError.InvalidArgument);
        _st = new MapsShapeStyle();
        _st.fill_color = c_green;
        _st.fill_alpha = 0.5;
        _st.z_index = 3;
        expect("maps_shape_set_style", maps_shape_set_style(map, _pg, _st), MapsError.Ok);
        expect("maps_shape_remove", maps_shape_remove(map, _pg), MapsError.Ok);
        expect("maps_shape_remove again -> InvalidHandle", maps_shape_remove(map, _pg), MapsError.InvalidHandle);
        _next = true;
        break;

    // ---------------------------------------------------------------------------------------------------------- 5
    case 5: // look, controls, view
        expect("maps_set_type Standard", maps_set_type(map, MapsType.Standard), MapsError.Ok);
        expect("maps_set_type Muted", maps_set_type(map, MapsType.Muted), MapsError.Ok);
        expect("maps_set_type Dark", maps_set_type(map, MapsType.Dark), MapsError.Ok);
        var _sat = maps_set_type(map, MapsType.Satellite);
        check("maps_set_type Satellite -> Ok or Unsupported", _sat == MapsError.Ok || _sat == MapsError.Unsupported, maps_error_name(_sat));
        log("     satellite: " + maps_error_name(_sat));
        maps_set_type(map, MapsType.Standard);
        var _su = maps_set_style_url(map, MAPS_PHONE_TEST ? MAPS_OFFLINE_STYLE : "https://tiles.openfreemap.org/styles/liberty");
        check("maps_set_style_url -> Ok (MapLibre) or Unsupported (MapKit)", _su == MapsError.Ok || _su == MapsError.Unsupported, maps_error_name(_su));
        log("     style url: " + maps_error_name(_su));
        expect("maps_set_gestures", maps_set_gestures(map, true, true, false, false), MapsError.Ok);
        expect("maps_set_controls", maps_set_controls(map, true, true), MapsError.Ok);
        expect("maps_set_zoom_limits", maps_set_zoom_limits(map, 2, 18), MapsError.Ok);
        expect("maps_set_zoom_limits min > max -> InvalidArgument", maps_set_zoom_limits(map, 10, 5), MapsError.InvalidArgument);
        expect("maps_set_visible false", maps_set_visible(map, false), MapsError.Ok);
        expect("maps_set_visible true", maps_set_visible(map, true), MapsError.Ok);
        expect("maps_set_rect", maps_set_rect(map, map_rect[0], map_rect[1], map_rect[2], map_rect[3]), MapsError.Ok);
        expect("maps_set_rect height 0 -> InvalidArgument", maps_set_rect(map, 0, 0, 10, 0), MapsError.InvalidArgument);
        expect("maps_set_user_location off", maps_set_user_location(map, false, false), MapsError.Ok);
        var _ps = maps_location_permission_status();
        check("maps_location_permission_status 0..3", _ps >= 0 && _ps <= 3, string(_ps));
        expect("maps_fit_bounds south > north -> InvalidArgument", maps_fit_bounds(map, 50, 0, 40, 1, 0, 0), MapsError.InvalidArgument);
        _next = true;
        break;

    // ---------------------------------------------------------------------------------------------------------- 6
    case 6: // animated camera: CameraStarted / CameraIdle sent by the game (gesture false)
        if (_first)
        {
            events_mark = array_length(events);
            var _c = new MapsCamera();
            _c.latitude = 51.5074;
            _c.longitude = -0.1278;
            _c.zoom = 10;
            expect("maps_set_camera animated", maps_set_camera(map, _c, 500), MapsError.Ok);
            break;
        }
        var _idle = find_event(MapsEventType.CameraIdle, map, events_mark);
        if (!is_undefined(_idle) && _elapsed > 0.6 || _elapsed > 8)
        {
            for (var _i = events_mark; _i < array_length(events); _i++)
                log($"     event {maps_event_name(events[_i].type)} gesture {events[_i].gesture} zoom {string_format(events[_i].zoom, 1, 2)} t={string_format(_elapsed, 1, 2)}");
            var _st = find_event(MapsEventType.CameraStarted, map, events_mark);
            check("CameraStarted after maps_set_camera (gesture false)", !is_undefined(_st) && !_st.gesture);
            check("CameraIdle after maps_set_camera (gesture false)", !is_undefined(_idle) && !_idle.gesture);
            var _cam = maps_get_camera(map);
            check("camera reached London zoom 10", is_struct(_cam) && near(_cam.latitude, 51.5074, 0.01) && near(_cam.longitude, -0.1278, 0.01) && near(_cam.zoom, 10, 0.1),
                  is_struct(_cam) ? $"{_cam.latitude}, {_cam.longitude} z{_cam.zoom}" : "undefined");
            check("CameraIdle event carries the camera", !is_undefined(_idle) && near(_idle.zoom, 10, 0.15) && near(_idle.latitude, 51.5074, 0.02));
            _next = true;
        }
        break;

    // ---------------------------------------------------------------------------------------------------------- 7
    case 7: // fit bounds
        if (_first)
        {
            expect("maps_fit_bounds", maps_fit_bounds(map, 51.4, -0.3, 51.6, 0.1, 10, 0), MapsError.Ok);
            break;
        }
        if (_elapsed > 1)
        {
            var _cam = maps_get_camera(map);
            check("fit bounds: center inside the box", is_struct(_cam) && _cam.latitude > 51.4 && _cam.latitude < 51.6 && _cam.longitude > -0.3 && _cam.longitude < 0.1,
                  is_struct(_cam) ? $"{_cam.latitude}, {_cam.longitude}" : "undefined");
            var _sw = maps_world_to_gui(map, 51.4, -0.3), _ne = maps_world_to_gui(map, 51.6, 0.1);
            check("fit bounds: both corners visible", _sw.visible && _ne.visible, $"{_sw.x},{_sw.y} {_ne.x},{_ne.y}");
            _next = true;
        }
        break;

    // ---------------------------------------------------------------------------------------------------------- 8
    case 8: // geocoding
        if (MAPS_PHONE_TEST) { log("     geocoding: not tried (phone test: it needs the internet)"); step = 10; step_started = false; break; }
        if (_first)
        {
            last_answer = undefined;
            geo1 = maps_geocode("Eiffel Tower, Paris", 3, function(_r) { answer("g", _r); geo1_r = _r; });
            geo2 = maps_reverse_geocode(48.8584, 2.2945, 2, function(_r) { answer("g", _r); geo2_r = _r; });
            geo1_r = undefined;
            geo2_r = undefined;
            check("maps_geocode -> request id", geo1 > 0, maps_error_name(geo1));
            check("maps_reverse_geocode -> request id", geo2 > 0 && geo2 != geo1, maps_error_name(geo2));
            var _e = maps_geocode("   ", 1, function(_r) { answer("g", _r); geo3_r = _r; });
            geo3_r = undefined;
            expect("maps_geocode blank -> InvalidArgument", _e, MapsError.InvalidArgument);
            break;
        }
        if (!is_undefined(geo1_r) && !is_undefined(geo2_r) || _elapsed > 20)
        {
            check("geocode answered", !is_undefined(geo1_r), "timeout");
            if (!is_undefined(geo1_r))
            {
                var _ok = geo1_r.error == MapsError.Ok && array_length(geo1_r.places) > 0;
                check("geocode Eiffel Tower", _ok && near(geo1_r.places[0].latitude, 48.858, 0.05) && near(geo1_r.places[0].longitude, 2.294, 0.05),
                      $"{maps_error_name(geo1_r.error)} {geo1_r.message}" + (_ok ? $" {geo1_r.places[0].latitude},{geo1_r.places[0].longitude}" : ""));
                check("geocode result has request id", geo1_r.request == geo1);
                if (_ok) log("     " + geo1_r.places[0].formatted);
            }
            check("reverse geocode answered", !is_undefined(geo2_r), "timeout");
            if (!is_undefined(geo2_r))
            {
                var _ok2 = geo2_r.error == MapsError.Ok && array_length(geo2_r.places) > 0;
                check("reverse geocode -> FR", _ok2 && string_upper(geo2_r.places[0].country_code) == "FR", $"{maps_error_name(geo2_r.error)} {geo2_r.message}");
                if (_ok2) log("     " + geo2_r.places[0].formatted);
            }
            check("blank geocode callback ran with InvalidArgument", !is_undefined(geo3_r) && geo3_r.error == MapsError.InvalidArgument);
            _next = true;
        }
        break;

    // ---------------------------------------------------------------------------------------------------------- 9
    case 9: // no result
        if (_first)
        {
            geo4_r = undefined;
            geo4 = maps_geocode("qqzx nowhere 99999 zzqx vvkq", 1, function(_r) { answer("g", _r); geo4_r = _r; });
            break;
        }
        if (!is_undefined(geo4_r) || _elapsed > 20)
        {
            // Apple's geocoder is fuzzy and may still find something: NotFound must come with no places, Ok with some
            check("geocode of nonsense -> NotFound (no places) or a fuzzy match", !is_undefined(geo4_r) &&
                  ((geo4_r.error == MapsError.NotFound && array_length(geo4_r.places) == 0) || (geo4_r.error == MapsError.Ok && array_length(geo4_r.places) > 0)),
                  is_undefined(geo4_r) ? "timeout" : $"{maps_error_name(geo4_r.error)} {geo4_r.message}");
            if (!is_undefined(geo4_r)) log($"     nonsense: {maps_error_name(geo4_r.error)}" + (array_length(geo4_r.places) > 0 ? " " + geo4_r.places[0].formatted : ""));
            _next = true;
        }
        break;

    // ---------------------------------------------------------------------------------------------------------- 10
    case 10: // snapshots
        if (_first)
        {
            snap = undefined;
            snap_bad = undefined;
            var _o = new MapsSnapshotOptions();
            _o.latitude = 48.8566; _o.longitude = 2.3522; _o.zoom = 12; _o.width = 256; _o.height = 192;
            snap_id = maps_snapshot(_o, function(_r) { answer("s", _r); snap = _r; });
            check("maps_snapshot -> request id", snap_id > 0, maps_error_name(snap_id));
            var _b = new MapsSnapshotOptions();
            _b.latitude = 0; _b.longitude = 0; _b.zoom = 1; _b.width = 0; _b.height = 10;
            expect("maps_snapshot width 0 -> InvalidArgument", maps_snapshot(_b, function(_r) { answer("s", _r); snap_bad = _r; }), MapsError.InvalidArgument);
            break;
        }
        if (!is_undefined(snap) || _elapsed > 30)
        {
            check("snapshot answered", !is_undefined(snap), "timeout");
            check("bad snapshot callback ran with InvalidArgument", !is_undefined(snap_bad) && snap_bad.error == MapsError.InvalidArgument);
            if (!is_undefined(snap))
            {
                check("snapshot Ok 256x192", snap.error == MapsError.Ok && snap.width == 256 && snap.height == 192 && snap.size == 256 * 192 * 4,
                      $"{maps_error_name(snap.error)} {snap.message} {snap.width}x{snap.height}");
                var _small = buffer_create(100, buffer_fixed, 1);
                expect("maps_snapshot_read small buffer -> InvalidArgument", maps_snapshot_read(snap.request, _small, 0), MapsError.InvalidArgument);
                buffer_delete(_small);
                var _buf = buffer_create(snap.size, buffer_fixed, 1);
                var _n = maps_snapshot_read(snap.request, _buf, 0);
                check("maps_snapshot_read copies width*height*4", _n == snap.size, maps_error_name(_n));
                // a map image is not one flat colour, and it is opaque
                var _distinct = {}, _count = 0, _opaque = true;
                for (var _i = 0; _i < snap.size; _i += 4 * 97)
                {
                    var _k = string(buffer_peek(_buf, _i, buffer_u32) & $ffffff);
                    if (!variable_struct_exists(_distinct, "c" + _k)) { _distinct[$ "c" + _k] = 1; _count++; }
                    if (buffer_peek(_buf, _i + 3, buffer_u8) < 250) _opaque = false;
                }
                check("snapshot has a real picture (many colours, opaque)", _count > 8 && _opaque, $"{_count} colours, opaque {_opaque}");
                // keep it on screen as a sprite for the screenshot
                var _surf = surface_create(snap.width, snap.height);
                buffer_set_surface(_buf, _surf, 0);
                snap_sprite = sprite_create_from_surface(_surf, 0, 0, snap.width, snap.height, false, false, 0, 0);
                surface_free(_surf);
                buffer_delete(_buf);
                expect("maps_snapshot_read again -> InvalidHandle", maps_snapshot_read(snap.request, buffer_create(1, buffer_grow, 1), 0), MapsError.InvalidHandle);
                expect("maps_snapshot_free unknown -> InvalidHandle", maps_snapshot_free(snap.request), MapsError.InvalidHandle);
            }
            _next = true;
        }
        break;

    // ---------------------------------------------------------------------------------------------------------- 11
    case 11: // a picture of the map with markers and shapes, then destroy
        if (_first)
        {
            var _c = new MapsCamera();
            _c.latitude = 48.857; _c.longitude = 2.33; _c.zoom = 13; _c.bearing = 0; _c.tilt = 0;
            maps_set_camera(map, _c, 0);
            var _m = new MapsMarker();
            _m.latitude = 48.8584; _m.longitude = 2.2945; _m.title = "Eiffel Tower";
            maps_marker_add(map, _m);
            _m.latitude = 48.8606; _m.longitude = 2.3376; _m.title = "Louvre"; _m.color = c_green;
            maps_marker_add(map, _m);
            var _b = new MapsMarker();
            _b.latitude = 48.853; _b.longitude = 2.32; _b.title = "Boat"; _b.flat = true; _b.rotation = 60; _b.anchor_x = 0.5; _b.anchor_y = 0.5;
            var _bid = maps_marker_add(map, _b);
            var _s = maps_demo_boat_surface(64);
            maps_marker_set_surface(map, _bid, _s, 2);
            surface_free(_s);
            var _st = new MapsShapeStyle();
            _st.stroke_color = make_colour_rgb(0, 120, 255); _st.stroke_width = 5;
            maps_polyline_add(map, [48.8606, 2.2940, 48.8583, 2.3100, 48.8530, 2.3300, 48.8566, 2.3522], _st);
            break;
        }
        if (_elapsed > 4)
        {
            log("screenshot: gmmaps_autotest_screen.png (GameMaker draws only the game; the native map is above it)");
            if (os_browser == browser_not_a_browser) screen_save(game_save_id + "gmmaps_autotest_screen.png"); // not in HTML5
            expect("maps_clear", maps_clear(map), MapsError.Ok);
            expect("maps_destroy", maps_destroy(map), MapsError.Ok);
            check("maps_is_valid after destroy is false", !maps_is_valid(map));
            expect("maps_destroy again -> InvalidHandle", maps_destroy(map), MapsError.InvalidHandle);
            map = 0;
            _next = true;
        }
        break;

    // ---------------------------------------------------------------------------------------------------------- 12
    case 12: // every async callback ran exactly once (wait a moment for duplicates)
        if (_elapsed < 1.5) break;
        var _keys = variable_struct_get_names(answers), _dups = "";
        for (var _i = 0; _i < array_length(_keys); _i++) if (answers[$ _keys[_i]] != 1) _dups += $" {_keys[_i]}x{answers[$ _keys[_i]]}";
        check("every async callback ran exactly once", _dups == "" && array_length(_keys) >= (MAPS_PHONE_TEST ? 2 : 6), $"{array_length(_keys)} answers;{_dups}");
        step = 99;
        step_started = false;
        break;
}

if (_next) { step++; step_started = false; }

if (step == 99)
{
    done = true;
    if (os_type == os_android)
        check($"Android: a call every frame never froze it (slowest {round(frame_max_ms)} ms, {frame_fails} answered while the main thread waited)", frame_max_ms < 1000);
    log($"checks: {passed} passed, {failed} failed, {passed + failed} total");
    log(failed == 0 ? "done RESULT=PASS" : $"done RESULT=FAIL ({failed} failed)");
    if (global.maps_autotest && os_browser == browser_not_a_browser) alarm[0] = 30;
}
