// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum MapsError
{
    Ok((int)0),
    InvalidHandle((int)-1),
    InvalidArgument((int)-2),
    Unsupported((int)-3),
    NoView((int)-4),
    Busy((int)-5),
    NotFound((int)-6),
    Network((int)-7),
    PermissionDenied((int)-8),
    Failed((int)-9),
    Cancelled((int)-10),
    LimitReached((int)-11);

    private final int value;
    private MapsError(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static MapsError from(int v)
    {
        switch (v)
        {
            case 0:
                return MapsError.Ok;
            case -1:
                return MapsError.InvalidHandle;
            case -2:
                return MapsError.InvalidArgument;
            case -3:
                return MapsError.Unsupported;
            case -4:
                return MapsError.NoView;
            case -5:
                return MapsError.Busy;
            case -6:
                return MapsError.NotFound;
            case -7:
                return MapsError.Network;
            case -8:
                return MapsError.PermissionDenied;
            case -9:
                return MapsError.Failed;
            case -10:
                return MapsError.Cancelled;
            case -11:
                return MapsError.LimitReached;
            default:
                return null;
        }
    }
}