draw_set_colour(MAPS_COL_BG);
draw_rectangle(0, 0, MAPS_GUI_W, global.maps_gui_h, false);
if (maps_ui_header("Geocoding and snapshots")) { room_goto(rm_maps_menu); exit; }
var _x = 16, _y = 80, _w = 668, _h = 38, _g = 44;

// the query field: click to type (desktop), or a system dialog (mobile / browser)
if (maps_ui_button(_x, _y, 520, _h, (typing ? "> " : "") + query + (typing && current_time mod 1000 < 500 ? "_" : ""), typing))
{
    if (os_type == os_android || os_type == os_ios || os_browser != browser_not_a_browser) async_id = get_string_async("Address or place", query);
    else { typing = true; keyboard_string = query; }
}
if (maps_ui_button(_x + 528, _y, 140, _h, "Search")) { typing = false; geocode(query); }
_y += _g;
var _presets = ["Tokyo Tower", "Sydney Opera House", "Zocalo, Mexico City", "nowhere-xq-zz-12345"];
for (var _i = 0; _i < array_length(_presets); _i++)
    if (maps_ui_button(_x + _i * 168, _y, 162, _h, _presets[_i])) geocode(_presets[_i]);
_y += _g;
if (maps_ui_button(_x, _y, 330, _h, "Address of the map centre"))
{
    var _c = maps_get_camera(map);
    if (is_struct(_c))
    {
        var _id = maps_reverse_geocode(_c.latitude, _c.longitude, 3, on_geocode);
        status = _id > 0 ? $"maps_reverse_geocode -> request {_id}" : $"maps_reverse_geocode -> {maps_error_name(_id)}: {maps_last_error()}";
    }
}
if (maps_ui_button(_x + 338, _y, 330, _h, "Snapshot of the map centre"))
{
    var _c = maps_get_camera(map);
    var _o = new MapsSnapshotOptions();
    _o.latitude = is_struct(_c) ? _c.latitude : 48.8584;
    _o.longitude = is_struct(_c) ? _c.longitude : 2.2945;
    _o.zoom = is_struct(_c) ? _c.zoom : 14;
    _o.width = 320;
    _o.height = 200;
    var _id = maps_snapshot(_o, on_snapshot);
    status = _id > 0 ? $"maps_snapshot -> request {_id}" : $"maps_snapshot -> {maps_error_name(_id)}: {maps_last_error()}";
}
_y += _g + 6;
draw_set_colour(MAPS_COL_ACCENT);
draw_text_ext(_x, _y, status, 20, _w);
_y += 30;
for (var _i = 0; _i < array_length(places); _i++)
{
    var _p = places[_i];
    if (maps_ui_button(_x, _y, _w, 52, "")) show_place(_p);
    draw_set_colour(MAPS_COL_TEXT);
    draw_text_ext(_x + 10, _y + 4, $"{_p.formatted}", 18, _w - 20);
    draw_set_colour(MAPS_COL_DIM);
    draw_text(_x + 10, _y + 30, $"{string_format(_p.latitude, 1, 5)}, {string_format(_p.longitude, 1, 5)}  {_p.country_code}  {_p.city}");
    _y += 58;
}
if (sprite_exists(snapshot_sprite))
{
    _y += 6;
    draw_sprite(snapshot_sprite, 0, _x, _y);
    draw_set_colour(MAPS_COL_DIM);
    draw_rectangle(_x, _y, _x + sprite_get_width(snapshot_sprite), _y + sprite_get_height(snapshot_sprite), true);
}
