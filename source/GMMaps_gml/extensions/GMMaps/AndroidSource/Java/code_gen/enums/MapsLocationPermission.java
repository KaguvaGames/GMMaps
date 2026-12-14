// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum MapsLocationPermission
{
    NotDetermined((int)0),
    Denied((int)1),
    Restricted((int)2),
    Granted((int)3);

    private final int value;
    private MapsLocationPermission(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static MapsLocationPermission from(int v)
    {
        switch (v)
        {
            case 0:
                return MapsLocationPermission.NotDetermined;
            case 1:
                return MapsLocationPermission.Denied;
            case 2:
                return MapsLocationPermission.Restricted;
            case 3:
                return MapsLocationPermission.Granted;
            default:
                return null;
        }
    }
}