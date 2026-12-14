// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class MapsError : std::int32_t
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
    };

    enum class MapsType : std::int32_t
    {
        Standard = 0,
        Muted = 1,
        Dark = 2,
        Satellite = 3,
        Hybrid = 4,
        Custom = 5
    };

    enum class MapsEventType : std::int32_t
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
    };

    enum class MapsLocationPermission : std::int32_t
    {
        NotDetermined = 0,
        Denied = 1,
        Restricted = 2,
        Granted = 3
    };

}


namespace gm_structs
{
    struct MapsCamera;
    struct MapsOptions;
    struct MapsEvent;
    struct MapsMarker;
    struct MapsShapeStyle;
    struct MapsPoint;
    struct MapsPlace;
    struct MapsSnapshotOptions;
    struct MapsSnapshotResult;
    struct MapsPermissionResult;
    struct MapsGeocodeResult;

    struct MapsCamera
    {
        std::optional<double> latitude;
        std::optional<double> longitude;
        std::optional<double> zoom;
        std::optional<double> bearing;
        std::optional<double> tilt;
    };

    struct MapsOptions
    {
        std::optional<gm_enums::MapsType> type;
        std::optional<std::string> style_url;
        std::optional<double> latitude;
        std::optional<double> longitude;
        std::optional<double> zoom;
        std::optional<double> bearing;
        std::optional<double> tilt;
        std::optional<bool> scroll_gestures;
        std::optional<bool> zoom_gestures;
        std::optional<bool> rotate_gestures;
        std::optional<bool> tilt_gestures;
        std::optional<bool> compass;
        std::optional<bool> scale_bar;
        std::optional<bool> user_location;
        std::optional<double> min_zoom;
        std::optional<double> max_zoom;
        std::optional<bool> visible;
    };

    struct MapsEvent
    {
        std::int32_t type;
        std::int32_t map;
        double latitude;
        double longitude;
        double x;
        double y;
        std::int32_t marker;
        std::int32_t shape;
        double zoom;
        double bearing;
        double tilt;
        bool gesture;
        double accuracy;
        std::int32_t error;
        std::string message;
    };

    struct MapsMarker
    {
        std::optional<double> latitude;
        std::optional<double> longitude;
        std::optional<std::string> title;
        std::optional<double> color;
        std::optional<double> alpha;
        std::optional<double> rotation;
        std::optional<bool> flat;
        std::optional<double> anchor_x;
        std::optional<double> anchor_y;
        std::optional<double> z_index;
        std::optional<bool> visible;
    };

    struct MapsShapeStyle
    {
        std::optional<double> stroke_color;
        std::optional<double> stroke_alpha;
        std::optional<double> stroke_width;
        std::optional<double> fill_color;
        std::optional<double> fill_alpha;
        std::optional<double> z_index;
        std::optional<bool> visible;
    };

    struct MapsPoint
    {
        std::int32_t error;
        double latitude;
        double longitude;
        double x;
        double y;
        bool visible;
    };

    struct MapsPlace
    {
        double latitude;
        double longitude;
        std::string formatted;
        std::string name;
        std::string street;
        std::string house_number;
        std::string city;
        std::string region;
        std::string postal_code;
        std::string country;
        std::string country_code;
    };

    struct MapsSnapshotOptions
    {
        double latitude;
        double longitude;
        double zoom;
        std::int32_t width;
        std::int32_t height;
        std::optional<gm_enums::MapsType> type;
        std::optional<std::string> style_url;
        std::optional<double> bearing;
        std::optional<double> tilt;
    };

    struct MapsSnapshotResult
    {
        std::int32_t request;
        std::int32_t error;
        std::string message;
        std::int32_t width;
        std::int32_t height;
        std::int32_t size;
    };

    struct MapsPermissionResult
    {
        std::int32_t status;
        std::int32_t error;
        std::string message;
    };

    struct MapsGeocodeResult
    {
        std::int32_t request;
        std::int32_t error;
        std::string message;
        std::vector<gm_structs::MapsPlace> places;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::MapsCamera>(gm::byteio::IByteWriter& _buf, const gm_structs::MapsCamera& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.latitude);
        gm::wire::codec::writeValue(_buf, obj.longitude);
        gm::wire::codec::writeValue(_buf, obj.zoom);
        gm::wire::codec::writeValue(_buf, obj.bearing);
        gm::wire::codec::writeValue(_buf, obj.tilt);
    }

