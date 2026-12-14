// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.records;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.codecs.*;

import java.nio.ByteBuffer;

public record MapsEvent(int type, int map, double latitude, double longitude, double x, double y, int marker, int shape, double zoom, double bearing, double tilt, boolean gesture, double accuracy, int error, String message) implements GMExtWire.ITypedStruct
{
    public static final int CODEC_ID = 2;
    @Override
    public void encode(GMExtWire.IByteWriter b)
    {
        MapsEventCodec.write(b, this);
    }
}
