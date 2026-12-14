// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import java.util.Optional;
import ${YYAndroidPackageName}.enums.*;
import ${YYAndroidPackageName}.records.*;

public final class MapsSnapshotOptionsCodec {
    private MapsSnapshotOptionsCodec()
    {
    }
    public static MapsSnapshotOptions read(ByteBuffer b)
    {
        double latitude = GMExtWire.readF64(b);

        double longitude = GMExtWire.readF64(b);

        double zoom = GMExtWire.readF64(b);

        int width = GMExtWire.readI32(b);

        int height = GMExtWire.readI32(b);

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

        return new MapsSnapshotOptions(latitude, longitude, zoom, width, height, type, style_url, bearing, tilt);
    }

    public static void write(GMExtWire.IByteWriter b, MapsSnapshotOptions obj)
    {
        GMExtWire.writeF64(b, obj.latitude());

        GMExtWire.writeF64(b, obj.longitude());

        GMExtWire.writeF64(b, obj.zoom());

        GMExtWire.writeI32(b, obj.width());

        GMExtWire.writeI32(b, obj.height());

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

    }
}