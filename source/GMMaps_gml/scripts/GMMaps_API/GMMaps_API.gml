// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum MapsError
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    Unsupported = -3,
    NoView = -4,
    Busy = -5,
    NotFound = -6,
    Network = -7,
    PermissionDenied = -8,
    Failed = -9,
    Cancelled = -10,
    LimitReached = -11
}

enum MapsType
{
    Standard = 0,
    Muted = 1,
    Dark = 2,
    Satellite = 3,
    Hybrid = 4,
    Custom = 5
}

enum MapsEventType
{
    Ready = 1,
    Tap = 2,
    LongPress = 3,
    MarkerTap = 4,
    ShapeTap = 5,
    CameraStarted = 6,
    CameraIdle = 7,
    UserLocation = 8,
    Error = 9
}

enum MapsLocationPermission
{
    NotDetermined = 0,
    Denied = 1,
    Restricted = 2,
    Granted = 3
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.MapsCamera}
 */
function MapsCamera() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2449344293;

    self.latitude = undefined;
    self.longitude = undefined;
    self.zoom = undefined;
    self.bearing = undefined;
    self.tilt = undefined;

}

/**
 * @returns {Struct.MapsOptions}
 */
function MapsOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1522273032;

    self.type = undefined;
    self.style_url = undefined;
    self.latitude = undefined;
    self.longitude = undefined;
    self.zoom = undefined;
    self.bearing = undefined;
    self.tilt = undefined;
    self.scroll_gestures = undefined;
    self.zoom_gestures = undefined;
    self.rotate_gestures = undefined;
    self.tilt_gestures = undefined;
    self.compass = undefined;
    self.scale_bar = undefined;
    self.user_location = undefined;
    self.min_zoom = undefined;
    self.max_zoom = undefined;
    self.visible = undefined;

}

/**
 * @returns {Struct.MapsEvent}
 */
function MapsEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 166433010;

    self.type = undefined;
    self.map = undefined;
    self.latitude = undefined;
    self.longitude = undefined;
    self.x = undefined;
    self.y = undefined;
    self.marker = undefined;
    self.shape = undefined;
    self.zoom = undefined;
    self.bearing = undefined;
    self.tilt = undefined;
    self.gesture = undefined;
    self.accuracy = undefined;
    self.error = undefined;
    self.message = undefined;

}

/**
 * @returns {Struct.MapsMarker}
 */
function MapsMarker() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2168307404;

    self.latitude = undefined;
    self.longitude = undefined;
    self.title = undefined;
    self.color = undefined;
    self.alpha = undefined;
    self.rotation = undefined;
    self.flat = undefined;
    self.anchor_x = undefined;
    self.anchor_y = undefined;
    self.z_index = undefined;
    self.visible = undefined;

}

/**
 * @returns {Struct.MapsShapeStyle}
 */
function MapsShapeStyle() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 312178580;

    self.stroke_color = undefined;
    self.stroke_alpha = undefined;
    self.stroke_width = undefined;
    self.fill_color = undefined;
    self.fill_alpha = undefined;
    self.z_index = undefined;
    self.visible = undefined;

}

/**
 * @returns {Struct.MapsPoint}
 */
function MapsPoint() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2197096408;

    self.error = undefined;
    self.latitude = undefined;
    self.longitude = undefined;
    self.x = undefined;
    self.y = undefined;
    self.visible = undefined;

}

/**
 * @returns {Struct.MapsPlace}
 */
function MapsPlace() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1620272585;

    self.latitude = undefined;
    self.longitude = undefined;
    self.formatted = undefined;
    self.name = undefined;
    self.street = undefined;
    self.house_number = undefined;
    self.city = undefined;
    self.region = undefined;
    self.postal_code = undefined;
    self.country = undefined;
    self.country_code = undefined;

}

/**
 * @returns {Struct.MapsSnapshotOptions}
 */
function MapsSnapshotOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2831581876;

    self.latitude = undefined;
    self.longitude = undefined;
    self.zoom = undefined;
    self.width = undefined;
    self.height = undefined;
    self.type = undefined;
    self.style_url = undefined;
    self.bearing = undefined;
    self.tilt = undefined;

}

/**
 * @returns {Struct.MapsSnapshotResult}
 */
function MapsSnapshotResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 660105955;

    self.request = undefined;
    self.error = undefined;
    self.message = undefined;
    self.width = undefined;
    self.height = undefined;
    self.size = undefined;

}

/**
 * @returns {Struct.MapsPermissionResult}
 */
function MapsPermissionResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1342707848;

    self.status = undefined;
    self.error = undefined;
    self.message = undefined;

}

/**
 * @returns {Struct.MapsGeocodeResult}
 */
function MapsGeocodeResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2318346079;

    self.request = undefined;
    self.error = undefined;
    self.message = undefined;
    self.places = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __MapsCamera_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.MapsCamera} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __MapsCamera_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: latitude, type: optional<Float64>
        if (is_undefined(self.latitude))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.latitude)) show_error($"{_where} :: self.latitude expected number", true);
            buffer_write(_buffer, buffer_f64, self.latitude);
        }

        // field: longitude, type: optional<Float64>
        if (is_undefined(self.longitude))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.longitude)) show_error($"{_where} :: self.longitude expected number", true);
            buffer_write(_buffer, buffer_f64, self.longitude);
        }

        // field: zoom, type: optional<Float64>
        if (is_undefined(self.zoom))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.zoom)) show_error($"{_where} :: self.zoom expected number", true);
            buffer_write(_buffer, buffer_f64, self.zoom);
        }

        // field: bearing, type: optional<Float64>
        if (is_undefined(self.bearing))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.bearing)) show_error($"{_where} :: self.bearing expected number", true);
            buffer_write(_buffer, buffer_f64, self.bearing);
        }

        // field: tilt, type: optional<Float64>
        if (is_undefined(self.tilt))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.tilt)) show_error($"{_where} :: self.tilt expected number", true);
            buffer_write(_buffer, buffer_f64, self.tilt);
        }

    }
}

