if (typing)
{
    query = keyboard_string;
    if (keyboard_check_pressed(vk_enter)) { typing = false; geocode(query); }
}
