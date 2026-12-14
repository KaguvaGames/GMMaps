/**
 * @function_partial maps_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial maps_is_supported
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial maps_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial maps_set_gui_size
 * @param {Real} width
 * @param {Real} height
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_shutdown
 * @function_end
 */

/**
 * @function_partial maps_create
 * @param {Real} x
 * @param {Real} y
 * @param {Real} width
 * @param {Real} height
 * @param {Struct.MapsOptions} [options]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_destroy
 * @param {Real} map
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_is_valid
 * @param {Real} map
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial maps_set_rect
 * @param {Real} map
 * @param {Real} x
 * @param {Real} y
 * @param {Real} width
 * @param {Real} height
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_set_visible
 * @param {Real} map
 * @param {Bool} visible
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_is_ready
 * @param {Real} map
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial maps_set_camera
 * @param {Real} map
 * @param {Struct.MapsCamera} camera
 * @param {Real} duration_ms
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_get_camera
 * @param {Real} map
 * @returns {Struct.MapsCamera}
 * @function_end
 */

/**
 * @function_partial maps_fit_bounds
 * @param {Real} map
 * @param {Real} south
 * @param {Real} west
 * @param {Real} north
 * @param {Real} east
 * @param {Real} padding
 * @param {Real} duration_ms
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_set_zoom_limits
 * @param {Real} map
 * @param {Real} min_zoom
 * @param {Real} max_zoom
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_set_type
 * @param {Real} map
 * @param {Enum.MapsType} type
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_set_style_url
 * @param {Real} map
 * @param {String} url
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_set_gestures
 * @param {Real} map
 * @param {Bool} scroll
 * @param {Bool} zoom
 * @param {Bool} rotate
 * @param {Bool} tilt
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_set_controls
 * @param {Real} map
 * @param {Bool} compass
 * @param {Bool} scale_bar
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_set_user_location
 * @param {Real} map
 * @param {Bool} show
 * @param {Bool} follow
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_gui_to_world
 * @param {Real} map
 * @param {Real} x
 * @param {Real} y
 * @returns {Struct.MapsPoint}
 * @function_end
 */

/**
 * @function_partial maps_world_to_gui
 * @param {Real} map
 * @param {Real} latitude
 * @param {Real} longitude
 * @returns {Struct.MapsPoint}
 * @function_end
 */

/**
 * @function_partial maps_marker_add
 * @param {Real} map
 * @param {Struct.MapsMarker} marker
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_marker_update
 * @param {Real} map
 * @param {Real} marker
 * @param {Struct.MapsMarker} changes
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_marker_set_position
 * @param {Real} map
 * @param {Real} marker
 * @param {Real} latitude
 * @param {Real} longitude
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_marker_set_image
 * @param {Real} map
 * @param {Real} marker
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} width
 * @param {Real} height
 * @param {Real} scale
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_marker_clear_image
 * @param {Real} map
 * @param {Real} marker
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_marker_remove
 * @param {Real} map
 * @param {Real} marker
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_polyline_add
 * @param {Real} map
 * @param {Array[Real]} points
 * @param {Struct.MapsShapeStyle} [style]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_polygon_add
 * @param {Real} map
 * @param {Array[Real]} points
 * @param {Struct.MapsShapeStyle} [style]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_circle_add
 * @param {Real} map
 * @param {Real} latitude
 * @param {Real} longitude
 * @param {Real} radius
 * @param {Struct.MapsShapeStyle} [style]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_shape_set_points
 * @param {Real} map
 * @param {Real} shape
 * @param {Array[Real]} points
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_circle_set
 * @param {Real} map
 * @param {Real} shape
 * @param {Real} latitude
 * @param {Real} longitude
 * @param {Real} radius
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_shape_set_style
 * @param {Real} map
 * @param {Real} shape
 * @param {Struct.MapsShapeStyle} style
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_shape_remove
 * @param {Real} map
 * @param {Real} shape
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_clear
 * @param {Real} map
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_location_permission_status
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_location_permission_request
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_geocode
 * @param {String} address
 * @param {Real} max_results
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_reverse_geocode
 * @param {Real} latitude
 * @param {Real} longitude
 * @param {Real} max_results
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_snapshot
 * @param {Struct.MapsSnapshotOptions} options
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_snapshot_read
 * @param {Real} request
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial maps_snapshot_free
 * @param {Real} request
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial MapsCamera
 * @member {Real} [latitude]
 * @member {Real} [longitude]
 * @member {Real} [zoom]
 * @member {Real} [bearing]
 * @member {Real} [tilt]
 * @struct_end
 */

