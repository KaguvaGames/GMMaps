// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum MapsEventType
{
    Ready((int)1),
    Tap((int)2),
    LongPress((int)3),
    MarkerTap((int)4),
    ShapeTap((int)5),
    CameraStarted((int)6),
    CameraIdle((int)7),
    UserLocation((int)8),
    Error((int)9);

    private final int value;
    private MapsEventType(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static MapsEventType from(int v)
    {
        switch (v)
        {
            case 1:
                return MapsEventType.Ready;
            case 2:
                return MapsEventType.Tap;
            case 3:
                return MapsEventType.LongPress;
            case 4:
                return MapsEventType.MarkerTap;
            case 5:
                return MapsEventType.ShapeTap;
            case 6:
                return MapsEventType.CameraStarted;
            case 7:
                return MapsEventType.CameraIdle;
            case 8:
                return MapsEventType.UserLocation;
            case 9:
                return MapsEventType.Error;
            default:
                return null;
        }
    }
}