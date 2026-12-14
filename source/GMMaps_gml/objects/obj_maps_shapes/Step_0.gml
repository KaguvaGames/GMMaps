// The boat sails the route: maps_marker_set_position every frame, and it turns to face where it goes
if (map > 0 && boat > 0)
{
    var _n = array_length(route) div 2;
    boat_t += delta_time / 1000000 * 0.12;
    if (boat_t >= _n - 1) boat_t = 0;
    var _i = floor(boat_t), _f = frac(boat_t);
    var _lat0 = route[_i * 2], _lon0 = route[_i * 2 + 1], _lat1 = route[_i * 2 + 2], _lon1 = route[_i * 2 + 3];
    maps_marker_set_position(map, boat, lerp(_lat0, _lat1, _f), lerp(_lon0, _lon1, _f));
    // bearing of the leg (degrees clockwise from north)
    var _m = new MapsMarker();
    _m.rotation = darctan2((_lon1 - _lon0) * dcos(_lat0), _lat1 - _lat0);
    maps_marker_update(map, boat, _m);
}
