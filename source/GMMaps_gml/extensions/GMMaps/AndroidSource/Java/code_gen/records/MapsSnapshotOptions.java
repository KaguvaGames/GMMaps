// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.records;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.codecs.*;
import ${YYAndroidPackageName}.enums.*;

import java.nio.ByteBuffer;
import java.util.Optional;

public record MapsSnapshotOptions(double latitude, double longitude, double zoom, int width, int height, java.util.Optional<MapsType> type, java.util.Optional<String> style_url, java.util.Optional<Double> bearing, java.util.Optional<Double> tilt) implements GMExtWire.ITypedStruct
{
    public static final int CODEC_ID = 7;
    @Override
    public void encode(GMExtWire.IByteWriter b)
    {
        MapsSnapshotOptionsCodec.write(b, this);
    }
}