/**
 * @struct_partial MapsOptions
 * @member {Enum.MapsType} [type]
 * @member {String} [style_url]
 * @member {Real} [latitude]
 * @member {Real} [longitude]
 * @member {Real} [zoom]
 * @member {Real} [bearing]
 * @member {Real} [tilt]
 * @member {Bool} [scroll_gestures]
 * @member {Bool} [zoom_gestures]
 * @member {Bool} [rotate_gestures]
 * @member {Bool} [tilt_gestures]
 * @member {Bool} [compass]
 * @member {Bool} [scale_bar]
 * @member {Bool} [user_location]
 * @member {Real} [min_zoom]
 * @member {Real} [max_zoom]
 * @member {Bool} [visible]
 * @struct_end
 */

/**
 * @struct_partial MapsEvent
 * @member {Real} type
 * @member {Real} map
 * @member {Real} latitude
 * @member {Real} longitude
 * @member {Real} x
 * @member {Real} y
 * @member {Real} marker
 * @member {Real} shape
 * @member {Real} zoom
 * @member {Real} bearing
 * @member {Real} tilt
 * @member {Bool} gesture
 * @member {Real} accuracy
 * @member {Real} error
 * @member {String} message
 * @struct_end
 */

/**
 * @struct_partial MapsMarker
 * @member {Real} [latitude]
 * @member {Real} [longitude]
 * @member {String} [title]
 * @member {Real} [color]
 * @member {Real} [alpha]
 * @member {Real} [rotation]
 * @member {Bool} [flat]
 * @member {Real} [anchor_x]
 * @member {Real} [anchor_y]
 * @member {Real} [z_index]
 * @member {Bool} [visible]
 * @struct_end
 */

/**
 * @struct_partial MapsShapeStyle
 * @member {Real} [stroke_color]
 * @member {Real} [stroke_alpha]
 * @member {Real} [stroke_width]
 * @member {Real} [fill_color]
 * @member {Real} [fill_alpha]
 * @member {Real} [z_index]
 * @member {Bool} [visible]
 * @struct_end
 */

/**
 * @struct_partial MapsPoint
 * @member {Real} error
 * @member {Real} latitude
 * @member {Real} longitude
 * @member {Real} x
 * @member {Real} y
 * @member {Bool} visible
 * @struct_end
 */

/**
 * @struct_partial MapsPlace
 * @member {Real} latitude
 * @member {Real} longitude
 * @member {String} formatted
 * @member {String} name
 * @member {String} street
 * @member {String} house_number
 * @member {String} city
 * @member {String} region
 * @member {String} postal_code
 * @member {String} country
 * @member {String} country_code
 * @struct_end
 */

/**
 * @struct_partial MapsSnapshotOptions
 * @member {Real} latitude
 * @member {Real} longitude
 * @member {Real} zoom
 * @member {Real} width
 * @member {Real} height
 * @member {Enum.MapsType} [type]
 * @member {String} [style_url]
 * @member {Real} [bearing]
 * @member {Real} [tilt]
 * @struct_end
 */

/**
 * @struct_partial MapsSnapshotResult
 * @member {Real} request
 * @member {Real} error
 * @member {String} message
 * @member {Real} width
 * @member {Real} height
 * @member {Real} size
 * @struct_end
 */

/**
 * @struct_partial MapsPermissionResult
 * @member {Real} status
 * @member {Real} error
 * @member {String} message
 * @struct_end
 */

/**
 * @struct_partial MapsGeocodeResult
 * @member {Real} request
 * @member {Real} error
 * @member {String} message
 * @member {Array[Struct.MapsPlace]} places
 * @struct_end
 */

/**
 * @enum_partial MapsError
 * @member Ok
 * @member InvalidHandle
 * @member InvalidArgument
 * @member Unsupported
 * @member NoView
 * @member Busy
 * @member NotFound
 * @member Network
 * @member PermissionDenied
 * @member Failed
 * @member Cancelled
 * @member LimitReached
 * @enum_end
 */

/**
 * @enum_partial MapsType
 * @member Standard
 * @member Muted
 * @member Dark
 * @member Satellite
 * @member Hybrid
 * @member Custom
 * @enum_end
 */

/**
 * @enum_partial MapsEventType
 * @member Ready
 * @member Tap
 * @member LongPress
 * @member MarkerTap
 * @member ShapeTap
 * @member CameraStarted
 * @member CameraIdle
 * @member UserLocation
 * @member Error
 * @enum_end
 */

/**
 * @enum_partial MapsLocationPermission
 * @member NotDetermined
 * @member Denied
 * @member Restricted
 * @member Granted
 * @enum_end
 */

