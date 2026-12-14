// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.records;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.codecs.*;
import ${YYAndroidPackageName}.enums.*;

import java.nio.ByteBuffer;
import java.util.Optional;

public record MapsOptions(java.util.Optional<MapsType> type, java.util.Optional<String> style_url, java.util.Optional<Double> latitude, java.util.Optional<Double> longitude, java.util.Optional<Double> zoom, java.util.Optional<Double> bearing, java.util.Optional<Double> tilt, java.util.Optional<Boolean> scroll_gestures, java.util.Optional<Boolean> zoom_gestures, java.util.Optional<Boolean> rotate_gestures, java.util.Optional<Boolean> tilt_gestures, java.util.Optional<Boolean> compass, java.util.Optional<Boolean> scale_bar, java.util.Optional<Boolean> user_location, java.util.Optional<Double> min_zoom, java.util.Optional<Double> max_zoom, java.util.Optional<Boolean> visible) implements GMExtWire.ITypedStruct
{
    public static final int CODEC_ID = 1;
    @Override
    public void encode(GMExtWire.IByteWriter b)
    {
        MapsOptionsCodec.write(b, this);
    }
}
