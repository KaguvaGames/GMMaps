// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import java.util.Optional;
import ${YYAndroidPackageName}.records.*;

public final class MapsMarkerCodec {
    private MapsMarkerCodec()
    {
    }
    public static MapsMarker read(ByteBuffer b)
    {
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

        java.util.Optional<String> title = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_title = GMExtWire.readString(b);
            title = java.util.Optional.of(__opt_title);
        }

        java.util.Optional<Double> color = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            double __opt_color = GMExtWire.readF64(b);
            color = java.util.Optional.of(__opt_color);
        }

        java.util.Optional<Double> alpha = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            double __opt_alpha = GMExtWire.readF64(b);
            alpha = java.util.Optional.of(__opt_alpha);
        }

        java.util.Optional<Double> rotation = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            double __opt_rotation = GMExtWire.readF64(b);
            rotation = java.util.Optional.of(__opt_rotation);
        }

        java.util.Optional<Boolean> flat = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_flat = GMExtWire.readBool(b);
            flat = java.util.Optional.of(__opt_flat);
        }

        java.util.Optional<Double> anchor_x = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            double __opt_anchor_x = GMExtWire.readF64(b);
            anchor_x = java.util.Optional.of(__opt_anchor_x);
        }

        java.util.Optional<Double> anchor_y = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            double __opt_anchor_y = GMExtWire.readF64(b);
            anchor_y = java.util.Optional.of(__opt_anchor_y);
        }

        java.util.Optional<Double> z_index = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            double __opt_z_index = GMExtWire.readF64(b);
            z_index = java.util.Optional.of(__opt_z_index);
        }

        java.util.Optional<Boolean> visible = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_visible = GMExtWire.readBool(b);
            visible = java.util.Optional.of(__opt_visible);
        }

        return new MapsMarker(latitude, longitude, title, color, alpha, rotation, flat, anchor_x, anchor_y, z_index, visible);
    }

    public static void write(GMExtWire.IByteWriter b, MapsMarker obj)
    {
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

        GMExtWire.writeBool(b, obj.title() != null && obj.title().isPresent());
        if (obj.title() != null && obj.title().isPresent())
        {
            GMExtWire.writeString(b, obj.title().get());
        }

        GMExtWire.writeBool(b, obj.color() != null && obj.color().isPresent());
        if (obj.color() != null && obj.color().isPresent())
        {
            GMExtWire.writeF64(b, obj.color().get());
        }

        GMExtWire.writeBool(b, obj.alpha() != null && obj.alpha().isPresent());
        if (obj.alpha() != null && obj.alpha().isPresent())
        {
            GMExtWire.writeF64(b, obj.alpha().get());
        }

        GMExtWire.writeBool(b, obj.rotation() != null && obj.rotation().isPresent());
        if (obj.rotation() != null && obj.rotation().isPresent())
        {
            GMExtWire.writeF64(b, obj.rotation().get());
        }

        GMExtWire.writeBool(b, obj.flat() != null && obj.flat().isPresent());
        if (obj.flat() != null && obj.flat().isPresent())
        {
            GMExtWire.writeBool(b, obj.flat().get());
        }

        GMExtWire.writeBool(b, obj.anchor_x() != null && obj.anchor_x().isPresent());
        if (obj.anchor_x() != null && obj.anchor_x().isPresent())
        {
            GMExtWire.writeF64(b, obj.anchor_x().get());
        }

        GMExtWire.writeBool(b, obj.anchor_y() != null && obj.anchor_y().isPresent());
        if (obj.anchor_y() != null && obj.anchor_y().isPresent())
        {
            GMExtWire.writeF64(b, obj.anchor_y().get());
        }

        GMExtWire.writeBool(b, obj.z_index() != null && obj.z_index().isPresent());
        if (obj.z_index() != null && obj.z_index().isPresent())
        {
            GMExtWire.writeF64(b, obj.z_index().get());
        }

        GMExtWire.writeBool(b, obj.visible() != null && obj.visible().isPresent());
        if (obj.visible() != null && obj.visible().isPresent())
        {
            GMExtWire.writeBool(b, obj.visible().get());
        }

    }
}