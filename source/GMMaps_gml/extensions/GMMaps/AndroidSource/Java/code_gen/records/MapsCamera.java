// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.records;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.codecs.*;

import java.nio.ByteBuffer;
import java.util.Optional;

public record MapsCamera(java.util.Optional<Double> latitude, java.util.Optional<Double> longitude, java.util.Optional<Double> zoom, java.util.Optional<Double> bearing, java.util.Optional<Double> tilt) implements GMExtWire.ITypedStruct
{
    public static final int CODEC_ID = 0;
    @Override
    public void encode(GMExtWire.IByteWriter b)
    {
        MapsCameraCodec.write(b, this);
    }
}
