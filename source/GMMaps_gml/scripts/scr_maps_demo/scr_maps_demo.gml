// GMMaps demo: shared helpers (small immediate-mode UI in Draw GUI, event routing, GUI size).

#macro MAPS_GUI_W 1280
// Real-phone test build (tools/build_android.ps1 -Phone sets it to true in its copy of the project): the self-test starts by
// itself and uses only the phone: the map style is gmmaps_offline_style.json inside the APK, and geocoding is not tried.
#macro MAPS_PHONE_TEST false
// Self-test that starts by itself, with the internet (tools/build_android.ps1 -AutoTest sets it in its copy)
#macro MAPS_AUTOSTART false
#macro MAPS_OFFLINE_STYLE "asset://gmmaps_offline_style.json"
#macro MAPS_COL_BG      make_colour_rgb(22, 26, 34)
#macro MAPS_COL_PANEL   make_colour_rgb(34, 40, 52)
#macro MAPS_COL_BTN     make_colour_rgb(52, 60, 78)
#macro MAPS_COL_BTN_HOT make_colour_rgb(72, 86, 112)
#macro MAPS_COL_ACCENT  make_colour_rgb(80, 190, 255)
#macro MAPS_COL_TEXT    make_colour_rgb(232, 236, 242)
#macro MAPS_COL_DIM     make_colour_rgb(140, 150, 168)
#macro MAPS_COL_OK      make_colour_rgb(110, 220, 120)
#macro MAPS_COL_BAD     make_colour_rgb(255, 100, 90)

/// GUI height for a 1280-wide GUI with the window's aspect (so GUI units are square on every screen)
function maps_demo_gui_h()
{
    var _ww = max(1, window_get_width()), _wh = max(1, window_get_height());
    return round(MAPS_GUI_W * _wh / _ww);
}

/// Sets the GUI size from the window and tells GMMaps (call when the window size changes)
function maps_demo_update_gui()
{
    var _h = maps_demo_gui_h();
    display_set_gui_size(MAPS_GUI_W, _h);
    if (global.maps_ok) maps_set_gui_size(MAPS_GUI_W, _h);
    global.maps_gui_h = _h;
}

/// Adds a line to the on-screen event log
function maps_demo_log(_line)
{
    show_debug_message("[GMMaps demo] " + _line);
    array_push(global.maps_log, _line);
    if (array_length(global.maps_log) > 14) array_delete(global.maps_log, 0, 1);
}

/// The one callback every demo map uses: logs the event and passes it to the page that owns the map.
/// (A script function, not a method of the page: an event can arrive the frame after the page was destroyed.)
function maps_demo_on_event(_e)
{
    global.maps_event_count++;
    var _line = $"map {_e.map}: {maps_event_name(_e.type)}";
    switch (_e.type)
    {
        case MapsEventType.Tap:
        case MapsEventType.LongPress:
            _line += $" {string_format(_e.latitude, 1, 5)}, {string_format(_e.longitude, 1, 5)} at gui {round(_e.x)},{round(_e.y)}";
            break;
        case MapsEventType.MarkerTap: _line += $" marker {_e.marker}"; break;
        case MapsEventType.ShapeTap: _line += $" shape {_e.shape}"; break;
        case MapsEventType.CameraStarted: _line += _e.gesture ? " (player)" : " (game)"; break;
        case MapsEventType.CameraIdle: _line += $" zoom {string_format(_e.zoom, 1, 2)}" + (_e.gesture ? " (player)" : " (game)"); break;
        case MapsEventType.UserLocation: _line += $" {string_format(_e.latitude, 1, 5)}, {string_format(_e.longitude, 1, 5)} +-{round(_e.accuracy)} m"; break;
        case MapsEventType.Error: _line += $" {maps_error_name(_e.error)}: {_e.message}"; break;
    }
    if (_e.type != MapsEventType.CameraStarted) maps_demo_log(_line);
    with (obj_maps_map) on_event(_e);
    with (obj_maps_shapes) on_event(_e);
    with (obj_maps_geocode) on_event(_e);
    with (obj_maps_tests) on_event(_e);
}

/// Mouse / first touch in GUI coordinates
function maps_ui_mx() { return device_mouse_x_to_gui(0); }
function maps_ui_my() { return device_mouse_y_to_gui(0); }

/// A button; returns true on the frame it is released over. Draw GUI only.
function maps_ui_button(_x, _y, _w, _h, _label, _on = false)
{
    var _mx = maps_ui_mx(), _my = maps_ui_my();
    var _hot = point_in_rectangle(_mx, _my, _x, _y, _x + _w, _y + _h);
    draw_set_colour(_on ? MAPS_COL_ACCENT : (_hot && device_mouse_check_button(0, mb_left) ? MAPS_COL_BTN_HOT : MAPS_COL_BTN));
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 10, 10, false);
    draw_set_colour(_on ? MAPS_COL_BG : MAPS_COL_TEXT);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text(_x + _w / 2, _y + _h / 2, _label);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    return _hot && device_mouse_check_button_released(0, mb_left);
}

/// Page header with a Back button; returns true when Back was pressed
function maps_ui_header(_title)
{
    draw_set_colour(MAPS_COL_PANEL);
    draw_rectangle(0, 0, MAPS_GUI_W, 64, false);
    draw_set_colour(MAPS_COL_TEXT);
    draw_set_valign(fa_middle);
    draw_text(140, 32, _title);
    draw_set_valign(fa_top);
    return maps_ui_button(12, 12, 110, 40, "< Back");
}

/// The event log at the bottom-left of a page
function maps_ui_log(_x, _y, _w)
{
    draw_set_colour(MAPS_COL_DIM);
    var _n = array_length(global.maps_log);
    for (var _i = 0; _i < _n; _i++)
    {
        draw_text_ext(_x, _y, global.maps_log[_i], 20, _w);
        _y += string_height_ext(global.maps_log[_i], 20, _w);
    }
}

/// A city list used by every page: [name, latitude, longitude]
function maps_demo_cities()
{
    return [
        ["Paris", 48.8566, 2.3522],
        ["Tokyo", 35.6762, 139.6503],
        ["New York", 40.7128, -74.0060],
        ["Sydney", -33.8688, 151.2093],
        ["Mexico City", 19.4326, -99.1332],
        ["Cape Town", -33.9249, 18.4241],
    ];
}

/// Draws a small top-down boat into a new surface (the demo's image marker; a game would use its own sprite).
function maps_demo_boat_surface(_size)
{
    var _s = surface_create(_size, _size);
    surface_set_target(_s);
    draw_clear_alpha(c_black, 0);
    gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_inv_src_alpha, bm_one, bm_inv_src_alpha);
    var _c = _size / 2;
    draw_set_colour(make_colour_rgb(250, 250, 250));
    draw_triangle(_c, _size * 0.06, _size * 0.25, _size * 0.45, _size * 0.75, _size * 0.45, false);
    draw_rectangle(_size * 0.25, _size * 0.45, _size * 0.75, _size * 0.92, false);
    draw_set_colour(make_colour_rgb(230, 60, 50));
    draw_rectangle(_size * 0.36, _size * 0.5, _size * 0.64, _size * 0.78, false);
    draw_set_colour(make_colour_rgb(20, 30, 60));
    draw_circle(_c, _size * 0.34, _size * 0.06, false);
    gpu_set_blendmode(bm_normal);
    draw_set_colour(c_white);
    surface_reset_target();
    return _s;
}