/**
 * @func __MapsCamera_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.MapsCamera}
 * @ignore
 */
function __MapsCamera_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new MapsCamera();
    with (_inst)
    {
        // field: latitude, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.latitude = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.latitude = undefined;
        }

        // field: longitude, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.longitude = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.longitude = undefined;
        }

        // field: zoom, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.zoom = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.zoom = undefined;
        }

        // field: bearing, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.bearing = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.bearing = undefined;
        }

        // field: tilt, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.tilt = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.tilt = undefined;
        }

    }

    return _inst;
}

/**
 * @func __MapsOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.MapsOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __MapsOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: type, type: optional<enum MapsType>
        if (is_undefined(self.type))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);

            if (!is_numeric(self.type)) show_error($"{_where} :: self.type expected number", true);
            buffer_write(_buffer, buffer_s32, self.type);
        }

        // field: style_url, type: optional<String>
        if (is_undefined(self.style_url))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.style_url)) show_error($"{_where} :: self.style_url expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.style_url));
            buffer_write(_buffer, buffer_string, self.style_url);
        }

        // field: latitude, type: optional<Float64>
        if (is_undefined(self.latitude))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.latitude)) show_error($"{_where} :: self.latitude expected number", true);
            buffer_write(_buffer, buffer_f64, self.latitude);
        }

        // field: longitude, type: optional<Float64>
        if (is_undefined(self.longitude))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.longitude)) show_error($"{_where} :: self.longitude expected number", true);
            buffer_write(_buffer, buffer_f64, self.longitude);
        }

        // field: zoom, type: optional<Float64>
        if (is_undefined(self.zoom))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.zoom)) show_error($"{_where} :: self.zoom expected number", true);
            buffer_write(_buffer, buffer_f64, self.zoom);
        }

        // field: bearing, type: optional<Float64>
        if (is_undefined(self.bearing))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.bearing)) show_error($"{_where} :: self.bearing expected number", true);
            buffer_write(_buffer, buffer_f64, self.bearing);
        }

        // field: tilt, type: optional<Float64>
        if (is_undefined(self.tilt))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.tilt)) show_error($"{_where} :: self.tilt expected number", true);
            buffer_write(_buffer, buffer_f64, self.tilt);
        }

        // field: scroll_gestures, type: optional<Bool>
        if (is_undefined(self.scroll_gestures))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.scroll_gestures)) show_error($"{_where} :: self.scroll_gestures expected bool", true);
            buffer_write(_buffer, buffer_bool, self.scroll_gestures);
        }

        // field: zoom_gestures, type: optional<Bool>
        if (is_undefined(self.zoom_gestures))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.zoom_gestures)) show_error($"{_where} :: self.zoom_gestures expected bool", true);
            buffer_write(_buffer, buffer_bool, self.zoom_gestures);
        }

        // field: rotate_gestures, type: optional<Bool>
        if (is_undefined(self.rotate_gestures))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.rotate_gestures)) show_error($"{_where} :: self.rotate_gestures expected bool", true);
            buffer_write(_buffer, buffer_bool, self.rotate_gestures);
        }

        // field: tilt_gestures, type: optional<Bool>
        if (is_undefined(self.tilt_gestures))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.tilt_gestures)) show_error($"{_where} :: self.tilt_gestures expected bool", true);
            buffer_write(_buffer, buffer_bool, self.tilt_gestures);
        }

        // field: compass, type: optional<Bool>
        if (is_undefined(self.compass))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.compass)) show_error($"{_where} :: self.compass expected bool", true);
            buffer_write(_buffer, buffer_bool, self.compass);
        }

        // field: scale_bar, type: optional<Bool>
        if (is_undefined(self.scale_bar))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.scale_bar)) show_error($"{_where} :: self.scale_bar expected bool", true);
            buffer_write(_buffer, buffer_bool, self.scale_bar);
        }

        // field: user_location, type: optional<Bool>
        if (is_undefined(self.user_location))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.user_location)) show_error($"{_where} :: self.user_location expected bool", true);
            buffer_write(_buffer, buffer_bool, self.user_location);
        }

        // field: min_zoom, type: optional<Float64>
        if (is_undefined(self.min_zoom))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.min_zoom)) show_error($"{_where} :: self.min_zoom expected number", true);
            buffer_write(_buffer, buffer_f64, self.min_zoom);
        }

        // field: max_zoom, type: optional<Float64>
        if (is_undefined(self.max_zoom))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_zoom)) show_error($"{_where} :: self.max_zoom expected number", true);
            buffer_write(_buffer, buffer_f64, self.max_zoom);
        }

        // field: visible, type: optional<Bool>
        if (is_undefined(self.visible))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.visible)) show_error($"{_where} :: self.visible expected bool", true);
            buffer_write(_buffer, buffer_bool, self.visible);
        }

    }
}

/**
 * @func __MapsOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.MapsOptions}
 * @ignore
 */
function __MapsOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new MapsOptions();
    with (_inst)
    {
        // field: type, type: optional<enum MapsType>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.type = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.type = undefined;
        }

        // field: style_url, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.style_url = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.style_url = undefined;
        }

        // field: latitude, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.latitude = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.latitude = undefined;
        }

        // field: longitude, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.longitude = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.longitude = undefined;
        }

        // field: zoom, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.zoom = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.zoom = undefined;
        }

        // field: bearing, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.bearing = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.bearing = undefined;
        }

        // field: tilt, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.tilt = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.tilt = undefined;
        }

        // field: scroll_gestures, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.scroll_gestures = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.scroll_gestures = undefined;
        }

        // field: zoom_gestures, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.zoom_gestures = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.zoom_gestures = undefined;
        }

        // field: rotate_gestures, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.rotate_gestures = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.rotate_gestures = undefined;
        }

        // field: tilt_gestures, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.tilt_gestures = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.tilt_gestures = undefined;
        }

        // field: compass, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.compass = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.compass = undefined;
        }

        // field: scale_bar, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.scale_bar = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.scale_bar = undefined;
        }

        // field: user_location, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.user_location = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.user_location = undefined;
        }

        // field: min_zoom, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.min_zoom = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.min_zoom = undefined;
        }

        // field: max_zoom, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_zoom = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.max_zoom = undefined;
        }

        // field: visible, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.visible = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.visible = undefined;
        }

    }

    return _inst;
}

