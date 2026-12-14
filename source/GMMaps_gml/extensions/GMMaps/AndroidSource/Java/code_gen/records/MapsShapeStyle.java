// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.records;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.codecs.*;

import java.nio.ByteBuffer;
import java.util.Optional;

public record MapsShapeStyle(java.util.Optional<Double> stroke_color, java.util.Optional<Double> stroke_alpha, java.util.Optional<Double> stroke_width, java.util.Optional<Double> fill_color, java.util.Optional<Double> fill_alpha, java.util.Optional<Double> z_index, java.util.Optional<Boolean> visible) implements GMExtWire.ITypedStruct
{
    public static final int CODEC_ID = 4;
    @Override
    public void encode(GMExtWire.IByteWriter b)
    {
        MapsShapeStyleCodec.write(b, this);
    }
}