    template<>
    inline gm_structs::MapsCamera readValue<gm_structs::MapsCamera>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::MapsCamera obj;
        obj.latitude = gm::wire::codec::readOptional<double>(_buf);
        obj.longitude = gm::wire::codec::readOptional<double>(_buf);
        obj.zoom = gm::wire::codec::readOptional<double>(_buf);
        obj.bearing = gm::wire::codec::readOptional<double>(_buf);
        obj.tilt = gm::wire::codec::readOptional<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::MapsOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::MapsOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.type);
        gm::wire::codec::writeValue(_buf, obj.style_url);
        gm::wire::codec::writeValue(_buf, obj.latitude);
        gm::wire::codec::writeValue(_buf, obj.longitude);
        gm::wire::codec::writeValue(_buf, obj.zoom);
        gm::wire::codec::writeValue(_buf, obj.bearing);
        gm::wire::codec::writeValue(_buf, obj.tilt);
        gm::wire::codec::writeValue(_buf, obj.scroll_gestures);
        gm::wire::codec::writeValue(_buf, obj.zoom_gestures);
        gm::wire::codec::writeValue(_buf, obj.rotate_gestures);
        gm::wire::codec::writeValue(_buf, obj.tilt_gestures);
        gm::wire::codec::writeValue(_buf, obj.compass);
        gm::wire::codec::writeValue(_buf, obj.scale_bar);
        gm::wire::codec::writeValue(_buf, obj.user_location);
        gm::wire::codec::writeValue(_buf, obj.min_zoom);
        gm::wire::codec::writeValue(_buf, obj.max_zoom);
        gm::wire::codec::writeValue(_buf, obj.visible);
    }

    template<>
    inline gm_structs::MapsOptions readValue<gm_structs::MapsOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::MapsOptions obj;
        obj.type = gm::wire::codec::readOptional<gm_enums::MapsType>(_buf);
        obj.style_url = gm::wire::codec::readOptional<std::string>(_buf);
        obj.latitude = gm::wire::codec::readOptional<double>(_buf);
        obj.longitude = gm::wire::codec::readOptional<double>(_buf);
        obj.zoom = gm::wire::codec::readOptional<double>(_buf);
        obj.bearing = gm::wire::codec::readOptional<double>(_buf);
        obj.tilt = gm::wire::codec::readOptional<double>(_buf);
        obj.scroll_gestures = gm::wire::codec::readOptional<bool>(_buf);
        obj.zoom_gestures = gm::wire::codec::readOptional<bool>(_buf);
        obj.rotate_gestures = gm::wire::codec::readOptional<bool>(_buf);
        obj.tilt_gestures = gm::wire::codec::readOptional<bool>(_buf);
        obj.compass = gm::wire::codec::readOptional<bool>(_buf);
        obj.scale_bar = gm::wire::codec::readOptional<bool>(_buf);
        obj.user_location = gm::wire::codec::readOptional<bool>(_buf);
        obj.min_zoom = gm::wire::codec::readOptional<double>(_buf);
        obj.max_zoom = gm::wire::codec::readOptional<double>(_buf);
        obj.visible = gm::wire::codec::readOptional<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::MapsEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::MapsEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.type);
        gm::wire::codec::writeValue(_buf, obj.map);
        gm::wire::codec::writeValue(_buf, obj.latitude);
        gm::wire::codec::writeValue(_buf, obj.longitude);
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.marker);
        gm::wire::codec::writeValue(_buf, obj.shape);
        gm::wire::codec::writeValue(_buf, obj.zoom);
        gm::wire::codec::writeValue(_buf, obj.bearing);
        gm::wire::codec::writeValue(_buf, obj.tilt);
        gm::wire::codec::writeValue(_buf, obj.gesture);
        gm::wire::codec::writeValue(_buf, obj.accuracy);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
    }

    template<>
    inline gm_structs::MapsEvent readValue<gm_structs::MapsEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::MapsEvent obj;
        obj.type = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.map = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.latitude = gm::wire::codec::readValue<double>(_buf);
        obj.longitude = gm::wire::codec::readValue<double>(_buf);
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.marker = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.shape = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.zoom = gm::wire::codec::readValue<double>(_buf);
        obj.bearing = gm::wire::codec::readValue<double>(_buf);
        obj.tilt = gm::wire::codec::readValue<double>(_buf);
        obj.gesture = gm::wire::codec::readValue<bool>(_buf);
        obj.accuracy = gm::wire::codec::readValue<double>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::MapsMarker>(gm::byteio::IByteWriter& _buf, const gm_structs::MapsMarker& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.latitude);
        gm::wire::codec::writeValue(_buf, obj.longitude);
        gm::wire::codec::writeValue(_buf, obj.title);
        gm::wire::codec::writeValue(_buf, obj.color);
        gm::wire::codec::writeValue(_buf, obj.alpha);
        gm::wire::codec::writeValue(_buf, obj.rotation);
        gm::wire::codec::writeValue(_buf, obj.flat);
        gm::wire::codec::writeValue(_buf, obj.anchor_x);
        gm::wire::codec::writeValue(_buf, obj.anchor_y);
        gm::wire::codec::writeValue(_buf, obj.z_index);
        gm::wire::codec::writeValue(_buf, obj.visible);
    }

    template<>
    inline gm_structs::MapsMarker readValue<gm_structs::MapsMarker>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::MapsMarker obj;
        obj.latitude = gm::wire::codec::readOptional<double>(_buf);
        obj.longitude = gm::wire::codec::readOptional<double>(_buf);
        obj.title = gm::wire::codec::readOptional<std::string>(_buf);
        obj.color = gm::wire::codec::readOptional<double>(_buf);
        obj.alpha = gm::wire::codec::readOptional<double>(_buf);
        obj.rotation = gm::wire::codec::readOptional<double>(_buf);
        obj.flat = gm::wire::codec::readOptional<bool>(_buf);
        obj.anchor_x = gm::wire::codec::readOptional<double>(_buf);
        obj.anchor_y = gm::wire::codec::readOptional<double>(_buf);
        obj.z_index = gm::wire::codec::readOptional<double>(_buf);
        obj.visible = gm::wire::codec::readOptional<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::MapsShapeStyle>(gm::byteio::IByteWriter& _buf, const gm_structs::MapsShapeStyle& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.stroke_color);
        gm::wire::codec::writeValue(_buf, obj.stroke_alpha);
        gm::wire::codec::writeValue(_buf, obj.stroke_width);
        gm::wire::codec::writeValue(_buf, obj.fill_color);
        gm::wire::codec::writeValue(_buf, obj.fill_alpha);
        gm::wire::codec::writeValue(_buf, obj.z_index);
        gm::wire::codec::writeValue(_buf, obj.visible);
    }

    template<>
    inline gm_structs::MapsShapeStyle readValue<gm_structs::MapsShapeStyle>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::MapsShapeStyle obj;
        obj.stroke_color = gm::wire::codec::readOptional<double>(_buf);
        obj.stroke_alpha = gm::wire::codec::readOptional<double>(_buf);
        obj.stroke_width = gm::wire::codec::readOptional<double>(_buf);
        obj.fill_color = gm::wire::codec::readOptional<double>(_buf);
        obj.fill_alpha = gm::wire::codec::readOptional<double>(_buf);
        obj.z_index = gm::wire::codec::readOptional<double>(_buf);
        obj.visible = gm::wire::codec::readOptional<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::MapsPoint>(gm::byteio::IByteWriter& _buf, const gm_structs::MapsPoint& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.latitude);
        gm::wire::codec::writeValue(_buf, obj.longitude);
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.visible);
    }

    template<>
    inline gm_structs::MapsPoint readValue<gm_structs::MapsPoint>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::MapsPoint obj;
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.latitude = gm::wire::codec::readValue<double>(_buf);
        obj.longitude = gm::wire::codec::readValue<double>(_buf);
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.visible = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::MapsPlace>(gm::byteio::IByteWriter& _buf, const gm_structs::MapsPlace& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.latitude);
        gm::wire::codec::writeValue(_buf, obj.longitude);
        gm::wire::codec::writeValue(_buf, obj.formatted);
        gm::wire::codec::writeValue(_buf, obj.name);
        gm::wire::codec::writeValue(_buf, obj.street);
        gm::wire::codec::writeValue(_buf, obj.house_number);
        gm::wire::codec::writeValue(_buf, obj.city);
        gm::wire::codec::writeValue(_buf, obj.region);
        gm::wire::codec::writeValue(_buf, obj.postal_code);
        gm::wire::codec::writeValue(_buf, obj.country);
        gm::wire::codec::writeValue(_buf, obj.country_code);
    }

    template<>
    inline gm_structs::MapsPlace readValue<gm_structs::MapsPlace>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::MapsPlace obj;
        obj.latitude = gm::wire::codec::readValue<double>(_buf);
        obj.longitude = gm::wire::codec::readValue<double>(_buf);
        obj.formatted = gm::wire::codec::readValue<std::string>(_buf);
        obj.name = gm::wire::codec::readValue<std::string>(_buf);
        obj.street = gm::wire::codec::readValue<std::string>(_buf);
        obj.house_number = gm::wire::codec::readValue<std::string>(_buf);
        obj.city = gm::wire::codec::readValue<std::string>(_buf);
        obj.region = gm::wire::codec::readValue<std::string>(_buf);
        obj.postal_code = gm::wire::codec::readValue<std::string>(_buf);
        obj.country = gm::wire::codec::readValue<std::string>(_buf);
        obj.country_code = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::MapsSnapshotOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::MapsSnapshotOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.latitude);
        gm::wire::codec::writeValue(_buf, obj.longitude);
        gm::wire::codec::writeValue(_buf, obj.zoom);
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.type);
        gm::wire::codec::writeValue(_buf, obj.style_url);
        gm::wire::codec::writeValue(_buf, obj.bearing);
        gm::wire::codec::writeValue(_buf, obj.tilt);
    }

    template<>
    inline gm_structs::MapsSnapshotOptions readValue<gm_structs::MapsSnapshotOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::MapsSnapshotOptions obj;
        obj.latitude = gm::wire::codec::readValue<double>(_buf);
        obj.longitude = gm::wire::codec::readValue<double>(_buf);
        obj.zoom = gm::wire::codec::readValue<double>(_buf);
        obj.width = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.height = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.type = gm::wire::codec::readOptional<gm_enums::MapsType>(_buf);
        obj.style_url = gm::wire::codec::readOptional<std::string>(_buf);
        obj.bearing = gm::wire::codec::readOptional<double>(_buf);
        obj.tilt = gm::wire::codec::readOptional<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::MapsSnapshotResult>(gm::byteio::IByteWriter& _buf, const gm_structs::MapsSnapshotResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.request);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.size);
    }

    template<>
    inline gm_structs::MapsSnapshotResult readValue<gm_structs::MapsSnapshotResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::MapsSnapshotResult obj;
        obj.request = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.width = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.height = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.size = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::MapsPermissionResult>(gm::byteio::IByteWriter& _buf, const gm_structs::MapsPermissionResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.status);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
    }

    template<>
    inline gm_structs::MapsPermissionResult readValue<gm_structs::MapsPermissionResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::MapsPermissionResult obj;
        obj.status = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::MapsGeocodeResult>(gm::byteio::IByteWriter& _buf, const gm_structs::MapsGeocodeResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.request);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.places);
    }

    template<>
    inline gm_structs::MapsGeocodeResult readValue<gm_structs::MapsGeocodeResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::MapsGeocodeResult obj;
        obj.request = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.places = gm::wire::codec::readVector<gm_structs::MapsPlace>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::MapsCamera>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::MapsOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::MapsEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::MapsMarker>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::MapsShapeStyle>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

    template<>
    struct gm_struct_traits<gm_structs::MapsPoint>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 5;
    };

    template<>
    struct gm_struct_traits<gm_structs::MapsPlace>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 6;
    };

    template<>
    struct gm_struct_traits<gm_structs::MapsSnapshotOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 7;
    };

    template<>
    struct gm_struct_traits<gm_structs::MapsSnapshotResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 8;
    };

    template<>
    struct gm_struct_traits<gm_structs::MapsPermissionResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 9;
    };

    template<>
    struct gm_struct_traits<gm_structs::MapsGeocodeResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 10;
    };

}

