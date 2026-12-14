/// Map page: one map, camera moves, map types, gestures, controls, user location, show / hide / resize.
types = [[MapsType.Standard, "Standard"], [MapsType.Muted, "Muted"], [MapsType.Dark, "Dark"],
         [MapsType.Satellite, "Satellite"], [MapsType.Hybrid, "Hybrid"]];
type_index = 0;
gestures = true;
controls = false;
shown = true;
small = false;
user_location = false;
status = "";
camera = undefined;

rect = function()
{
    var _x = 330, _y = 80, _w = MAPS_GUI_W - 350, _h = global.maps_gui_h - 100;
    if (small) return [_x + _w / 4, _y + _h / 4, _w / 2, _h / 2];
    return [_x, _y, _w, _h];
};

var _o = new MapsOptions();
_o.latitude = 48.8566;
_o.longitude = 2.3522;
_o.zoom = 11;
_o.scale_bar = true;
var _r = rect();
map = maps_create(_r[0], _r[1], _r[2], _r[3], _o, maps_demo_on_event);
status = map > 0 ? $"maps_create -> map {map}" : $"maps_create failed: {maps_error_name(map)}: {maps_last_error()}";

on_event = function(_e)
{
    if (_e.map != map) return;
    if (_e.type == MapsEventType.LongPress)
    {
        var _c = new MapsCamera();
        _c.latitude = _e.latitude;
        _c.longitude = _e.longitude;
        maps_set_camera(map, _c, 600);
    }
};

/// Calls a maps_* function result into the status line
report = function(_what, _err)
{
    status = $"{_what} -> {maps_error_name(_err)}" + (_err < 0 ? ": " + maps_last_error() : "");
};

fly = function(_lat, _lon, _zoom, _ms)
{
    var _c = new MapsCamera();
    _c.latitude = _lat;
    _c.longitude = _lon;
    _c.zoom = _zoom;
    report("maps_set_camera", maps_set_camera(map, _c, _ms));
};
