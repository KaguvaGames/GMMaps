draw_set_colour(MAPS_COL_BG);
draw_rectangle(0, 0, MAPS_GUI_W, global.maps_gui_h, false);
draw_set_colour(MAPS_COL_TEXT);
draw_text(40, 30, "GMMaps demo");
draw_set_colour(MAPS_COL_DIM);
draw_text(40, 58, extension_exists("GMMaps") ? maps_get_version() : "GMMaps is not in this build");
if (!global.maps_ok) { draw_set_colour(MAPS_COL_BAD); draw_text(40, 82, "No native map view on this platform: the pages show the Unsupported answers."); }
for (var _i = 0; _i < array_length(pages); _i++)
{
    if (maps_ui_button(40, 120 + _i * 76, 700, 60, pages[_i][0])) room_goto(pages[_i][1]);
}
maps_ui_log(780, 120, 480);
