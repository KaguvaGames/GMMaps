draw_set_colour(MAPS_COL_BG);
draw_rectangle(0, 0, MAPS_GUI_W, global.maps_gui_h, false);
if (maps_ui_header("Markers and shapes")) { room_goto(rm_maps_menu); exit; }
var _x = 16, _y = 80, _w = 300, _h = 38, _g = 44;
if (maps_ui_button(_x, _y, _w, _h, "Rebuild everything")) build();
_y += _g;
if (maps_ui_button(_x, _y, 148, _h, "Remove pin") && array_length(pins) > 0)
{
    var _id = array_pop(pins);
    status = $"maps_marker_remove {_id} -> {maps_error_name(maps_marker_remove(map, _id))}";
}
if (maps_ui_button(_x + 152, _y, 148, _h, "Clear all"))
{
    status = $"maps_clear -> {maps_error_name(maps_clear(map))}";
    pins = []; boat = 0; line = 0; area = 0; ring = 0;
}
_y += _g;
if (maps_ui_button(_x, _y, 148, _h, "Bigger circle") && ring > 0)
    status = $"maps_circle_set -> {maps_error_name(maps_circle_set(map, ring, 48.8584, 2.2945, 400 + irandom(1200)))}";
if (maps_ui_button(_x + 152, _y, 148, _h, "Wiggle line") && line > 0)
{
    var _pts = array_create(array_length(route));
    for (var _i = 0; _i < array_length(route); _i++) _pts[_i] = route[_i] + random_range(-0.002, 0.002);
    status = $"maps_shape_set_points -> {maps_error_name(maps_shape_set_points(map, line, _pts))}";
}
_y += _g;
if (maps_ui_button(_x, _y, 148, _h, "Fit all"))
    status = $"maps_fit_bounds -> {maps_error_name(maps_fit_bounds(map, 48.845, 2.285, 48.890, 2.372, 30, 600))}";
if (maps_ui_button(_x + 152, _y, 148, _h, "Hide area") && area > 0)
{
    var _st = new MapsShapeStyle();
    _st.visible = false;
    status = $"maps_shape_set_style visible=false -> {maps_error_name(maps_shape_set_style(map, area, _st))}";
}
_y += _g + 6;
draw_set_colour(MAPS_COL_ACCENT);
draw_text_ext(_x, _y, status, 20, _w);
_y += string_height_ext(status, 20, _w) + 16;
var _hint = "Tap: drop a pin. Long-press: circle. Tap a pin or a shape: new colour.";
draw_set_colour(MAPS_COL_DIM);
draw_text_ext(_x, _y, _hint, 20, _w);
maps_ui_log(_x, _y + string_height_ext(_hint, 20, _w) + 16, _w);
