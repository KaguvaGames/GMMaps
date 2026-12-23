/// GMMaps demo app: shared state, GUI size, autotest switch. Persistent: lives across every demo room.

global.maps_ok = extension_exists("GMMaps") && (maps_is_supported() ?? false);
global.maps_log = [];
global.maps_event_count = 0;
global.maps_gui_h = 720;
window_set_caption("GMMaps demo");
maps_demo_log(extension_exists("GMMaps") ? maps_get_version() : "GMMaps is not in this build");
if (!global.maps_ok && extension_exists("GMMaps")) maps_demo_log("No map view on this platform: every call answers Unsupported");

last_w = window_get_width();
last_h = window_get_height();
maps_demo_update_gui();

// Unattended run: the command-line argument -maps_autotest (or GMMAPS_AUTOTEST=1, or ?maps_autotest in a browser URL)
// opens the autotest page, which writes gmmaps_autotest_log.txt to the save folder and ends the game.
global.maps_autotest = environment_get_variable("GMMAPS_AUTOTEST") != "";
// (HTML5 passes the page URL's query parameters as parameter_string)
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("maps_autotest", parameter_string(_i)) > 0) global.maps_autotest = true;
if (MAPS_PHONE_TEST || MAPS_AUTOSTART) global.maps_autotest = true;
autotest_started = false;