std::string maps_get_version();
bool maps_is_supported();
std::string maps_last_error();
std::int32_t maps_set_gui_size(double width, double height);
void maps_shutdown();
std::int32_t maps_create(double x, double y, double width, double height, const std::optional<gm_structs::MapsOptions>& options, const gm::wire::GMFunction& callback);
std::int32_t maps_destroy(std::int32_t map);
bool maps_is_valid(std::int32_t map);
std::int32_t maps_set_rect(std::int32_t map, double x, double y, double width, double height);
std::int32_t maps_set_visible(std::int32_t map, bool visible);
bool maps_is_ready(std::int32_t map);
std::int32_t maps_set_camera(std::int32_t map, const gm_structs::MapsCamera& camera, std::int32_t duration_ms);
std::optional<gm_structs::MapsCamera> maps_get_camera(std::int32_t map);
std::int32_t maps_fit_bounds(std::int32_t map, double south, double west, double north, double east, double padding, std::int32_t duration_ms);
std::int32_t maps_set_zoom_limits(std::int32_t map, double min_zoom, double max_zoom);
std::int32_t maps_set_type(std::int32_t map, gm_enums::MapsType type);
std::int32_t maps_set_style_url(std::int32_t map, std::string_view url);
std::int32_t maps_set_gestures(std::int32_t map, bool scroll, bool zoom, bool rotate, bool tilt);
std::int32_t maps_set_controls(std::int32_t map, bool compass, bool scale_bar);
std::int32_t maps_set_user_location(std::int32_t map, bool show, bool follow);
gm_structs::MapsPoint maps_gui_to_world(std::int32_t map, double x, double y);
gm_structs::MapsPoint maps_world_to_gui(std::int32_t map, double latitude, double longitude);
std::int32_t maps_marker_add(std::int32_t map, const gm_structs::MapsMarker& marker);
std::int32_t maps_marker_update(std::int32_t map, std::int32_t marker, const gm_structs::MapsMarker& changes);
std::int32_t maps_marker_set_position(std::int32_t map, std::int32_t marker, double latitude, double longitude);
std::int32_t maps_marker_set_image(std::int32_t map, std::int32_t marker, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t width, std::int32_t height, double scale);
std::int32_t maps_marker_clear_image(std::int32_t map, std::int32_t marker);
std::int32_t maps_marker_remove(std::int32_t map, std::int32_t marker);
std::int32_t maps_polyline_add(std::int32_t map, const std::vector<double>& points, const std::optional<gm_structs::MapsShapeStyle>& style);
std::int32_t maps_polygon_add(std::int32_t map, const std::vector<double>& points, const std::optional<gm_structs::MapsShapeStyle>& style);
std::int32_t maps_circle_add(std::int32_t map, double latitude, double longitude, double radius, const std::optional<gm_structs::MapsShapeStyle>& style);
std::int32_t maps_shape_set_points(std::int32_t map, std::int32_t shape, const std::vector<double>& points);
std::int32_t maps_circle_set(std::int32_t map, std::int32_t shape, double latitude, double longitude, double radius);
std::int32_t maps_shape_set_style(std::int32_t map, std::int32_t shape, const gm_structs::MapsShapeStyle& style);
std::int32_t maps_shape_remove(std::int32_t map, std::int32_t shape);
std::int32_t maps_clear(std::int32_t map);
std::int32_t maps_location_permission_status();
std::int32_t maps_location_permission_request(const gm::wire::GMFunction& callback);
std::int32_t maps_geocode(std::string_view address, std::int32_t max_results, const gm::wire::GMFunction& callback);
std::int32_t maps_reverse_geocode(double latitude, double longitude, std::int32_t max_results, const gm::wire::GMFunction& callback);
std::int32_t maps_snapshot(const gm_structs::MapsSnapshotOptions& options, const gm::wire::GMFunction& callback);
std::int32_t maps_snapshot_read(std::int32_t request, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t maps_snapshot_free(std::int32_t request);
