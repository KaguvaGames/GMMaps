// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum MapsType
{
    Standard((int)0),
    Muted((int)1),
    Dark((int)2),
    Satellite((int)3),
    Hybrid((int)4),
    Custom((int)5);

    private final int value;
    private MapsType(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static MapsType from(int v)
    {
        switch (v)
        {
            case 0:
                return MapsType.Standard;
            case 1:
                return MapsType.Muted;
            case 2:
                return MapsType.Dark;
            case 3:
                return MapsType.Satellite;
            case 4:
                return MapsType.Hybrid;
            case 5:
                return MapsType.Custom;
            default:
                return null;
        }
    }
}