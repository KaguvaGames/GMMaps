// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import java.util.Optional;
import ${YYAndroidPackageName}.records.*;

public final class MapsCameraCodec {
    private MapsCameraCodec()
    {
    }
    public static MapsCamera read(ByteBuffer b)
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

        return new MapsCamera(latitude, longitude, zoom, bearing, tilt);
    }

    public static void write(GMExtWire.IByteWriter b, MapsCamera obj)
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

    }
}