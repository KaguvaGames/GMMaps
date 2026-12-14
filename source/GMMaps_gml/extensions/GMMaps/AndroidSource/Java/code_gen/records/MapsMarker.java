// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.records;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.codecs.*;

import java.nio.ByteBuffer;
import java.util.Optional;

public record MapsMarker(java.util.Optional<Double> latitude, java.util.Optional<Double> longitude, java.util.Optional<String> title, java.util.Optional<Double> color, java.util.Optional<Double> alpha, java.util.Optional<Double> rotation, java.util.Optional<Boolean> flat, java.util.Optional<Double> anchor_x, java.util.Optional<Double> anchor_y, java.util.Optional<Double> z_index, java.util.Optional<Boolean> visible) implements GMExtWire.ITypedStruct
{
    public static final int CODEC_ID = 3;
    @Override
    public void encode(GMExtWire.IByteWriter b)
    {
        MapsMarkerCodec.write(b, this);
    }
}
