// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class MapsPlaceCodec {
    private MapsPlaceCodec()
    {
    }
    public static MapsPlace read(ByteBuffer b)
    {
        double latitude = GMExtWire.readF64(b);

        double longitude = GMExtWire.readF64(b);

        String formatted = GMExtWire.readString(b);

        String name = GMExtWire.readString(b);

        String street = GMExtWire.readString(b);

        String house_number = GMExtWire.readString(b);

        String city = GMExtWire.readString(b);

        String region = GMExtWire.readString(b);

        String postal_code = GMExtWire.readString(b);

        String country = GMExtWire.readString(b);

        String country_code = GMExtWire.readString(b);

        return new MapsPlace(latitude, longitude, formatted, name, street, house_number, city, region, postal_code, country, country_code);
    }

    public static void write(GMExtWire.IByteWriter b, MapsPlace obj)
    {
        GMExtWire.writeF64(b, obj.latitude());

        GMExtWire.writeF64(b, obj.longitude());

        GMExtWire.writeString(b, obj.formatted());

        GMExtWire.writeString(b, obj.name());

        GMExtWire.writeString(b, obj.street());

        GMExtWire.writeString(b, obj.house_number());

        GMExtWire.writeString(b, obj.city());

        GMExtWire.writeString(b, obj.region());

        GMExtWire.writeString(b, obj.postal_code());

        GMExtWire.writeString(b, obj.country());

        GMExtWire.writeString(b, obj.country_code());

    }
}