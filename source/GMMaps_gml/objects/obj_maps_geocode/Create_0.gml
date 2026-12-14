/// Geocoding and snapshots page: address -> places, map centre -> address, a static map image as a sprite.
status = "";
query = "Eiffel Tower, Paris";
typing = false;
places = [];
snapshot_sprite = -1;
marker = 0;
async_id = -1;

var _o = new MapsOptions();
_o.latitude = 48.8584;
_o.longitude = 2.2945;
_o.zoom = 14;
map = maps_create(700, 80, MAPS_GUI_W - 716, global.maps_gui_h - 96, _o, maps_demo_on_event);
if (map <= 0) status = $"maps_create -> {maps_error_name(map)}: {maps_last_error()}";

on_event = function(_e) {};

on_geocode = function(_r)
{
    with (obj_maps_geocode)
    {
        places = _r.places;
        status = $"request {_r.request}: {maps_error_name(_r.error)} {_r.message} ({array_length(_r.places)} places)";
        if (array_length(places) > 0 && map > 0) show_place(places[0]);
    }
};

show_place = function(_p)
{
    var _c = new MapsCamera();
    _c.latitude = _p.latitude;
    _c.longitude = _p.longitude;
    _c.zoom = 15;
    maps_set_camera(map, _c, 1000);
    var _m = new MapsMarker();
    _m.latitude = _p.latitude;
    _m.longitude = _p.longitude;
    _m.title = _p.name != "" ? _p.name : _p.city;
    if (marker > 0 && maps_marker_update(map, marker, _m) == MapsError.Ok) return;
    marker = maps_marker_add(map, _m);
};

geocode = function(_text)
{
    query = _text;
    var _id = maps_geocode(_text, 5, on_geocode);
    status = _id > 0 ? $"maps_geocode -> request {_id}" : $"maps_geocode -> {maps_error_name(_id)}: {maps_last_error()}";
};

on_snapshot = function(_r)
{
    with (obj_maps_geocode)
    {
        if (sprite_exists(snapshot_sprite)) sprite_delete(snapshot_sprite);
        snapshot_sprite = maps_snapshot_to_sprite(_r);
        status = $"snapshot {_r.request}: {maps_error_name(_r.error)} {_r.width}x{_r.height} {_r.message}";
    }
};
