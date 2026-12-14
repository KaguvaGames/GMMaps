{
  "$GMExtension": "",
  "%Name": "GMMaps",
  "androidactivityinject": null,
  "androidclassname": "GMMaps",
  "androidcodeinjection": "\r\n<YYAndroidManifestManifestInject>\r\n<toExpand condition='${YYEXTOPT_GMMaps_android_location}'>\r\n<uses-permission android:name=\"android.permission.ACCESS_COARSE_LOCATION\" />\r\n<uses-permission android:name=\"android.permission.ACCESS_FINE_LOCATION\" />\r\n<uses-feature android:name=\"android.hardware.location\" android:required=\"false\" />\r\n</toExpand>\r\n<uses-permission android:name=\"android.permission.INTERNET\" />\r\n<uses-permission android:name=\"android.permission.ACCESS_NETWORK_STATE\" />\r\n</YYAndroidManifestManifestInject>\r\n\r\n<YYAndroidGradleDependencies>\r\nimplementation 'org.maplibre.gl:android-sdk-opengl:13.8.0'\r\n</YYAndroidGradleDependencies>\r\n",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMMaps",
  "copyToTargets": -1,
  "description": "Native maps over the game: MapKit (iOS, macOS), MapLibre (Android, HTML5)",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": 9223372036854775775,
      "filename": "GMMaps.ext",
      "final": "maps_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__maps_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_is_supported",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_is_supported",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_is_supported",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__maps_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_set_gui_size",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} width\n@param {Real} height\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_set_gui_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_set_gui_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_create",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_create",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__maps_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} map\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_is_valid",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} map\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_is_valid",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_is_valid",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_set_rect",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} x\n@param {Real} y\n@param {Real} width\n@param {Real} height\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_set_rect",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_set_rect",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_set_visible",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} visible\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_set_visible",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_set_visible",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_is_ready",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} map\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_is_ready",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_is_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_set_camera",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_set_camera",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__maps_set_camera",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_get_camera",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} map\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_get_camera",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__maps_get_camera",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_fit_bounds",
          "argCount": 7,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} south\n@param {Real} west\n@param {Real} north\n@param {Real} east\n@param {Real} padding\n@param {Real} duration_ms\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_fit_bounds",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_fit_bounds",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_set_zoom_limits",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} min_zoom\n@param {Real} max_zoom\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_set_zoom_limits",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_set_zoom_limits",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_set_type",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_set_type",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__maps_set_type",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_set_style_url",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} map\n@param {String} url\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_set_style_url",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_set_style_url",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_set_gestures",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} scroll\n@param {Real} zoom\n@param {Real} rotate\n@param {Real} tilt\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_set_gestures",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_set_gestures",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_set_controls",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} compass\n@param {Real} scale_bar\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_set_controls",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_set_controls",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_set_user_location",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} show\n@param {Real} follow\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_set_user_location",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_set_user_location",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_gui_to_world",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_gui_to_world",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__maps_gui_to_world",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_world_to_gui",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_world_to_gui",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__maps_world_to_gui",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_marker_add",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_marker_add",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__maps_marker_add",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_marker_update",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_marker_update",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__maps_marker_update",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_marker_set_position",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} marker\n@param {Real} latitude\n@param {Real} longitude\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_marker_set_position",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_marker_set_position",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_marker_set_image",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_marker_set_image",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__maps_marker_set_image",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_marker_clear_image",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} marker\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_marker_clear_image",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_marker_clear_image",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_marker_remove",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} marker\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_marker_remove",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_marker_remove",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_polyline_add",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_polyline_add",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__maps_polyline_add",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_polygon_add",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_polygon_add",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__maps_polygon_add",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_circle_add",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_circle_add",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__maps_circle_add",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_shape_set_points",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_shape_set_points",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__maps_shape_set_points",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_circle_set",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} shape\n@param {Real} latitude\n@param {Real} longitude\n@param {Real} radius\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_circle_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_circle_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_shape_set_style",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_shape_set_style",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__maps_shape_set_style",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_shape_remove",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} shape\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_shape_remove",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_shape_remove",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_clear",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} map\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_clear",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_clear",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_location_permission_status",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_location_permission_status",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_location_permission_status",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_location_permission_request",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_location_permission_request",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__maps_location_permission_request",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_geocode",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_geocode",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__maps_geocode",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_reverse_geocode",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_reverse_geocode",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__maps_reverse_geocode",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_snapshot",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_snapshot",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__maps_snapshot",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_snapshot_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_snapshot_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__maps_snapshot_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_snapshot_free",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} request\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_snapshot_free",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "maps_snapshot_free",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMMaps_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMMaps_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMMaps_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMMaps_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMMaps_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMMaps_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMMaps.dll",
          "name": "GMMaps.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMMaps.dylib",
          "name": "libGMMaps.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMMaps.so",
          "name": "libGMMaps.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    },
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": 32,
      "filename": "GMMaps.js",
      "final": "maps_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__maps_get_version",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_is_supported",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_is_supported",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_is_supported",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__maps_last_error",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_set_gui_size",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} width\n@param {Real} height\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_set_gui_size",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_set_gui_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_shutdown",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_create",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_create",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__maps_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} map\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_destroy",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_is_valid",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} map\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_is_valid",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_is_valid",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_set_rect",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} x\n@param {Real} y\n@param {Real} width\n@param {Real} height\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_set_rect",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_set_rect",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_set_visible",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} visible\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_set_visible",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_set_visible",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_is_ready",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} map\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_is_ready",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_is_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_set_camera",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_set_camera",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__maps_set_camera",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_get_camera",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} map\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_get_camera",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__maps_get_camera",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_fit_bounds",
          "argCount": 7,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} south\n@param {Real} west\n@param {Real} north\n@param {Real} east\n@param {Real} padding\n@param {Real} duration_ms\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_fit_bounds",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_fit_bounds",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_set_zoom_limits",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} min_zoom\n@param {Real} max_zoom\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_set_zoom_limits",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_set_zoom_limits",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_set_type",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_set_type",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__maps_set_type",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_set_style_url",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} map\n@param {String} url\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_set_style_url",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_set_style_url",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_set_gestures",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} scroll\n@param {Real} zoom\n@param {Real} rotate\n@param {Real} tilt\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_set_gestures",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_set_gestures",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_set_controls",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} compass\n@param {Real} scale_bar\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_set_controls",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_set_controls",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_set_user_location",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} show\n@param {Real} follow\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_set_user_location",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_set_user_location",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_gui_to_world",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_gui_to_world",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__maps_gui_to_world",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_world_to_gui",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_world_to_gui",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__maps_world_to_gui",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_marker_add",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_marker_add",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__maps_marker_add",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_marker_update",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_marker_update",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__maps_marker_update",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_marker_set_position",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} marker\n@param {Real} latitude\n@param {Real} longitude\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_marker_set_position",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_marker_set_position",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_marker_set_image",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_marker_set_image",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__maps_marker_set_image",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_marker_clear_image",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} marker\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_marker_clear_image",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_marker_clear_image",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_marker_remove",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} marker\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_marker_remove",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_marker_remove",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_polyline_add",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_polyline_add",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__maps_polyline_add",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_polygon_add",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_polygon_add",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__maps_polygon_add",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_circle_add",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_circle_add",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__maps_circle_add",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_shape_set_points",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_shape_set_points",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__maps_shape_set_points",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_circle_set",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} shape\n@param {Real} latitude\n@param {Real} longitude\n@param {Real} radius\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_circle_set",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_circle_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_shape_set_style",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_shape_set_style",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__maps_shape_set_style",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_shape_remove",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} map\n@param {Real} shape\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_shape_remove",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_shape_remove",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_clear",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} map\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_clear",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_clear",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_location_permission_status",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_location_permission_status",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_location_permission_status",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_location_permission_request",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_location_permission_request",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__maps_location_permission_request",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_geocode",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_geocode",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__maps_geocode",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_reverse_geocode",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_reverse_geocode",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__maps_reverse_geocode",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_snapshot",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_snapshot",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__maps_snapshot",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__maps_snapshot_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_snapshot_read",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__maps_snapshot_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "maps_snapshot_free",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} request\n@returns {Real}",
          "externalName": "__EXT_NATIVE__maps_snapshot_free",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "maps_snapshot_free",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMMaps_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMMaps_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__GMMaps_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMMaps_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMMaps_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__GMMaps_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 5,
      "name": "",
      "origname": "",
      "ProxyFiles": [],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": true,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "\r\n<YYIosPlist>\r\n<toExpand condition='${YYEXTOPT_GMMaps_ios_location}'>\r\n<key>NSLocationWhenInUseUsageDescription</key>\r\n<string>${YYEXTOPT_GMMaps_ios_location_text}</string>\r\n</toExpand>\r\n</YYIosPlist>\r\n",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "MapKit.framework",
      "embed": 0,
      "name": "MapKit.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "CoreLocation.framework",
      "embed": 0,
      "name": "CoreLocation.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMMaps.xcframework",
      "embed": 0,
      "name": "GMMaps.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "MIT",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMMaps",
  "options": [
    {
      "$GMExtensionOption": "",
      "%Name": "__label_styles",
      "defaultValue": "Map styles (Android, HTML5):",
      "description": "",
      "displayName": "",
      "exportToINI": false,
      "extensionId": null,
      "guid": "4497f3d8-f3cf-5760-bf86-ad94952870ad",
      "hidden": false,
      "listItems": [],
      "name": "__label_styles",
      "optType": 5,
      "resourceType": "GMExtensionOption",
      "resourceVersion": "2.0"
    },
    {
      "$GMExtensionOption": "",
      "%Name": "style_standard",
      "defaultValue": "https://tiles.openfreemap.org/styles/liberty",
      "description": "MapLibre style URL for MapsType.Standard. Default: OpenFreeMap Liberty (OpenStreetMap data, no key).",
      "displayName": "Standard style",
      "exportToINI": false,
      "extensionId": null,
      "guid": "fff80aa0-06a6-58a9-88d5-89ade636ce4b",
      "hidden": false,
      "listItems": [],
      "name": "style_standard",
      "optType": 2,
      "resourceType": "GMExtensionOption",
      "resourceVersion": "2.0"
    },
    {
      "$GMExtensionOption": "",
      "%Name": "style_muted",
      "defaultValue": "https://tiles.openfreemap.org/styles/positron",
      "description": "MapLibre style URL for MapsType.Muted. Default: OpenFreeMap Positron.",
      "displayName": "Muted style",
      "exportToINI": false,
      "extensionId": null,
      "guid": "7d91cc49-ab6f-570c-b27c-28fc8c581aa7",
      "hidden": false,
      "listItems": [],
      "name": "style_muted",
      "optType": 2,
      "resourceType": "GMExtensionOption",
      "resourceVersion": "2.0"
    },
    {
      "$GMExtensionOption": "",
      "%Name": "style_dark",
      "defaultValue": "https://tiles.openfreemap.org/styles/dark",
      "description": "MapLibre style URL for MapsType.Dark. Default: OpenFreeMap Dark.",
      "displayName": "Dark style",
      "exportToINI": false,
      "extensionId": null,
      "guid": "8628a0a0-fa2c-5213-a3df-6c766160d92c",
      "hidden": false,
      "listItems": [],
      "name": "style_dark",
      "optType": 2,
      "resourceType": "GMExtensionOption",
      "resourceVersion": "2.0"
    },
    {
      "$GMExtensionOption": "",
      "%Name": "style_satellite",
      "defaultValue": "",
      "description": "MapLibre style URL with aerial imagery for MapsType.Satellite. There is no free keyless imagery: empty means Satellite answers MapsError.Unsupported on Android and HTML5 (iOS and macOS use Apple's imagery).",
      "displayName": "Satellite style",
      "exportToINI": false,
      "extensionId": null,
      "guid": "de6855db-aa7e-5c31-812d-08f8ccc8f5b8",
      "hidden": false,
      "listItems": [],
      "name": "style_satellite",
      "optType": 2,
      "resourceType": "GMExtensionOption",
      "resourceVersion": "2.0"
    },
    {
      "$GMExtensionOption": "",
      "%Name": "style_hybrid",
      "defaultValue": "",
      "description": "MapLibre style URL with imagery and labels for MapsType.Hybrid. Empty means Unsupported on Android and HTML5.",
      "displayName": "Hybrid style",
      "exportToINI": false,
      "extensionId": null,
      "guid": "c5ebb891-6db8-5f46-982f-b96562875ab2",
      "hidden": false,
      "listItems": [],
      "name": "style_hybrid",
      "optType": 2,
      "resourceType": "GMExtensionOption",
      "resourceVersion": "2.0"
    },
    {
      "$GMExtensionOption": "",
      "%Name": "__label_geocoding",
      "defaultValue": "Geocoding (HTML5, and Android devices without a system geocoder):",
      "description": "",
      "displayName": "",
      "exportToINI": false,
      "extensionId": null,
      "guid": "aaa5cba4-facd-5883-a198-2d5f45cf0835",
      "hidden": false,
      "listItems": [],
      "name": "__label_geocoding",
      "optType": 5,
      "resourceType": "GMExtensionOption",
      "resourceVersion": "2.0"
    },
    {
      "$GMExtensionOption": "",
      "%Name": "geocoder_url",
      "defaultValue": "https://nominatim.openstreetmap.org",
      "description": "A Nominatim server. The public one allows 1 request a second and no heavy use (https://operations.osmfoundation.org/policies/nominatim/): for a busy game run your own or use a paid one. Android uses its own Geocoder when the device has one, unless this is set to a server other than the public one.",
      "displayName": "Geocoder URL",
      "exportToINI": false,
      "extensionId": null,
      "guid": "3234312f-ab78-5f93-8c21-fe2c639242d5",
      "hidden": false,
      "listItems": [],
      "name": "geocoder_url",
      "optType": 2,
      "resourceType": "GMExtensionOption",
      "resourceVersion": "2.0"
    },
    {
      "$GMExtensionOption": "",
      "%Name": "__label_web",
      "defaultValue": "HTML5:",
      "description": "",
      "displayName": "",
      "exportToINI": false,
      "extensionId": null,
      "guid": "a772a520-acf5-59b7-928b-f1e031b37887",
      "hidden": false,
      "listItems": [],
      "name": "__label_web",
      "optType": 5,
      "resourceType": "GMExtensionOption",
      "resourceVersion": "2.0"
    },
    {
      "$GMExtensionOption": "",
      "%Name": "maplibre_js_url",
      "defaultValue": "https://unpkg.com/maplibre-gl@5.24.1/dist/maplibre-gl.js",
      "description": "Where the browser loads MapLibre GL JS from (the first time a map or snapshot is made). Host your own copy for offline or strict sites.",
      "displayName": "MapLibre GL JS URL",
      "exportToINI": false,
      "extensionId": null,
      "guid": "b0dfd77b-ef95-53e8-b42f-4ff8c6ea741f",
      "hidden": false,
      "listItems": [],
      "name": "maplibre_js_url",
      "optType": 2,
      "resourceType": "GMExtensionOption",
      "resourceVersion": "2.0"
    },
    {
      "$GMExtensionOption": "",
      "%Name": "maplibre_css_url",
      "defaultValue": "https://unpkg.com/maplibre-gl@5.24.1/dist/maplibre-gl.css",
      "description": "The matching stylesheet.",
      "displayName": "MapLibre CSS URL",
      "exportToINI": false,
      "extensionId": null,
      "guid": "ce01b7c5-690c-52ed-a2cb-41238d5632c8",
      "hidden": false,
      "listItems": [],
      "name": "maplibre_css_url",
      "optType": 2,
      "resourceType": "GMExtensionOption",
      "resourceVersion": "2.0"
    },
    {
      "$GMExtensionOption": "",
      "%Name": "__label_location",
      "defaultValue": "User location:",
      "description": "",
      "displayName": "",
      "exportToINI": false,
      "extensionId": null,
      "guid": "5daa975b-7162-51ed-bec2-85b03240f726",
      "hidden": false,
      "listItems": [],
      "name": "__label_location",
      "optType": 5,
      "resourceType": "GMExtensionOption",
      "resourceVersion": "2.0"
    },
    {
      "$GMExtensionOption": "",
      "%Name": "ios_location",
      "defaultValue": "True",
      "description": "Adds NSLocationWhenInUseUsageDescription to Info.plist (needed for maps_location_permission_request). Turn it off when another extension (GMLocation) already adds it.",
      "displayName": "iOS: add the location text",
      "exportToINI": false,
      "extensionId": null,
      "guid": "d8c7a677-d2db-554e-a4ca-24e786e781b0",
      "hidden": false,
      "listItems": [],
      "name": "ios_location",
      "optType": 0,
      "resourceType": "GMExtensionOption",
      "resourceVersion": "2.0"
    },
    {
      "$GMExtensionOption": "",
      "%Name": "ios_location_text",
      "defaultValue": "This game shows where you are on the map.",
      "description": "Why the game wants the location, shown by iOS when it asks the player.",
      "displayName": "iOS: location text",
      "exportToINI": false,
      "extensionId": null,
      "guid": "edd06f4f-ddf4-5ed2-ab7b-8704e459fc84",
      "hidden": false,
      "listItems": [],
      "name": "ios_location_text",
      "optType": 2,
      "resourceType": "GMExtensionOption",
      "resourceVersion": "2.0"
    },
    {
      "$GMExtensionOption": "",
      "%Name": "android_location",
      "defaultValue": "True",
      "description": "Adds ACCESS_COARSE_LOCATION and ACCESS_FINE_LOCATION to the manifest (needed for the user-location dot).",
      "displayName": "Android: location permissions",
      "exportToINI": false,
      "extensionId": null,
      "guid": "22725056-dab9-5595-a33e-c337d2a2da43",
      "hidden": false,
      "listItems": [],
      "name": "android_location",
      "optType": 0,
      "resourceType": "GMExtensionOption",
      "resourceVersion": "2.0"
    }
  ],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMMaps",
    "path": "folders/GMMaps.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}