/**
 * @func __MapsEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.MapsEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __MapsEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: type, type: Int32
        if (!is_numeric(self.type)) show_error($"{_where} :: self.type expected number", true);
        buffer_write(_buffer, buffer_s32, self.type);

        // field: map, type: Int32
        if (!is_numeric(self.map)) show_error($"{_where} :: self.map expected number", true);
        buffer_write(_buffer, buffer_s32, self.map);

        // field: latitude, type: Float64
        if (!is_numeric(self.latitude)) show_error($"{_where} :: self.latitude expected number", true);
        buffer_write(_buffer, buffer_f64, self.latitude);

        // field: longitude, type: Float64
        if (!is_numeric(self.longitude)) show_error($"{_where} :: self.longitude expected number", true);
        buffer_write(_buffer, buffer_f64, self.longitude);

        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: marker, type: Int32
        if (!is_numeric(self.marker)) show_error($"{_where} :: self.marker expected number", true);
        buffer_write(_buffer, buffer_s32, self.marker);

        // field: shape, type: Int32
        if (!is_numeric(self.shape)) show_error($"{_where} :: self.shape expected number", true);
        buffer_write(_buffer, buffer_s32, self.shape);

        // field: zoom, type: Float64
        if (!is_numeric(self.zoom)) show_error($"{_where} :: self.zoom expected number", true);
        buffer_write(_buffer, buffer_f64, self.zoom);

        // field: bearing, type: Float64
        if (!is_numeric(self.bearing)) show_error($"{_where} :: self.bearing expected number", true);
        buffer_write(_buffer, buffer_f64, self.bearing);

        // field: tilt, type: Float64
        if (!is_numeric(self.tilt)) show_error($"{_where} :: self.tilt expected number", true);
        buffer_write(_buffer, buffer_f64, self.tilt);

        // field: gesture, type: Bool
        if (!is_bool(self.gesture)) show_error($"{_where} :: self.gesture expected bool", true);
        buffer_write(_buffer, buffer_bool, self.gesture);

        // field: accuracy, type: Float64
        if (!is_numeric(self.accuracy)) show_error($"{_where} :: self.accuracy expected number", true);
        buffer_write(_buffer, buffer_f64, self.accuracy);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

    }
}

/**
 * @func __MapsEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.MapsEvent}
 * @ignore
 */
function __MapsEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new MapsEvent();
    with (_inst)
    {
        // field: type, type: Int32
        self.type = buffer_read(_buffer, buffer_s32);

        // field: map, type: Int32
        self.map = buffer_read(_buffer, buffer_s32);

        // field: latitude, type: Float64
        self.latitude = buffer_read(_buffer, buffer_f64);

        // field: longitude, type: Float64
        self.longitude = buffer_read(_buffer, buffer_f64);

        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: marker, type: Int32
        self.marker = buffer_read(_buffer, buffer_s32);

        // field: shape, type: Int32
        self.shape = buffer_read(_buffer, buffer_s32);

        // field: zoom, type: Float64
        self.zoom = buffer_read(_buffer, buffer_f64);

        // field: bearing, type: Float64
        self.bearing = buffer_read(_buffer, buffer_f64);

        // field: tilt, type: Float64
        self.tilt = buffer_read(_buffer, buffer_f64);

        // field: gesture, type: Bool
        self.gesture = bool(buffer_read(_buffer, buffer_bool));

        // field: accuracy, type: Float64
        self.accuracy = buffer_read(_buffer, buffer_f64);

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __MapsMarker_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.MapsMarker} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __MapsMarker_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: latitude, type: optional<Float64>
        if (is_undefined(self.latitude))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.latitude)) show_error($"{_where} :: self.latitude expected number", true);
            buffer_write(_buffer, buffer_f64, self.latitude);
        }

        // field: longitude, type: optional<Float64>
        if (is_undefined(self.longitude))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.longitude)) show_error($"{_where} :: self.longitude expected number", true);
            buffer_write(_buffer, buffer_f64, self.longitude);
        }

        // field: title, type: optional<String>
        if (is_undefined(self.title))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.title)) show_error($"{_where} :: self.title expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.title));
            buffer_write(_buffer, buffer_string, self.title);
        }

        // field: color, type: optional<Float64>
        if (is_undefined(self.color))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.color)) show_error($"{_where} :: self.color expected number", true);
            buffer_write(_buffer, buffer_f64, self.color);
        }

        // field: alpha, type: optional<Float64>
        if (is_undefined(self.alpha))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.alpha)) show_error($"{_where} :: self.alpha expected number", true);
            buffer_write(_buffer, buffer_f64, self.alpha);
        }

        // field: rotation, type: optional<Float64>
        if (is_undefined(self.rotation))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.rotation)) show_error($"{_where} :: self.rotation expected number", true);
            buffer_write(_buffer, buffer_f64, self.rotation);
        }

        // field: flat, type: optional<Bool>
        if (is_undefined(self.flat))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.flat)) show_error($"{_where} :: self.flat expected bool", true);
            buffer_write(_buffer, buffer_bool, self.flat);
        }

        // field: anchor_x, type: optional<Float64>
        if (is_undefined(self.anchor_x))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.anchor_x)) show_error($"{_where} :: self.anchor_x expected number", true);
            buffer_write(_buffer, buffer_f64, self.anchor_x);
        }

        // field: anchor_y, type: optional<Float64>
        if (is_undefined(self.anchor_y))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.anchor_y)) show_error($"{_where} :: self.anchor_y expected number", true);
            buffer_write(_buffer, buffer_f64, self.anchor_y);
        }

        // field: z_index, type: optional<Float64>
        if (is_undefined(self.z_index))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.z_index)) show_error($"{_where} :: self.z_index expected number", true);
            buffer_write(_buffer, buffer_f64, self.z_index);
        }

        // field: visible, type: optional<Bool>
        if (is_undefined(self.visible))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.visible)) show_error($"{_where} :: self.visible expected bool", true);
            buffer_write(_buffer, buffer_bool, self.visible);
        }

    }
}

