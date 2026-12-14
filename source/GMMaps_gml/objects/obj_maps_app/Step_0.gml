// Window resized / screen rotated: new GUI height, and GMMaps re-lays the maps out
if (window_get_width() != last_w || window_get_height() != last_h)
{
    last_w = window_get_width();
    last_h = window_get_height();
    if (last_w > 0 && last_h > 0) maps_demo_update_gui();
}

if (global.maps_autotest && !autotest_started)
{
    autotest_started = true;
    room_goto(rm_maps_tests);
}

if (keyboard_check_pressed(vk_escape) || keyboard_check_pressed(vk_backspace) && keyboard_string == "")
{
    if (room != rm_maps_menu) room_goto(rm_maps_menu);
    else if (os_browser == browser_not_a_browser) game_end();
}
