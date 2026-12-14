// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import java.util.Optional;
import ${YYAndroidPackageName}.records.*;

public final class MapsShapeStyleCodec {
    private MapsShapeStyleCodec()
    {
    }
    public static MapsShapeStyle read(ByteBuffer b)
    {
        java.util.Optional<Double> stroke_color = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            double __opt_stroke_color = GMExtWire.readF64(b);
            stroke_color = java.util.Optional.of(__opt_stroke_color);
        }

        java.util.Optional<Double> stroke_alpha = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            double __opt_stroke_alpha = GMExtWire.readF64(b);
            stroke_alpha = java.util.Optional.of(__opt_stroke_alpha);
        }

        java.util.Optional<Double> stroke_width = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            double __opt_stroke_width = GMExtWire.readF64(b);
            stroke_width = java.util.Optional.of(__opt_stroke_width);
        }

        java.util.Optional<Double> fill_color = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            double __opt_fill_color = GMExtWire.readF64(b);
            fill_color = java.util.Optional.of(__opt_fill_color);
        }

        java.util.Optional<Double> fill_alpha = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            double __opt_fill_alpha = GMExtWire.readF64(b);
            fill_alpha = java.util.Optional.of(__opt_fill_alpha);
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

        return new MapsShapeStyle(stroke_color, stroke_alpha, stroke_width, fill_color, fill_alpha, z_index, visible);
    }

    public static void write(GMExtWire.IByteWriter b, MapsShapeStyle obj)
    {
        GMExtWire.writeBool(b, obj.stroke_color() != null && obj.stroke_color().isPresent());
        if (obj.stroke_color() != null && obj.stroke_color().isPresent())
        {
            GMExtWire.writeF64(b, obj.stroke_color().get());
        }

        GMExtWire.writeBool(b, obj.stroke_alpha() != null && obj.stroke_alpha().isPresent());
        if (obj.stroke_alpha() != null && obj.stroke_alpha().isPresent())
        {
            GMExtWire.writeF64(b, obj.stroke_alpha().get());
        }

        GMExtWire.writeBool(b, obj.stroke_width() != null && obj.stroke_width().isPresent());
        if (obj.stroke_width() != null && obj.stroke_width().isPresent())
        {
            GMExtWire.writeF64(b, obj.stroke_width().get());
        }

        GMExtWire.writeBool(b, obj.fill_color() != null && obj.fill_color().isPresent());
        if (obj.fill_color() != null && obj.fill_color().isPresent())
        {
            GMExtWire.writeF64(b, obj.fill_color().get());
        }

        GMExtWire.writeBool(b, obj.fill_alpha() != null && obj.fill_alpha().isPresent());
        if (obj.fill_alpha() != null && obj.fill_alpha().isPresent())
        {
            GMExtWire.writeF64(b, obj.fill_alpha().get());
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