/**
 * @func __MapsMarker_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.MapsMarker}
 * @ignore
 */
function __MapsMarker_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new MapsMarker();
    with (_inst)
    {
        // field: latitude, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.latitude = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.latitude = undefined;
        }

        // field: longitude, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.longitude = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.longitude = undefined;
        }

        // field: title, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.title = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.title = undefined;
        }

        // field: color, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.color = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.color = undefined;
        }

        // field: alpha, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.alpha = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.alpha = undefined;
        }

        // field: rotation, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.rotation = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.rotation = undefined;
        }

        // field: flat, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.flat = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.flat = undefined;
        }

        // field: anchor_x, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.anchor_x = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.anchor_x = undefined;
        }

        // field: anchor_y, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.anchor_y = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.anchor_y = undefined;
        }

        // field: z_index, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.z_index = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.z_index = undefined;
        }

        // field: visible, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.visible = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.visible = undefined;
        }

    }

    return _inst;
}

/**
 * @func __MapsShapeStyle_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.MapsShapeStyle} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __MapsShapeStyle_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: stroke_color, type: optional<Float64>
        if (is_undefined(self.stroke_color))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.stroke_color)) show_error($"{_where} :: self.stroke_color expected number", true);
            buffer_write(_buffer, buffer_f64, self.stroke_color);
        }

        // field: stroke_alpha, type: optional<Float64>
        if (is_undefined(self.stroke_alpha))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.stroke_alpha)) show_error($"{_where} :: self.stroke_alpha expected number", true);
            buffer_write(_buffer, buffer_f64, self.stroke_alpha);
        }

        // field: stroke_width, type: optional<Float64>
        if (is_undefined(self.stroke_width))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.stroke_width)) show_error($"{_where} :: self.stroke_width expected number", true);
            buffer_write(_buffer, buffer_f64, self.stroke_width);
        }

        // field: fill_color, type: optional<Float64>
        if (is_undefined(self.fill_color))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.fill_color)) show_error($"{_where} :: self.fill_color expected number", true);
            buffer_write(_buffer, buffer_f64, self.fill_color);
        }

        // field: fill_alpha, type: optional<Float64>
        if (is_undefined(self.fill_alpha))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.fill_alpha)) show_error($"{_where} :: self.fill_alpha expected number", true);
            buffer_write(_buffer, buffer_f64, self.fill_alpha);
        }

        // field: z_index, type: optional<Float64>
        if (is_undefined(self.z_index))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.z_index)) show_error($"{_where} :: self.z_index expected number", true);
            buffer_write(_buffer, buffer_f64, self.z_index);
        }

        // field: visible, type: optional<Bool>
        if (is_undefined(self.visible))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.visible)) show_error($"{_where} :: self.visible expected bool", true);
            buffer_write(_buffer, buffer_bool, self.visible);
        }

    }
}

/**
 * @func __MapsShapeStyle_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.MapsShapeStyle}
 * @ignore
 */
function __MapsShapeStyle_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new MapsShapeStyle();
    with (_inst)
    {
        // field: stroke_color, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.stroke_color = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.stroke_color = undefined;
        }

        // field: stroke_alpha, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.stroke_alpha = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.stroke_alpha = undefined;
        }

        // field: stroke_width, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.stroke_width = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.stroke_width = undefined;
        }

        // field: fill_color, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.fill_color = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.fill_color = undefined;
        }

        // field: fill_alpha, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.fill_alpha = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.fill_alpha = undefined;
        }

        // field: z_index, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.z_index = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.z_index = undefined;
        }

        // field: visible, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.visible = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.visible = undefined;
        }

    }

    return _inst;
}

/**
 * @func __MapsPoint_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.MapsPoint} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __MapsPoint_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: latitude, type: Float64
        if (!is_numeric(self.latitude)) show_error($"{_where} :: self.latitude expected number", true);
        buffer_write(_buffer, buffer_f64, self.latitude);

        // field: longitude, type: Float64
        if (!is_numeric(self.longitude)) show_error($"{_where} :: self.longitude expected number", true);
        buffer_write(_buffer, buffer_f64, self.longitude);

        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: visible, type: Bool
        if (!is_bool(self.visible)) show_error($"{_where} :: self.visible expected bool", true);
        buffer_write(_buffer, buffer_bool, self.visible);

    }
}

/**
 * @func __MapsPoint_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.MapsPoint}
 * @ignore
 */
