// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class MapsPointCodec {
    private MapsPointCodec()
    {
    }
    public static MapsPoint read(ByteBuffer b)
    {
        int error = GMExtWire.readI32(b);

        double latitude = GMExtWire.readF64(b);

        double longitude = GMExtWire.readF64(b);

        double x = GMExtWire.readF64(b);

        double y = GMExtWire.readF64(b);

        boolean visible = GMExtWire.readBool(b);

        return new MapsPoint(error, latitude, longitude, x, y, visible);
    }

    public static void write(GMExtWire.IByteWriter b, MapsPoint obj)
    {
        GMExtWire.writeI32(b, obj.error());

        GMExtWire.writeF64(b, obj.latitude());

        GMExtWire.writeF64(b, obj.longitude());

        GMExtWire.writeF64(b, obj.x());

        GMExtWire.writeF64(b, obj.y());

        GMExtWire.writeBool(b, obj.visible());

    }
}