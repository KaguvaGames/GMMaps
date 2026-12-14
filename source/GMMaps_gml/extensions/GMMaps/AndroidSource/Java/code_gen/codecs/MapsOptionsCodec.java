// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import java.util.Optional;
import ${YYAndroidPackageName}.enums.*;
import ${YYAndroidPackageName}.records.*;

public final class MapsOptionsCodec {
    private MapsOptionsCodec()
    {
    }
    public static MapsOptions read(ByteBuffer b)
    {
        java.util.Optional<MapsType> type = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            MapsType __opt_type = MapsType.from(GMExtWire.readI32(b));
            type = java.util.Optional.ofNullable(__opt_type);
        }

        java.util.Optional<String> style_url = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_style_url = GMExtWire.readString(b);
            style_url = java.util.Optional.of(__opt_style_url);
        }

        java.util.Optional<Double> latitude = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            double __opt_latitude = GMExtWire.readF64(b);
            latitude = java.util.Optional.of(__opt_latitude);
        }

        java.util.Optional<Double> longitude = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            double __opt_longitude = GMExtWire.readF64(b);
            longitude = java.util.Optional.of(__opt_longitude);
        }

        java.util.Optional<Double> zoom = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            double __opt_zoom = GMExtWire.readF64(b);
            zoom = java.util.Optional.of(__opt_zoom);
        }

        java.util.Optional<Double> bearing = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            double __opt_bearing = GMExtWire.readF64(b);
            bearing = java.util.Optional.of(__opt_bearing);
        }

        java.util.Optional<Double> tilt = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            double __opt_tilt = GMExtWire.readF64(b);
            tilt = java.util.Optional.of(__opt_tilt);
        }

        java.util.Optional<Boolean> scroll_gestures = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_scroll_gestures = GMExtWire.readBool(b);
            scroll_gestures = java.util.Optional.of(__opt_scroll_gestures);
        }

        java.util.Optional<Boolean> zoom_gestures = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_zoom_gestures = GMExtWire.readBool(b);
            zoom_gestures = java.util.Optional.of(__opt_zoom_gestures);
        }

        java.util.Optional<Boolean> rotate_gestures = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_rotate_gestures = GMExtWire.readBool(b);
            rotate_gestures = java.util.Optional.of(__opt_rotate_gestures);
        }

        java.util.Optional<Boolean> tilt_gestures = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_tilt_gestures = GMExtWire.readBool(b);
            tilt_gestures = java.util.Optional.of(__opt_tilt_gestures);
        }

        java.util.Optional<Boolean> compass = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_compass = GMExtWire.readBool(b);
            compass = java.util.Optional.of(__opt_compass);
        }

        java.util.Optional<Boolean> scale_bar = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_scale_bar = GMExtWire.readBool(b);
            scale_bar = java.util.Optional.of(__opt_scale_bar);
        }

        java.util.Optional<Boolean> user_location = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_user_location = GMExtWire.readBool(b);
            user_location = java.util.Optional.of(__opt_user_location);
        }

        java.util.Optional<Double> min_zoom = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            double __opt_min_zoom = GMExtWire.readF64(b);
            min_zoom = java.util.Optional.of(__opt_min_zoom);
        }

        java.util.Optional<Double> max_zoom = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            double __opt_max_zoom = GMExtWire.readF64(b);
            max_zoom = java.util.Optional.of(__opt_max_zoom);
        }

        java.util.Optional<Boolean> visible = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_visible = GMExtWire.readBool(b);
            visible = java.util.Optional.of(__opt_visible);
        }

        return new MapsOptions(type, style_url, latitude, longitude, zoom, bearing, tilt, scroll_gestures, zoom_gestures, rotate_gestures, tilt_gestures, compass, scale_bar, user_location, min_zoom, max_zoom, visible);
    }

    public static void write(GMExtWire.IByteWriter b, MapsOptions obj)
    {
        GMExtWire.writeBool(b, obj.type() != null && obj.type().isPresent());
        if (obj.type() != null && obj.type().isPresent())
        {
            GMExtWire.writeI32(b, obj.type().get().value());
        }

        GMExtWire.writeBool(b, obj.style_url() != null && obj.style_url().isPresent());
        if (obj.style_url() != null && obj.style_url().isPresent())
        {
            GMExtWire.writeString(b, obj.style_url().get());
        }

        GMExtWire.writeBool(b, obj.latitude() != null && obj.latitude().isPresent());
        if (obj.latitude() != null && obj.latitude().isPresent())
        {
            GMExtWire.writeF64(b, obj.latitude().get());
        }

        GMExtWire.writeBool(b, obj.longitude() != null && obj.longitude().isPresent());
        if (obj.longitude() != null && obj.longitude().isPresent())
        {
            GMExtWire.writeF64(b, obj.longitude().get());
        }

        GMExtWire.writeBool(b, obj.zoom() != null && obj.zoom().isPresent());
        if (obj.zoom() != null && obj.zoom().isPresent())
        {
            GMExtWire.writeF64(b, obj.zoom().get());
        }

        GMExtWire.writeBool(b, obj.bearing() != null && obj.bearing().isPresent());
        if (obj.bearing() != null && obj.bearing().isPresent())
        {
            GMExtWire.writeF64(b, obj.bearing().get());
        }

        GMExtWire.writeBool(b, obj.tilt() != null && obj.tilt().isPresent());
        if (obj.tilt() != null && obj.tilt().isPresent())
        {
            GMExtWire.writeF64(b, obj.tilt().get());
        }

        GMExtWire.writeBool(b, obj.scroll_gestures() != null && obj.scroll_gestures().isPresent());
        if (obj.scroll_gestures() != null && obj.scroll_gestures().isPresent())
        {
            GMExtWire.writeBool(b, obj.scroll_gestures().get());
        }

        GMExtWire.writeBool(b, obj.zoom_gestures() != null && obj.zoom_gestures().isPresent());
        if (obj.zoom_gestures() != null && obj.zoom_gestures().isPresent())
        {
            GMExtWire.writeBool(b, obj.zoom_gestures().get());
        }

        GMExtWire.writeBool(b, obj.rotate_gestures() != null && obj.rotate_gestures().isPresent());
        if (obj.rotate_gestures() != null && obj.rotate_gestures().isPresent())
        {
            GMExtWire.writeBool(b, obj.rotate_gestures().get());
        }

        GMExtWire.writeBool(b, obj.tilt_gestures() != null && obj.tilt_gestures().isPresent());
        if (obj.tilt_gestures() != null && obj.tilt_gestures().isPresent())
        {
            GMExtWire.writeBool(b, obj.tilt_gestures().get());
        }

        GMExtWire.writeBool(b, obj.compass() != null && obj.compass().isPresent());
        if (obj.compass() != null && obj.compass().isPresent())
        {
            GMExtWire.writeBool(b, obj.compass().get());
        }

        GMExtWire.writeBool(b, obj.scale_bar() != null && obj.scale_bar().isPresent());
        if (obj.scale_bar() != null && obj.scale_bar().isPresent())
        {
            GMExtWire.writeBool(b, obj.scale_bar().get());
        }

        GMExtWire.writeBool(b, obj.user_location() != null && obj.user_location().isPresent());
        if (obj.user_location() != null && obj.user_location().isPresent())
        {
            GMExtWire.writeBool(b, obj.user_location().get());
        }

        GMExtWire.writeBool(b, obj.min_zoom() != null && obj.min_zoom().isPresent());
        if (obj.min_zoom() != null && obj.min_zoom().isPresent())
        {
            GMExtWire.writeF64(b, obj.min_zoom().get());
        }

        GMExtWire.writeBool(b, obj.max_zoom() != null && obj.max_zoom().isPresent());
        if (obj.max_zoom() != null && obj.max_zoom().isPresent())
        {
            GMExtWire.writeF64(b, obj.max_zoom().get());
        }

        GMExtWire.writeBool(b, obj.visible() != null && obj.visible().isPresent());
        if (obj.visible() != null && obj.visible().isPresent())
        {
            GMExtWire.writeBool(b, obj.visible().get());
        }

    }
}