function __MapsPoint_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new MapsPoint();
    with (_inst)
    {
        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: latitude, type: Float64
        self.latitude = buffer_read(_buffer, buffer_f64);

        // field: longitude, type: Float64
        self.longitude = buffer_read(_buffer, buffer_f64);

        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: visible, type: Bool
        self.visible = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

/**
 * @func __MapsPlace_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.MapsPlace} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __MapsPlace_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: latitude, type: Float64
        if (!is_numeric(self.latitude)) show_error($"{_where} :: self.latitude expected number", true);
        buffer_write(_buffer, buffer_f64, self.latitude);

        // field: longitude, type: Float64
        if (!is_numeric(self.longitude)) show_error($"{_where} :: self.longitude expected number", true);
        buffer_write(_buffer, buffer_f64, self.longitude);

        // field: formatted, type: String
        if (!is_string(self.formatted)) show_error($"{_where} :: self.formatted expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.formatted));
        buffer_write(_buffer, buffer_string, self.formatted);

        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name));
        buffer_write(_buffer, buffer_string, self.name);

        // field: street, type: String
        if (!is_string(self.street)) show_error($"{_where} :: self.street expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.street));
        buffer_write(_buffer, buffer_string, self.street);

        // field: house_number, type: String
        if (!is_string(self.house_number)) show_error($"{_where} :: self.house_number expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.house_number));
        buffer_write(_buffer, buffer_string, self.house_number);

        // field: city, type: String
        if (!is_string(self.city)) show_error($"{_where} :: self.city expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.city));
        buffer_write(_buffer, buffer_string, self.city);

        // field: region, type: String
        if (!is_string(self.region)) show_error($"{_where} :: self.region expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.region));
        buffer_write(_buffer, buffer_string, self.region);

        // field: postal_code, type: String
        if (!is_string(self.postal_code)) show_error($"{_where} :: self.postal_code expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.postal_code));
        buffer_write(_buffer, buffer_string, self.postal_code);

        // field: country, type: String
        if (!is_string(self.country)) show_error($"{_where} :: self.country expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.country));
        buffer_write(_buffer, buffer_string, self.country);

        // field: country_code, type: String
        if (!is_string(self.country_code)) show_error($"{_where} :: self.country_code expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.country_code));
        buffer_write(_buffer, buffer_string, self.country_code);

    }
}

/**
 * @func __MapsPlace_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.MapsPlace}
 * @ignore
 */
function __MapsPlace_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new MapsPlace();
    with (_inst)
    {
        // field: latitude, type: Float64
        self.latitude = buffer_read(_buffer, buffer_f64);

        // field: longitude, type: Float64
        self.longitude = buffer_read(_buffer, buffer_f64);

        // field: formatted, type: String
        buffer_read(_buffer, buffer_u32);
        self.formatted = buffer_read(_buffer, buffer_string);

        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

        // field: street, type: String
        buffer_read(_buffer, buffer_u32);
        self.street = buffer_read(_buffer, buffer_string);

        // field: house_number, type: String
        buffer_read(_buffer, buffer_u32);
        self.house_number = buffer_read(_buffer, buffer_string);

        // field: city, type: String
        buffer_read(_buffer, buffer_u32);
        self.city = buffer_read(_buffer, buffer_string);

        // field: region, type: String
        buffer_read(_buffer, buffer_u32);
        self.region = buffer_read(_buffer, buffer_string);

        // field: postal_code, type: String
        buffer_read(_buffer, buffer_u32);
        self.postal_code = buffer_read(_buffer, buffer_string);

        // field: country, type: String
        buffer_read(_buffer, buffer_u32);
        self.country = buffer_read(_buffer, buffer_string);

        // field: country_code, type: String
        buffer_read(_buffer, buffer_u32);
        self.country_code = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __MapsSnapshotOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.MapsSnapshotOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __MapsSnapshotOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: latitude, type: Float64
        if (!is_numeric(self.latitude)) show_error($"{_where} :: self.latitude expected number", true);
        buffer_write(_buffer, buffer_f64, self.latitude);

        // field: longitude, type: Float64
        if (!is_numeric(self.longitude)) show_error($"{_where} :: self.longitude expected number", true);
        buffer_write(_buffer, buffer_f64, self.longitude);

        // field: zoom, type: Float64
        if (!is_numeric(self.zoom)) show_error($"{_where} :: self.zoom expected number", true);
        buffer_write(_buffer, buffer_f64, self.zoom);

        // field: width, type: Int32
        if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
        buffer_write(_buffer, buffer_s32, self.width);

        // field: height, type: Int32
        if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
        buffer_write(_buffer, buffer_s32, self.height);

        // field: type, type: optional<enum MapsType>
        if (is_undefined(self.type))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);

            if (!is_numeric(self.type)) show_error($"{_where} :: self.type expected number", true);
            buffer_write(_buffer, buffer_s32, self.type);
        }

        // field: style_url, type: optional<String>
        if (is_undefined(self.style_url))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.style_url)) show_error($"{_where} :: self.style_url expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.style_url));
            buffer_write(_buffer, buffer_string, self.style_url);
        }

        // field: bearing, type: optional<Float64>
        if (is_undefined(self.bearing))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.bearing)) show_error($"{_where} :: self.bearing expected number", true);
            buffer_write(_buffer, buffer_f64, self.bearing);
        }

        // field: tilt, type: optional<Float64>
        if (is_undefined(self.tilt))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.tilt)) show_error($"{_where} :: self.tilt expected number", true);
            buffer_write(_buffer, buffer_f64, self.tilt);
        }

    }
}

/**
 * @func __MapsSnapshotOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.MapsSnapshotOptions}
 * @ignore
 */
function __MapsSnapshotOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new MapsSnapshotOptions();
    with (_inst)
    {
        // field: latitude, type: Float64
        self.latitude = buffer_read(_buffer, buffer_f64);

        // field: longitude, type: Float64
        self.longitude = buffer_read(_buffer, buffer_f64);

        // field: zoom, type: Float64
        self.zoom = buffer_read(_buffer, buffer_f64);

        // field: width, type: Int32
        self.width = buffer_read(_buffer, buffer_s32);

        // field: height, type: Int32
        self.height = buffer_read(_buffer, buffer_s32);

        // field: type, type: optional<enum MapsType>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.type = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.type = undefined;
        }

        // field: style_url, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.style_url = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.style_url = undefined;
        }

        // field: bearing, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.bearing = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.bearing = undefined;
        }

        // field: tilt, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.tilt = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.tilt = undefined;
        }

    }

    return _inst;
}

