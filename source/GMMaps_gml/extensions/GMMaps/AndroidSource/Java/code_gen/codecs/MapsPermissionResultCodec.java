// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class MapsPermissionResultCodec {
    private MapsPermissionResultCodec()
    {
    }
    public static MapsPermissionResult read(ByteBuffer b)
    {
        int status = GMExtWire.readI32(b);

        int error = GMExtWire.readI32(b);

        String message = GMExtWire.readString(b);

        return new MapsPermissionResult(status, error, message);
    }

    public static void write(GMExtWire.IByteWriter b, MapsPermissionResult obj)
    {
        GMExtWire.writeI32(b, obj.status());

        GMExtWire.writeI32(b, obj.error());

        GMExtWire.writeString(b, obj.message());

    }
}