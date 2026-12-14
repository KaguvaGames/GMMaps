/// Markers and shapes page: pins with titles, an image marker that sails a route and turns with it, a polyline, a
/// polygon, a circle. Tap the map to drop a pin, long-press for a circle, tap a pin or a shape to change its colour.
status = "";
pins = [];
extra_shapes = [];
route = [48.8606, 2.2940, 48.8583, 2.3100, 48.8530, 2.3300, 48.8566, 2.3522, 48.8610, 2.3640, 48.8480, 2.3700];
boat = 0;
boat_t = 0;
line = 0; area = 0; ring = 0;
colours = [c_red, c_orange, c_lime, c_aqua, c_fuchsia, c_yellow];

var _o = new MapsOptions();
_o.latitude = 48.857;
_o.longitude = 2.33;
_o.zoom = 13;
map = maps_create(330, 80, MAPS_GUI_W - 350, global.maps_gui_h - 100, _o, maps_demo_on_event);
status = map > 0 ? $"map {map}" : $"maps_create failed: {maps_error_name(map)}: {maps_last_error()}";

add_pin = function(_lat, _lon, _title, _colour)
{
    var _m = new MapsMarker();
    _m.latitude = _lat;
    _m.longitude = _lon;
    _m.title = _title;
    _m.color = _colour;
    var _id = maps_marker_add(map, _m);
    if (_id > 0) array_push(pins, _id);
    else status = $"maps_marker_add -> {maps_error_name(_id)}: {maps_last_error()}";
    return _id;
};

build = function()
{
    if (map <= 0) return;
    maps_clear(map);
    pins = [];
    extra_shapes = [];
    add_pin(48.8584, 2.2945, "Eiffel Tower", c_red);
    add_pin(48.8606, 2.3376, "Louvre", c_orange);
    add_pin(48.8530, 2.3499, "Notre-Dame", c_lime);
    add_pin(48.8867, 2.3431, "Sacre-Coeur", c_fuchsia);

    var _ls = new MapsShapeStyle();
    _ls.stroke_color = make_colour_rgb(0, 120, 255);
    _ls.stroke_width = 5;
    line = maps_polyline_add(map, route, _ls);

    var _ps = new MapsShapeStyle();
    _ps.stroke_color = make_colour_rgb(30, 160, 60);
    _ps.fill_color = make_colour_rgb(60, 200, 90);
    _ps.fill_alpha = 0.3;
    area = maps_polygon_add(map, [48.8650, 2.3200, 48.8700, 2.3350, 48.8620, 2.3420, 48.8590, 2.3260], _ps);

    var _cs = new MapsShapeStyle();
    _cs.stroke_color = c_red;
    _cs.fill_color = c_red;
    _cs.fill_alpha = 0.15;
    _cs.stroke_width = 2;
    ring = maps_circle_add(map, 48.8584, 2.2945, 400, _cs);

    var _b = new MapsMarker();
    _b.latitude = route[0];
    _b.longitude = route[1];
    _b.title = "Boat";
    _b.flat = true;
    _b.z_index = 10;
    boat = maps_marker_add(map, _b);
    var _s = maps_demo_boat_surface(64);
    var _err = maps_marker_set_surface(map, boat, _s, 2); // 64 px shown as 32 GUI units: sharp on dense screens
    surface_free(_s);
    var _a = new MapsMarker();
    _a.anchor_x = 0.5;
    _a.anchor_y = 0.5;
    maps_marker_update(map, boat, _a);
    status = $"line {line}, area {area}, circle {ring}, boat {boat} (image {maps_error_name(_err)})";
};
build();

on_event = function(_e)
{
    if (_e.map != map) return;
    switch (_e.type)
    {
        case MapsEventType.Tap:
            add_pin(_e.latitude, _e.longitude, "Pin " + string(array_length(pins) + 1), colours[array_length(pins) mod array_length(colours)]);
            break;
        case MapsEventType.LongPress:
            var _cs = new MapsShapeStyle();
            _cs.stroke_color = c_purple;
            _cs.fill_color = c_purple;
            var _id = maps_circle_add(map, _e.latitude, _e.longitude, 150, _cs);
            if (_id > 0) array_push(extra_shapes, _id);
            break;
        case MapsEventType.MarkerTap:
            var _m = new MapsMarker();
            _m.color = colours[irandom(array_length(colours) - 1)];
            status = $"marker {_e.marker} tapped -> {maps_error_name(maps_marker_update(map, _e.marker, _m))}";
            break;
        case MapsEventType.ShapeTap:
            var _st = new MapsShapeStyle();
            _st.stroke_color = colours[irandom(array_length(colours) - 1)];
            _st.fill_color = _st.stroke_color;
            status = $"shape {_e.shape} tapped -> {maps_error_name(maps_shape_set_style(map, _e.shape, _st))}";
            break;
    }
};