/**
 * @func __MapsSnapshotResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.MapsSnapshotResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __MapsSnapshotResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: request, type: Int32
        if (!is_numeric(self.request)) show_error($"{_where} :: self.request expected number", true);
        buffer_write(_buffer, buffer_s32, self.request);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: width, type: Int32
        if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
        buffer_write(_buffer, buffer_s32, self.width);

        // field: height, type: Int32
        if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
        buffer_write(_buffer, buffer_s32, self.height);

        // field: size, type: Int32
        if (!is_numeric(self.size)) show_error($"{_where} :: self.size expected number", true);
        buffer_write(_buffer, buffer_s32, self.size);

    }
}

/**
 * @func __MapsSnapshotResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.MapsSnapshotResult}
 * @ignore
 */
function __MapsSnapshotResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new MapsSnapshotResult();
    with (_inst)
    {
        // field: request, type: Int32
        self.request = buffer_read(_buffer, buffer_s32);

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: width, type: Int32
        self.width = buffer_read(_buffer, buffer_s32);

        // field: height, type: Int32
        self.height = buffer_read(_buffer, buffer_s32);

        // field: size, type: Int32
        self.size = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __MapsPermissionResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.MapsPermissionResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __MapsPermissionResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: status, type: Int32
        if (!is_numeric(self.status)) show_error($"{_where} :: self.status expected number", true);
        buffer_write(_buffer, buffer_s32, self.status);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

    }
}

/**
 * @func __MapsPermissionResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.MapsPermissionResult}
 * @ignore
 */
function __MapsPermissionResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new MapsPermissionResult();
    with (_inst)
    {
        // field: status, type: Int32
        self.status = buffer_read(_buffer, buffer_s32);

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __MapsGeocodeResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.MapsGeocodeResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __MapsGeocodeResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: request, type: Int32
        if (!is_numeric(self.request)) show_error($"{_where} :: self.request expected number", true);
        buffer_write(_buffer, buffer_s32, self.request);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: places, type: struct MapsPlace[]
        if (!is_array(self.places)) show_error($"{_where} :: self.places expected array", true);
        var __length__ = array_length(self.places);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (self.places[_i].__uid != 1620272585) show_error($"{_where} :: self.places[_i] expected MapsPlace", true);
            __MapsPlace_encode(self.places[_i], _buffer, buffer_tell(_buffer), _where);
        }

    }
}

/**
 * @func __MapsGeocodeResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.MapsGeocodeResult}
 * @ignore
 */
