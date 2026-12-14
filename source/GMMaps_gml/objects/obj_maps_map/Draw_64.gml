draw_set_colour(MAPS_COL_BG);
draw_rectangle(0, 0, MAPS_GUI_W, global.maps_gui_h, false);
if (maps_ui_header("Map: camera, types, gestures, user location")) { room_goto(rm_maps_menu); exit; }

var _x = 16, _y = 80, _w = 300, _h = 38, _g = 44;
var _cities = maps_demo_cities();
for (var _i = 0; _i < 4; _i++)
{
    var _c = _cities[_i];
    if (maps_ui_button(_x + (_i mod 2) * 152, _y + (_i div 2) * _g, 148, _h, _c[0])) fly(_c[1], _c[2], 11, 1500);
}
_y += _g * 2;
if (maps_ui_button(_x, _y, 148, _h, "Zoom +") && is_struct(camera)) { var _c = new MapsCamera(); _c.zoom = camera.zoom + 1; report("zoom +1", maps_set_camera(map, _c, 300)); }
if (maps_ui_button(_x + 152, _y, 148, _h, "Zoom -") && is_struct(camera)) { var _c = new MapsCamera(); _c.zoom = camera.zoom - 1; report("zoom -1", maps_set_camera(map, _c, 300)); }
_y += _g;
if (maps_ui_button(_x, _y, 148, _h, "Rotate 45") && is_struct(camera)) { var _c = new MapsCamera(); _c.bearing = camera.bearing + 45; report("bearing +45", maps_set_camera(map, _c, 500)); }
if (maps_ui_button(_x + 152, _y, 148, _h, "Tilt") && is_struct(camera)) { var _c = new MapsCamera(); _c.tilt = camera.tilt > 1 ? 0 : 50; report("tilt", maps_set_camera(map, _c, 500)); }
_y += _g;
if (maps_ui_button(_x, _y, 148, _h, "North up") ) { var _c = new MapsCamera(); _c.bearing = 0; _c.tilt = 0; report("north up", maps_set_camera(map, _c, 500)); }
if (maps_ui_button(_x + 152, _y, 148, _h, "Fit Europe")) report("maps_fit_bounds", maps_fit_bounds(map, 36, -10, 60, 30, 20, 800));
_y += _g;
if (maps_ui_button(_x, _y, _w, _h, "Type: " + types[type_index][1]))
{
    type_index = (type_index + 1) mod array_length(types);
    report("maps_set_type " + types[type_index][1], maps_set_type(map, types[type_index][0]));
}
_y += _g;
if (maps_ui_button(_x, _y, 148, _h, gestures ? "Gestures on" : "Gestures off", gestures))
{
    gestures = !gestures;
    report("maps_set_gestures", maps_set_gestures(map, gestures, gestures, gestures, gestures));
}
if (maps_ui_button(_x + 152, _y, 148, _h, controls ? "Controls on" : "Controls off", controls))
{
    controls = !controls;
    report("maps_set_controls", maps_set_controls(map, controls, controls));
}
_y += _g;
if (maps_ui_button(_x, _y, 148, _h, shown ? "Hide" : "Show"))
{
    shown = !shown;
    report("maps_set_visible", maps_set_visible(map, shown));
}
if (maps_ui_button(_x + 152, _y, 148, _h, small ? "Big" : "Small"))
{
    small = !small;
    var _r = rect();
    report("maps_set_rect", maps_set_rect(map, _r[0], _r[1], _r[2], _r[3]));
}
_y += _g;
if (maps_ui_button(_x, _y, _w, _h, user_location ? "User location: on" : "User location: off", user_location))
{
    if (user_location)
    {
        user_location = false;
        report("maps_set_user_location off", maps_set_user_location(map, false, false));
    }
    else if (maps_location_permission_status() == MapsLocationPermission.Granted)
    {
        user_location = true;
        report("maps_set_user_location", maps_set_user_location(map, true, true));
    }
    else
    {
        var _page = id;
        report("maps_location_permission_request", maps_location_permission_request(function(_r)
        {
            maps_demo_log($"permission: status {_r.status} {maps_error_name(_r.error)} {_r.message}");
            if (_r.status == MapsLocationPermission.Granted) with (obj_maps_map)
            {
                user_location = true;
                report("maps_set_user_location", maps_set_user_location(map, true, true));
            }
        }));
    }
}
_y += _g + 6;

draw_set_colour(MAPS_COL_TEXT);
if (is_struct(camera))
    draw_text(_x, _y, $"lat {string_format(camera.latitude, 1, 4)}  lon {string_format(camera.longitude, 1, 4)}\nzoom {string_format(camera.zoom, 1, 2)}  bearing {round(camera.bearing)}  tilt {round(camera.tilt)}");
_y += 48;
draw_set_colour(MAPS_COL_ACCENT);
draw_text_ext(_x, _y, status, 20, _w);
_y += string_height_ext(status, 20, _w) + 12;
draw_set_colour(MAPS_COL_DIM);
draw_text_ext(_x, _y, "Long-press the map to move there.", 20, _w);
maps_ui_log(_x, _y + 26, _w);

if (!shown || map <= 0)
{
    var _r = rect();
    draw_set_colour(MAPS_COL_DIM);
    draw_rectangle(_r[0], _r[1], _r[0] + _r[2], _r[1] + _r[3], true);
    draw_text(_r[0] + 20, _r[1] + 20, map <= 0 ? "(no map: " + maps_error_name(map) + ")" : "(map hidden)");
}
