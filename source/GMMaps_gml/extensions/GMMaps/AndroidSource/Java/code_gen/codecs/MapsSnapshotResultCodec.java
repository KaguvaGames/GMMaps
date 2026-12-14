// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class MapsSnapshotResultCodec {
    private MapsSnapshotResultCodec()
    {
    }
    public static MapsSnapshotResult read(ByteBuffer b)
    {
        int request = GMExtWire.readI32(b);

        int error = GMExtWire.readI32(b);

        String message = GMExtWire.readString(b);

        int width = GMExtWire.readI32(b);

        int height = GMExtWire.readI32(b);

        int size = GMExtWire.readI32(b);

        return new MapsSnapshotResult(request, error, message, width, height, size);
    }

    public static void write(GMExtWire.IByteWriter b, MapsSnapshotResult obj)
    {
        GMExtWire.writeI32(b, obj.request());

        GMExtWire.writeI32(b, obj.error());

        GMExtWire.writeString(b, obj.message());

        GMExtWire.writeI32(b, obj.width());

        GMExtWire.writeI32(b, obj.height());

        GMExtWire.writeI32(b, obj.size());

    }
}