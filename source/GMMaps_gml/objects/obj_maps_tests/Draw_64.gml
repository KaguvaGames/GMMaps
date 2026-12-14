draw_set_colour(MAPS_COL_BG);
draw_rectangle(0, 0, MAPS_GUI_W, global.maps_gui_h, false);
if (maps_ui_header($"Self-test: {passed} passed, {failed} failed" + (done ? "" : " (running)"))) { room_goto(rm_maps_menu); exit; }
for (var _i = 0; _i < array_length(lines); _i++)
{
    var _l = lines[_i];
    draw_set_colour(string_pos("FAIL", _l) == 1 ? MAPS_COL_BAD : (string_pos("PASS", _l) == 1 ? MAPS_COL_OK : MAPS_COL_TEXT));
    draw_text(16, 76 + _i * 20, _l);
}
if (variable_instance_exists(id, "snap_sprite") && sprite_exists(snap_sprite))
{
    draw_sprite(snap_sprite, 0, map_rect[0], map_rect[1] + map_rect[3] + 16);
    draw_set_colour(MAPS_COL_DIM);
    draw_text(map_rect[0] + 266, map_rect[1] + map_rect[3] + 16, "maps_snapshot ->\nbuffer -> sprite");
}