function __MapsGeocodeResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new MapsGeocodeResult();
    with (_inst)
    {
        // field: request, type: Int32
        self.request = buffer_read(_buffer, buffer_s32);

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: places, type: struct MapsPlace[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.places = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.places[_i] = __MapsPlace_decode(_buffer, buffer_tell(_buffer));
        }

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function maps_get_version (no wrapper is required)


// Skipping function maps_is_supported (no wrapper is required)


// Skipping function maps_last_error (no wrapper is required)


// Skipping function maps_set_gui_size (no wrapper is required)


// Skipping function maps_shutdown (no wrapper is required)


/**
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _width
 * @param {Real} _height
 * @param {Struct.MapsOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function maps_create(_x, _y, _width, _height, _options, _callback)
{
    var __available__ = __GMMaps_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMMaps_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _width, type: Float64
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _width);

    // param: _height, type: Float64
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _height);

    // param: _options, type: optional<struct MapsOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 1522273032) show_error($"{_GMFUNCTION_} :: _options expected MapsOptions", true);
        __MapsOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __maps_create(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function maps_destroy (no wrapper is required)


// Skipping function maps_is_valid (no wrapper is required)


// Skipping function maps_set_rect (no wrapper is required)


// Skipping function maps_set_visible (no wrapper is required)


// Skipping function maps_is_ready (no wrapper is required)


/**
 * @param {Real} _map
 * @param {Struct.MapsCamera} _camera
 * @param {Real} _duration_ms
 * @returns {Real}
 */
function maps_set_camera(_map, _camera, _duration_ms)
{
    var __available__ = __GMMaps_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _map, type: Int32
    if (!is_numeric(_map)) show_error($"{_GMFUNCTION_} :: _map expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _map);

    // param: _camera, type: struct MapsCamera
    if (_camera.__uid != 2449344293) show_error($"{_GMFUNCTION_} :: _camera expected MapsCamera", true);
    __MapsCamera_encode(_camera, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    // param: _duration_ms, type: Int32
    if (!is_numeric(_duration_ms)) show_error($"{_GMFUNCTION_} :: _duration_ms expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _duration_ms);

    var __return_value__ = __maps_set_camera(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _map
 * @returns {Struct.MapsCamera}
 */
function maps_get_camera(_map)
{
    var __available__ = __GMMaps_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __maps_get_camera(_map, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __MapsCamera_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function maps_fit_bounds (no wrapper is required)


// Skipping function maps_set_zoom_limits (no wrapper is required)


/**
 * @param {Real} _map
 * @param {Enum.MapsType} _type
 * @returns {Real}
 */
function maps_set_type(_map, _type)
{
    var __available__ = __GMMaps_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _map, type: Int32
    if (!is_numeric(_map)) show_error($"{_GMFUNCTION_} :: _map expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _map);

    // param: _type, type: enum MapsType

    if (!is_numeric(_type)) show_error($"{_GMFUNCTION_} :: _type expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _type);

    var __return_value__ = __maps_set_type(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function maps_set_style_url (no wrapper is required)


// Skipping function maps_set_gestures (no wrapper is required)


// Skipping function maps_set_controls (no wrapper is required)


// Skipping function maps_set_user_location (no wrapper is required)


/**
 * @param {Real} _map
 * @param {Real} _x
 * @param {Real} _y
 * @returns {Struct.MapsPoint}
 */
function maps_gui_to_world(_map, _x, _y)
{
    var __available__ = __GMMaps_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _map, type: Int32
    if (!is_numeric(_map)) show_error($"{_GMFUNCTION_} :: _map expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _map);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __maps_gui_to_world(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __MapsPoint_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _map
 * @param {Real} _latitude
 * @param {Real} _longitude
 * @returns {Struct.MapsPoint}
 */
function maps_world_to_gui(_map, _latitude, _longitude)
{
    var __available__ = __GMMaps_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _map, type: Int32
    if (!is_numeric(_map)) show_error($"{_GMFUNCTION_} :: _map expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _map);

    // param: _latitude, type: Float64
    if (!is_numeric(_latitude)) show_error($"{_GMFUNCTION_} :: _latitude expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _latitude);

    // param: _longitude, type: Float64
    if (!is_numeric(_longitude)) show_error($"{_GMFUNCTION_} :: _longitude expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _longitude);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __maps_world_to_gui(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __MapsPoint_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _map
 * @param {Struct.MapsMarker} _marker
 * @returns {Real}
 */
function maps_marker_add(_map, _marker)
{
    var __available__ = __GMMaps_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _map, type: Int32
    if (!is_numeric(_map)) show_error($"{_GMFUNCTION_} :: _map expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _map);

    // param: _marker, type: struct MapsMarker
    if (_marker.__uid != 2168307404) show_error($"{_GMFUNCTION_} :: _marker expected MapsMarker", true);
    __MapsMarker_encode(_marker, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    var __return_value__ = __maps_marker_add(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _map
 * @param {Real} _marker
 * @param {Struct.MapsMarker} _changes
 * @returns {Real}
 */
function maps_marker_update(_map, _marker, _changes)
{
    var __available__ = __GMMaps_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _map, type: Int32
    if (!is_numeric(_map)) show_error($"{_GMFUNCTION_} :: _map expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _map);

    // param: _marker, type: Int32
    if (!is_numeric(_marker)) show_error($"{_GMFUNCTION_} :: _marker expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _marker);

    // param: _changes, type: struct MapsMarker
    if (_changes.__uid != 2168307404) show_error($"{_GMFUNCTION_} :: _changes expected MapsMarker", true);
    __MapsMarker_encode(_changes, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    var __return_value__ = __maps_marker_update(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function maps_marker_set_position (no wrapper is required)


/**
 * @param {Real} _map
 * @param {Real} _marker
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _width
 * @param {Real} _height
 * @param {Real} _scale
 * @returns {Real}
 */
function maps_marker_set_image(_map, _marker, _buffer, _offset, _width, _height, _scale)
{
    var __available__ = __GMMaps_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _map, type: Int32
    if (!is_numeric(_map)) show_error($"{_GMFUNCTION_} :: _map expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _map);

    // param: _marker, type: Int32
    if (!is_numeric(_marker)) show_error($"{_GMFUNCTION_} :: _marker expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _marker);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMMaps_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    // param: _scale, type: Float64
    if (!is_numeric(_scale)) show_error($"{_GMFUNCTION_} :: _scale expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _scale);

    var __return_value__ = __maps_marker_set_image(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function maps_marker_clear_image (no wrapper is required)


// Skipping function maps_marker_remove (no wrapper is required)


/**
 * @param {Real} _map
 * @param {Array[Real]} _points
 * @param {Struct.MapsShapeStyle} _style
 * @returns {Real}
 */
function maps_polyline_add(_map, _points, _style)
{
    var __available__ = __GMMaps_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _map, type: Int32
    if (!is_numeric(_map)) show_error($"{_GMFUNCTION_} :: _map expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _map);

    // param: _points, type: Float64[]
    if (!is_array(_points)) show_error($"{_GMFUNCTION_} :: _points expected array", true);
    var __length__ = array_length(_points);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_points[_i])) show_error($"{_GMFUNCTION_} :: _points[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _points[_i]);
    }

    // param: _style, type: optional<struct MapsShapeStyle>
    if (is_undefined(_style))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_style.__uid != 312178580) show_error($"{_GMFUNCTION_} :: _style expected MapsShapeStyle", true);
        __MapsShapeStyle_encode(_style, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    var __return_value__ = __maps_polyline_add(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _map
 * @param {Array[Real]} _points
 * @param {Struct.MapsShapeStyle} _style
 * @returns {Real}
 */
function maps_polygon_add(_map, _points, _style)
{
    var __available__ = __GMMaps_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _map, type: Int32
    if (!is_numeric(_map)) show_error($"{_GMFUNCTION_} :: _map expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _map);

    // param: _points, type: Float64[]
    if (!is_array(_points)) show_error($"{_GMFUNCTION_} :: _points expected array", true);
    var __length__ = array_length(_points);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_points[_i])) show_error($"{_GMFUNCTION_} :: _points[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _points[_i]);
    }

    // param: _style, type: optional<struct MapsShapeStyle>
    if (is_undefined(_style))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_style.__uid != 312178580) show_error($"{_GMFUNCTION_} :: _style expected MapsShapeStyle", true);
        __MapsShapeStyle_encode(_style, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    var __return_value__ = __maps_polygon_add(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _map
 * @param {Real} _latitude
 * @param {Real} _longitude
 * @param {Real} _radius
 * @param {Struct.MapsShapeStyle} _style
 * @returns {Real}
 */
function maps_circle_add(_map, _latitude, _longitude, _radius, _style)
{
    var __available__ = __GMMaps_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _map, type: Int32
    if (!is_numeric(_map)) show_error($"{_GMFUNCTION_} :: _map expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _map);

    // param: _latitude, type: Float64
    if (!is_numeric(_latitude)) show_error($"{_GMFUNCTION_} :: _latitude expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _latitude);

    // param: _longitude, type: Float64
    if (!is_numeric(_longitude)) show_error($"{_GMFUNCTION_} :: _longitude expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _longitude);

    // param: _radius, type: Float64
    if (!is_numeric(_radius)) show_error($"{_GMFUNCTION_} :: _radius expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _radius);

    // param: _style, type: optional<struct MapsShapeStyle>
    if (is_undefined(_style))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_style.__uid != 312178580) show_error($"{_GMFUNCTION_} :: _style expected MapsShapeStyle", true);
        __MapsShapeStyle_encode(_style, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    var __return_value__ = __maps_circle_add(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _map
 * @param {Real} _shape
 * @param {Array[Real]} _points
 * @returns {Real}
 */
function maps_shape_set_points(_map, _shape, _points)
{
    var __available__ = __GMMaps_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _map, type: Int32
    if (!is_numeric(_map)) show_error($"{_GMFUNCTION_} :: _map expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _map);

    // param: _shape, type: Int32
    if (!is_numeric(_shape)) show_error($"{_GMFUNCTION_} :: _shape expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _shape);

    // param: _points, type: Float64[]
    if (!is_array(_points)) show_error($"{_GMFUNCTION_} :: _points expected array", true);
    var __length__ = array_length(_points);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_points[_i])) show_error($"{_GMFUNCTION_} :: _points[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _points[_i]);
    }

    var __return_value__ = __maps_shape_set_points(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function maps_circle_set (no wrapper is required)


/**
 * @param {Real} _map
 * @param {Real} _shape
 * @param {Struct.MapsShapeStyle} _style
 * @returns {Real}
 */
function maps_shape_set_style(_map, _shape, _style)
{
    var __available__ = __GMMaps_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _map, type: Int32
    if (!is_numeric(_map)) show_error($"{_GMFUNCTION_} :: _map expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _map);

    // param: _shape, type: Int32
    if (!is_numeric(_shape)) show_error($"{_GMFUNCTION_} :: _shape expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _shape);

    // param: _style, type: struct MapsShapeStyle
    if (_style.__uid != 312178580) show_error($"{_GMFUNCTION_} :: _style expected MapsShapeStyle", true);
    __MapsShapeStyle_encode(_style, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    var __return_value__ = __maps_shape_set_style(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function maps_shape_remove (no wrapper is required)


// Skipping function maps_clear (no wrapper is required)


// Skipping function maps_location_permission_status (no wrapper is required)


/**
 * @param {Function} _callback
 * @returns {Real}
 */
function maps_location_permission_request(_callback)
{
    var __available__ = __GMMaps_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMMaps_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __maps_location_permission_request(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _address
 * @param {Real} _max_results
 * @param {Function} _callback
 * @returns {Real}
 */
function maps_geocode(_address, _max_results, _callback)
{
    var __available__ = __GMMaps_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMMaps_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _address, type: String
    if (!is_string(_address)) show_error($"{_GMFUNCTION_} :: _address expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_address));
    buffer_write(__args_buffer__, buffer_string, _address);

    // param: _max_results, type: Int32
    if (!is_numeric(_max_results)) show_error($"{_GMFUNCTION_} :: _max_results expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _max_results);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __maps_geocode(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _latitude
 * @param {Real} _longitude
 * @param {Real} _max_results
 * @param {Function} _callback
 * @returns {Real}
 */
function maps_reverse_geocode(_latitude, _longitude, _max_results, _callback)
{
    var __available__ = __GMMaps_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMMaps_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _latitude, type: Float64
    if (!is_numeric(_latitude)) show_error($"{_GMFUNCTION_} :: _latitude expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _latitude);

    // param: _longitude, type: Float64
    if (!is_numeric(_longitude)) show_error($"{_GMFUNCTION_} :: _longitude expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _longitude);

    // param: _max_results, type: Int32
    if (!is_numeric(_max_results)) show_error($"{_GMFUNCTION_} :: _max_results expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _max_results);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __maps_reverse_geocode(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Struct.MapsSnapshotOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function maps_snapshot(_options, _callback)
{
    var __available__ = __GMMaps_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMMaps_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _options, type: struct MapsSnapshotOptions
    if (_options.__uid != 2831581876) show_error($"{_GMFUNCTION_} :: _options expected MapsSnapshotOptions", true);
    __MapsSnapshotOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __maps_snapshot(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _request
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function maps_snapshot_read(_request, _buffer, _offset)
{
    var __available__ = __GMMaps_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _request, type: Int32
    if (!is_numeric(_request)) show_error($"{_GMFUNCTION_} :: _request expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _request);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMMaps_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __maps_snapshot_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function maps_snapshot_free (no wrapper is required)


/// @ignore
function __GMMaps_get_decoders()
{
    static __decoders__ = [
        __MapsCamera_decode,
        __MapsOptions_decode,
        __MapsEvent_decode,
        __MapsMarker_decode,
        __MapsShapeStyle_decode,
        __MapsPoint_decode,
        __MapsPlace_decode,
        __MapsSnapshotOptions_decode,
        __MapsSnapshotResult_decode,
        __MapsPermissionResult_decode,
        __MapsGeocodeResult_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMMaps_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // GMMaps (tools/sync_yy.py): HTML5 can't pass an extension function as a value, and reads strings only
        // up to the buffer's used size, which the extension's bytes don't move.
        var _n = __GMMaps_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _async = __ext_core_get_async_buffer();
            buffer_poke(_async, 0, buffer_u8, 254);
            buffer_set_used_size(_async, _n);
        }
        return _n;
    }, __GMMaps_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMMaps_is_available()
{
    static __available__ = extension_exists("GMMaps");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export MapsError, MapsType, MapsEventType, MapsLocationPermission, MapsCamera, MapsOptions, MapsEvent, MapsMarker, MapsShapeStyle, MapsPoint, MapsPlace, MapsSnapshotOptions, MapsSnapshotResult, MapsPermissionResult, MapsGeocodeResult, maps_create, maps_set_camera, maps_get_camera, maps_set_type, maps_gui_to_world, maps_world_to_gui, maps_marker_add, maps_marker_update, maps_marker_set_image, maps_polyline_add, maps_polygon_add, maps_circle_add, maps_shape_set_points, maps_shape_set_style, maps_location_permission_request, maps_geocode, maps_reverse_geocode, maps_snapshot, maps_snapshot_read
