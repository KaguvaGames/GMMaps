// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class MapsEventCodec {
    private MapsEventCodec()
    {
    }
    public static MapsEvent read(ByteBuffer b)
    {
        int type = GMExtWire.readI32(b);

        int map = GMExtWire.readI32(b);

        double latitude = GMExtWire.readF64(b);

        double longitude = GMExtWire.readF64(b);

        double x = GMExtWire.readF64(b);

        double y = GMExtWire.readF64(b);

        int marker = GMExtWire.readI32(b);

        int shape = GMExtWire.readI32(b);

        double zoom = GMExtWire.readF64(b);

        double bearing = GMExtWire.readF64(b);

        double tilt = GMExtWire.readF64(b);

        boolean gesture = GMExtWire.readBool(b);

        double accuracy = GMExtWire.readF64(b);

        int error = GMExtWire.readI32(b);

        String message = GMExtWire.readString(b);

        return new MapsEvent(type, map, latitude, longitude, x, y, marker, shape, zoom, bearing, tilt, gesture, accuracy, error, message);
    }

    public static void write(GMExtWire.IByteWriter b, MapsEvent obj)
    {
        GMExtWire.writeI32(b, obj.type());

        GMExtWire.writeI32(b, obj.map());

        GMExtWire.writeF64(b, obj.latitude());

        GMExtWire.writeF64(b, obj.longitude());

        GMExtWire.writeF64(b, obj.x());

        GMExtWire.writeF64(b, obj.y());

        GMExtWire.writeI32(b, obj.marker());

        GMExtWire.writeI32(b, obj.shape());

        GMExtWire.writeF64(b, obj.zoom());

        GMExtWire.writeF64(b, obj.bearing());

        GMExtWire.writeF64(b, obj.tilt());

        GMExtWire.writeBool(b, obj.gesture());

        GMExtWire.writeF64(b, obj.accuracy());

        GMExtWire.writeI32(b, obj.error());

        GMExtWire.writeString(b, obj.message());

    }
}