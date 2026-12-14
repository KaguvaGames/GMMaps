// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import java.util.List;
import ${YYAndroidPackageName}.records.*;

public final class MapsGeocodeResultCodec {
    private MapsGeocodeResultCodec()
    {
    }
    public static MapsGeocodeResult read(ByteBuffer b)
    {
        int request = GMExtWire.readI32(b);

        int error = GMExtWire.readI32(b);

        String message = GMExtWire.readString(b);

        java.util.List<MapsPlace> places = GMExtWire.readList(b, bb -> MapsPlaceCodec.read(bb));

        return new MapsGeocodeResult(request, error, message, places);
    }

    public static void write(GMExtWire.IByteWriter b, MapsGeocodeResult obj)
    {
        GMExtWire.writeI32(b, obj.request());

        GMExtWire.writeI32(b, obj.error());

        GMExtWire.writeString(b, obj.message());

        GMExtWire.writeList(b, obj.places(), (bb, x) -> MapsPlaceCodec.write(bb, x));

    }
}