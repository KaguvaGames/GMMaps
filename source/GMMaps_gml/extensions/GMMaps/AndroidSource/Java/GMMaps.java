package ${YYAndroidPackageName};

// GMMaps for Android: MapLibre Native (org.maplibre.gl:android-sdk-opengl), no API key.
//
// Threads: GameMaker calls these functions on its runner thread, MapLibre lives on the main (UI) thread. Every
// function runs its body on the main thread (onUi) and waits for it, so all state below is touched by the main
// thread only. Callbacks go through ExtensionCore's queue (GMFunction.call), which any thread may use.
//
// Layout: one FrameLayout ("host") over the game's view, the size of the activity content. GUI units (the size
// given to maps_set_gui_size) map onto it; each map is a FrameLayout box at its GUI rect holding a MapView (texture
// mode, so it draws above GameMaker's SurfaceView) and an overlay with the marker views and the user dot.
// Shapes are one GeoJSON source with a fill and a line layer per shape, in z order.
//
// Zoom: GMMaps uses the web zoom (256 px tiles: zoom 0 shows the world in 256 px); MapLibre's is one less.

import android.Manifest;
import android.app.Activity;
import android.content.Context;
import android.content.SharedPreferences;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.PointF;
import android.graphics.RectF;
import android.graphics.drawable.GradientDrawable;
import android.location.Address;
import android.location.Geocoder;
import android.location.Location;
import android.location.LocationListener;
import android.location.LocationManager;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.TextView;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.ByteBuffer;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Optional;
import java.util.concurrent.Callable;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.FutureTask;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.TimeoutException;

import org.json.JSONArray;
import org.json.JSONObject;

import org.maplibre.android.MapLibre;
import org.maplibre.android.camera.CameraPosition;
import org.maplibre.android.camera.CameraUpdate;
import org.maplibre.android.camera.CameraUpdateFactory;
import org.maplibre.android.geometry.LatLng;
import org.maplibre.android.geometry.LatLngBounds;
import org.maplibre.android.maps.MapLibreMap;
import org.maplibre.android.maps.MapLibreMapOptions;
import org.maplibre.android.maps.MapView;
import org.maplibre.android.maps.Style;
import org.maplibre.android.maps.UiSettings;
import org.maplibre.android.snapshotter.MapSnapshotter;
import org.maplibre.android.style.expressions.Expression;
import org.maplibre.android.style.layers.FillLayer;
import org.maplibre.android.style.layers.LineLayer;
import org.maplibre.android.style.layers.Property;
import org.maplibre.android.style.layers.PropertyFactory;
import org.maplibre.android.style.sources.GeoJsonSource;
import org.maplibre.geojson.Feature;
import org.maplibre.geojson.FeatureCollection;
import org.maplibre.geojson.LineString;
import org.maplibre.geojson.Point;
import org.maplibre.geojson.Polygon;

import ${YYAndroidPackageName}.GMExtWire.GMFunction;
import ${YYAndroidPackageName}.enums.*;
import ${YYAndroidPackageName}.records.*;

public class GMMaps extends GMMapsInternal {
    private static final String TAG = "yoyo";
    private static final String VERSION = "1.0.0";

    private static final int OK = 0, INVALID_HANDLE = -1, INVALID_ARGUMENT = -2, UNSUPPORTED = -3, NO_VIEW = -4, BUSY = -5,
        NOT_FOUND = -6, NETWORK = -7, PERMISSION_DENIED = -8, FAILED = -9, CANCELLED = -10, LIMIT_REACHED = -11;
    private static final int EV_READY = 1, EV_TAP = 2, EV_LONG_PRESS = 3, EV_MARKER_TAP = 4, EV_SHAPE_TAP = 5,
        EV_CAMERA_STARTED = 6, EV_CAMERA_IDLE = 7, EV_USER_LOCATION = 8, EV_ERROR = 9;
    private static final int T_STANDARD = 0, T_MUTED = 1, T_DARK = 2, T_SATELLITE = 3, T_HYBRID = 4, T_CUSTOM = 5;
    private static final int PERM_NOT_DETERMINED = 0, PERM_DENIED = 1, PERM_RESTRICTED = 2, PERM_GRANTED = 3;
    private static final int MAX_MAPS = 16, MAX_SNAPSHOTS = 32, MAX_PENDING = 8, MAX_IMAGE_SIDE = 2048, MAX_MARKER_SIDE = 1024;
    private static final double EARTH_RADIUS = 6378137.0;
    private static final int PERMISSION_REQUEST = 0x4D41; // "MA"
    private static final String SOURCE = "gmmaps-shapes";
    private static final String PREFS = "gmmaps", PREF_ASKED = "location_asked";

    private static final Handler MAIN = new Handler(Looper.getMainLooper());

    // ------------------------------------------------------------------------------------------------------------
    // State (main thread only, except lastError)
    // ------------------------------------------------------------------------------------------------------------

    private static final class MarkerEntry {
        int id;
        double lat, lon;
        String title = "";
        double color = 0x0000FF, alpha = 1, rotation = 0, anchorX = 0.5, anchorY = 1, zIndex = 0;
        boolean flat = false, shown = true;
        Bitmap image;          // the game's picture, or null for the pin
        double imageScale = 1; // image pixels per GUI unit
        ImageView body;
        TextView label;
    }

    private static final class ShapeEntry {
        int id, kind; // 0 polyline, 1 polygon, 2 circle
        double[] pts = new double[0]; // lat, lon, lat, lon...
        double lat, lon, radius;
        double strokeColor = 0xFF0000, strokeAlpha = 1, strokeWidth = 3, fillColor = 0xFF0000, fillAlpha = 0.25, zIndex = 0;
        boolean shown = true;
    }

    private static final class MapEntry {
        int id;
        GMFunction cb;
        double gx, gy, gw, gh;
        boolean shown = true;
        int type;
        String styleUrl = "";
        double minZoom, maxZoom;
        double camLat, camLon, camZoom, camBearing, camTilt; // used until the map exists
        boolean gScroll = true, gZoom = true, gRotate = true, gTilt = true;
        boolean compass = true, scaleBar = false;
        final LinkedHashMap<Integer, MarkerEntry> markers = new LinkedHashMap<>();
        final LinkedHashMap<Integer, ShapeEntry> shapes = new LinkedHashMap<>();
        int nextId = 1;
        FrameLayout box, overlay;
        MapView view;
        MapLibreMap map;
        Style style;
        Object easing; // the animated move that ease() is running, or null
        boolean moving; // CameraStarted sent, CameraIdle not yet
        boolean ready, moveGesture, showUser, follow, destroyed;
        View userDot;
        final List<String> layerIds = new ArrayList<>();
        boolean layersDirty = true, shapesDirty = true;
        long lastErrorAt;
    }

    private static final class Job {
        int request;
        boolean snapshot;
        GMFunction cb;
        Future<?> future;
        MapSnapshotter snapshotter;
    }

    private static volatile String lastError = "";
    private final HashMap<Integer, MapEntry> maps = new HashMap<>();
    private final HashMap<Integer, Job> jobs = new HashMap<>();
    private final HashMap<Integer, byte[]> snapshots = new HashMap<>();
    private int nextMap = 1, nextRequest = 1;
    private double guiW = 0, guiH = 0;
    private FrameLayout host;
    private boolean mapLibreReady;
    private GMFunction permissionCb;
    private LocationManager locationManager;
    private LocationListener locationListener;
    private double[] lastFix; // lat, lon, accuracy
    private ExecutorService geocodeThread;
    private long geocodeLast;
    private boolean activityStarted = true, activityResumed = true;

    // ------------------------------------------------------------------------------------------------------------
    // Helpers
    // ------------------------------------------------------------------------------------------------------------

    private static int fail(int code, String message) {
        lastError = message;
        Log.i(TAG, "GMMaps: " + message);
        return code;
    }
    private static int ok() { lastError = ""; return OK; }

    private interface UiBody<T> { T run() throws Exception; }

    // Runs body on the main thread and returns its value (fallback when it throws or the main thread is stuck)
    private <T> T onUi(T fallback, String fn, UiBody<T> body) {
        Callable<T> c = () -> {
            try { return body.run(); }
            catch (Throwable t) {
                Log.e(TAG, "GMMaps: " + fn + " failed", t);
                lastError = fn + ": " + t;
                return fallback;
            }
        };
        if (Looper.myLooper() == Looper.getMainLooper()) {
            try { return c.call(); } catch (Exception e) { return fallback; }
        }
        FutureTask<T> task = new FutureTask<>(c);
        MAIN.post(task);
        // While Android starts the app, rotates it or brings it back, its main thread waits for the game's next frame
        // (GLSurfaceView), and that frame is the one waiting here: give up at once instead of freezing the game.
        // An idle main thread sits in a native call (RUNNABLE); waiting on a lock or a frame shows as WAITING.
        Thread ui = Looper.getMainLooper().getThread();
        long start = System.nanoTime(), waitingSince = 0;
        while (true) {
            try {
                return task.get(10, TimeUnit.MILLISECONDS);
            } catch (TimeoutException te) {
                long now = System.nanoTime();
                Thread.State st = ui.getState();
                boolean waiting = st == Thread.State.WAITING || st == Thread.State.TIMED_WAITING || st == Thread.State.BLOCKED;
                if (!waiting) waitingSince = 0;
                else if (waitingSince == 0) waitingSince = now;
                boolean stuck = waitingSince != 0 && now - waitingSince > 150_000_000L;
                if (stuck || now - start > 5_000_000_000L) {
                    if (task.cancel(false)) { // not started: it never runs later
                        lastError = fn + (stuck ? ": Android's main thread is waiting for this game frame (the app is starting, rotating or coming back): call again in a later step"
                                                : ": the main thread did not answer in 5 s");
                        Log.i(TAG, "GMMaps: " + lastError);
                        return fallback;
                    }
                    try { return task.get(); } catch (Exception e) { lastError = fn + ": " + e; return fallback; } // already running: let it finish
                }
            } catch (Exception e) {
                lastError = fn + ": the main thread did not answer (" + e + ")";
                return fallback;
            }
        }
    }

    private static boolean finite(double v) { return !Double.isNaN(v) && !Double.isInfinite(v); }
    private static boolean validLat(double v) { return finite(v) && v >= -90 && v <= 90; }
    private static boolean validLon(double v) { return finite(v) && v >= -180 && v <= 180; }
    private static double clamp(double v, double lo, double hi) { return v < lo ? lo : (v > hi ? hi : v); }
    private static double wrap360(double v) { v %= 360; return v < 0 ? v + 360 : v; }
    private static double wrapLon(double v) { return ((v + 180) % 360 + 360) % 360 - 180; }
    private static <T> T opt(Optional<T> o, T def) { return o != null && o.isPresent() ? o.get() : def; }
    private static boolean has(Optional<?> o) { return o != null && o.isPresent(); }

    private static Activity activity() { return RunnerActivity.CurrentActivity; }

    private static String option(String name, String def) {
        String v;
        try { v = GMExtUtils.GetExtensionOption("GMMaps", name); } catch (Throwable t) { v = null; }
        return v == null || v.isEmpty() ? def : v;
    }

    // GameMaker colour 0xBBGGRR -> Android ARGB
    private static int argb(double c, double alpha) {
        int v = finite(c) ? ((int) Math.floor(c)) & 0xFFFFFF : 0;
        int a = (int) Math.round(clamp(alpha, 0, 1) * 255);
        return Color.argb(a, v & 255, (v >> 8) & 255, (v >> 16) & 255);
    }
    private static String rgb(double c) {
        int v = finite(c) ? ((int) Math.floor(c)) & 0xFFFFFF : 0;
        return "rgb(" + (v & 255) + "," + ((v >> 8) & 255) + "," + ((v >> 16) & 255) + ")";
    }

    private float density() { Activity a = activity(); return a != null ? a.getResources().getDisplayMetrics().density : 1f; }

    // GUI units -> host pixels
    private float scaleX() { return host == null || host.getWidth() <= 0 || guiW <= 0 ? 1f : (float) (host.getWidth() / guiW); }
    private float scaleY() { return host == null || host.getHeight() <= 0 || guiH <= 0 ? 1f : (float) (host.getHeight() / guiH); }

    private int nextRequestId() { if (nextRequest >= 0x7FFFFFFF) nextRequest = 1; return nextRequest++; }

    private static MapsEvent event(int type, int map, double lat, double lon, double x, double y, int marker, int shape,
                                   double zoom, double bearing, double tilt, boolean gesture, double accuracy, int error, String msg) {
        return new MapsEvent(type, map, lat, lon, x, y, marker, shape, zoom, bearing, tilt, gesture, accuracy, error, msg == null ? "" : msg);
    }
    private static MapsEvent simpleEvent(int type, int map) { return event(type, map, 0, 0, 0, 0, 0, 0, 0, 0, 0, false, 0, 0, ""); }
    private static MapsEvent errorEvent(int map, int error, String msg) { return event(EV_ERROR, map, 0, 0, 0, 0, 0, 0, 0, 0, 0, false, 0, error, msg); }

    private void send(MapEntry e, MapsEvent ev) { if (e.cb != null && !e.destroyed) e.cb.call(ev); }

    private static void answer(GMFunction cb, Object result) { if (cb != null) cb.call(result); }
    private static MapsGeocodeResult geocodeFailure(int request, int error, String msg) {
        return new MapsGeocodeResult(request, error, msg == null ? "" : msg, new ArrayList<>());
    }
    private static MapsSnapshotResult snapshotFailure(int request, int error, String msg) {
        return new MapsSnapshotResult(request, error, msg == null ? "" : msg, 0, 0, 0);
    }
    private static MapsPoint pointFailure(int error) { return new MapsPoint(error, 0, 0, 0, 0, false); }

    private MapEntry findMap(int id, String fn) {
        MapEntry e = maps.get(id);
        if (e == null) fail(INVALID_HANDLE, fn + ": no map " + id);
        return e;
    }

    private String styleFor(int type, String styleUrl) {
        switch (type) {
            case T_STANDARD: return option("style_standard", "https://tiles.openfreemap.org/styles/liberty");
            case T_MUTED: return option("style_muted", "https://tiles.openfreemap.org/styles/positron");
            case T_DARK: return option("style_dark", "https://tiles.openfreemap.org/styles/dark");
            case T_SATELLITE: return option("style_satellite", "");
            case T_HYBRID: return option("style_hybrid", "");
            case T_CUSTOM: return styleUrl == null ? "" : styleUrl;
        }
        return "";
    }
    // "" when the type / style pair can be shown, else the reason
    private String styleProblem(int type, String styleUrl, String fn) {
        if (type < 0 || type > 5) return fn + ": unknown MapsType " + type;
        if (!styleFor(type, styleUrl).isEmpty()) return "";
        if (type == T_CUSTOM) return fn + ": MapsType.Custom needs a style_url";
        String n = type == T_SATELLITE ? "satellite" : "hybrid";
        return fn + ": no style for " + (type == T_SATELLITE ? "Satellite" : "Hybrid") + " on this platform (set the GMMaps option style_"
            + n + " to a MapLibre style URL with imagery you may use)";
    }

    private boolean ensureMapLibre() {
        if (mapLibreReady) return true;
        Activity a = activity();
        if (a == null) return false;
        MapLibre.getInstance(a.getApplicationContext());
        mapLibreReady = true;
        return true;
    }

    private FrameLayout host() {
        if (host != null) return host;
        Activity a = activity();
        if (a == null) return null;
        ViewGroup content = a.findViewById(android.R.id.content);
        if (content == null) return null;
        host = new FrameLayout(a);
        host.setClipChildren(true);
        content.addView(host, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
        host.addOnLayoutChangeListener((v, l, t, r, b, ol, ot, or, ob) -> {
            if (r - l != or - ol || b - t != ob - ot) MAIN.post(this::relayoutAll);
        });
        return host;
    }

    private void relayoutAll() {
        for (MapEntry e : maps.values()) {
            layout(e);
            for (MarkerEntry m : e.markers.values()) if (m.image != null) styleMarker(e, m);
            shapesChanged(e, false);
            placeMarkers(e);
        }
    }

    private void layout(MapEntry e) {
        if (e.box == null) return;
        float sx = scaleX(), sy = scaleY();
        FrameLayout.LayoutParams lp = new FrameLayout.LayoutParams(Math.max(1, Math.round((float) e.gw * sx)), Math.max(1, Math.round((float) e.gh * sy)));
        lp.leftMargin = Math.round((float) e.gx * sx);
        lp.topMargin = Math.round((float) e.gy * sy);
        lp.gravity = Gravity.TOP | Gravity.START;
        e.box.setLayoutParams(lp);
    }

    private double[] guiFromPoint(PointF p, MapEntry e) {
        return new double[] { e.gx + p.x / scaleX(), e.gy + p.y / scaleY() };
    }

    // ------------------------------------------------------------------------------------------------------------
    // Lifecycle (RunnerSocial)
    // ------------------------------------------------------------------------------------------------------------

    @Override public void onStart() { MAIN.post(() -> { activityStarted = true; for (MapEntry e : maps.values()) if (e.view != null) e.view.onStart(); }); }
    @Override public void onStop() { MAIN.post(() -> { activityStarted = false; for (MapEntry e : maps.values()) if (e.view != null) e.view.onStop(); }); }
    @Override public void onResume() {
        MAIN.post(() -> {
            activityResumed = true;
            for (MapEntry e : maps.values()) if (e.view != null) e.view.onResume();
            updateWatch();
        });
    }
    @Override public void onPause() {
        MAIN.post(() -> {
            activityResumed = false;
            for (MapEntry e : maps.values()) if (e.view != null) e.view.onPause();
            stopWatch(); // no GPS while the game is in the background
        });
    }
    @Override public void onDestroy() { MAIN.post(this::shutdownNow); }

    @Override
    public void onRequestPermissionsResult(int requestCode, String[] permissions, int[] grantResults) {
        if (requestCode != PERMISSION_REQUEST) return;
        MAIN.post(() -> {
            GMFunction cb = permissionCb;
            permissionCb = null;
            int status = permissionStatus();
            if (cb != null) answer(cb, new MapsPermissionResult(status, OK, ""));
            updateWatch();
        });
    }

    // ------------------------------------------------------------------------------------------------------------
    // Version, support, GUI size, shutdown
    // ------------------------------------------------------------------------------------------------------------

    @Override public String maps_get_version() { return "GMMaps " + VERSION + " (MapLibre Native, Android)"; }
    @Override public boolean maps_is_supported() { return true; }
    @Override public String maps_last_error() { return lastError; }

    @Override
    public int maps_set_gui_size(double width, double height) {
        if (!finite(width) || !finite(height) || width < 0 || height < 0)
            return fail(INVALID_ARGUMENT, "maps_set_gui_size: width and height must be >= 0");
        return onUi(FAILED, "maps_set_gui_size", () -> {
            guiW = width; guiH = height;
            relayoutAll();
            return ok();
        });
    }

    @Override
    public void maps_shutdown() { onUi(0, "maps_shutdown", () -> { shutdownNow(); return 0; }); }

    private void shutdownNow() {
        for (MapEntry e : new ArrayList<>(maps.values())) destroyEntry(e);
        maps.clear();
        HashMap<Integer, Job> list = new HashMap<>(jobs);
        jobs.clear();
        for (Job j : list.values()) {
            if (j.future != null) j.future.cancel(true);
            if (j.snapshotter != null) { try { j.snapshotter.cancel(); } catch (Throwable t) { /* gone */ } }
            if (j.snapshot) answer(j.cb, snapshotFailure(j.request, CANCELLED, "maps_shutdown"));
            else answer(j.cb, geocodeFailure(j.request, CANCELLED, "maps_shutdown"));
        }
        if (permissionCb != null) {
            GMFunction cb = permissionCb;
            permissionCb = null;
            answer(cb, new MapsPermissionResult(permissionStatus(), CANCELLED, "maps_shutdown"));
        }
        stopWatch();
        snapshots.clear();
        if (host != null && host.getParent() instanceof ViewGroup) ((ViewGroup) host.getParent()).removeView(host);
        host = null;
    }

    // ------------------------------------------------------------------------------------------------------------
    // Maps
    // ------------------------------------------------------------------------------------------------------------

    private int failCreate(GMFunction cb, int code, String msg) {
        fail(code, msg);
        answer(cb, errorEvent(0, code, msg));
        return code;
    }

    @Override
    public int maps_create(double x, double y, double width, double height, Optional<MapsOptions> options, GMFunction callback) {
        return onUi(FAILED, "maps_create", () -> {
            MapsOptions o = opt(options, null);
            if (!finite(x) || !finite(y) || !finite(width) || !finite(height) || width <= 0 || height <= 0)
                return failCreate(callback, INVALID_ARGUMENT, "maps_create: width and height must be > 0");
            double lat = o != null ? opt(o.latitude(), 0.0) : 0, lon = o != null ? opt(o.longitude(), 0.0) : 0;
            if (!validLat(lat) || !validLon(lon))
                return failCreate(callback, INVALID_ARGUMENT, "maps_create: latitude must be -90..90 and longitude -180..180");
            int type = o != null && has(o.type()) ? o.type().get().value() : (o != null && has(o.style_url()) ? T_CUSTOM : T_STANDARD);
            String styleUrl = o != null ? opt(o.style_url(), "").trim() : "";
            String problem = styleProblem(type, styleUrl, "maps_create");
            if (!problem.isEmpty())
                return failCreate(callback, type == T_SATELLITE || type == T_HYBRID || type == T_CUSTOM ? UNSUPPORTED : INVALID_ARGUMENT, problem);
            if (maps.size() >= MAX_MAPS) return failCreate(callback, LIMIT_REACHED, "maps_create: " + MAX_MAPS + " maps are already open");
            FrameLayout h = host();
            if (h == null || !ensureMapLibre()) return failCreate(callback, NO_VIEW, "maps_create: the game has no activity yet");

            MapEntry e = new MapEntry();
            e.id = nextMap++;
            e.cb = callback;
            e.gx = x; e.gy = y; e.gw = width; e.gh = height;
            e.type = type;
            e.styleUrl = styleUrl;
            e.minZoom = clamp(o != null ? opt(o.min_zoom(), 0.0) : 0, 0, 22);
            e.maxZoom = clamp(o != null ? opt(o.max_zoom(), 22.0) : 22, e.minZoom, 22);
            e.camLat = lat; e.camLon = lon;
            e.camZoom = clamp(o != null ? opt(o.zoom(), 1.0) : 1, e.minZoom, e.maxZoom);
            e.camBearing = wrap360(o != null ? opt(o.bearing(), 0.0) : 0);
            e.camTilt = clamp(o != null ? opt(o.tilt(), 0.0) : 0, 0, 60);
            if (o != null) {
                e.gScroll = opt(o.scroll_gestures(), true);
                e.gZoom = opt(o.zoom_gestures(), true);
                e.gRotate = opt(o.rotate_gestures(), true);
                e.gTilt = opt(o.tilt_gestures(), true);
                e.compass = opt(o.compass(), true);
                e.scaleBar = opt(o.scale_bar(), false);
                e.shown = opt(o.visible(), true);
            }
            maps.put(e.id, e);
            createView(e, h);
            if (o != null && opt(o.user_location(), false) && permissionStatus() == PERM_GRANTED) {
                e.showUser = true;
                updateWatch();
            }
            ok();
            return e.id;
        });
    }

    private void createView(MapEntry e, FrameLayout h) {
        Activity a = activity();
        e.box = new FrameLayout(a);
        e.box.setClipChildren(true);
        e.box.setBackgroundColor(0xFFE8E4DC);
        e.box.setVisibility(e.shown ? View.VISIBLE : View.GONE);
        MapLibreMapOptions mo = MapLibreMapOptions.createFromAttributes(a)
            .textureMode(true) // a TextureView draws in the view tree, above GameMaker's SurfaceView
            .camera(new CameraPosition.Builder().target(new LatLng(e.camLat, e.camLon)).zoom(Math.max(0, e.camZoom - 1))
                    .bearing(e.camBearing).tilt(e.camTilt).build())
            .minZoomPreference(Math.max(0, e.minZoom - 1))
            .maxZoomPreference(Math.max(0, e.maxZoom - 1))
            .maxPitchPreference(60);
        e.view = new MapView(a, mo);
        e.box.addView(e.view, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
        e.overlay = new FrameLayout(a);
        e.overlay.setClipChildren(false);
        e.box.addView(e.overlay, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
        h.addView(e.box);
        layout(e);
        e.view.onCreate((Bundle) null);
        if (activityStarted) e.view.onStart();
        if (activityResumed) e.view.onResume();
        e.view.addOnDidFailLoadingMapListener(msg -> mapError(e, msg));
        e.view.addOnCameraIsChangingListener(() -> placeMarkers(e));
        e.view.addOnCameraDidChangeListener(animated -> placeMarkers(e));
        e.view.getMapAsync(m -> {
            if (e.destroyed) return;
            e.map = m;
            applyGestures(e);
            applyControls(e);
            m.addOnCameraMoveStartedListener(reason -> {
                e.moveGesture = reason == MapLibreMap.OnCameraMoveStartedListener.REASON_API_GESTURE;
                if (e.moving) return;
                e.moving = true;
                send(e, cameraEvent(e, EV_CAMERA_STARTED));
            });
            m.addOnCameraIdleListener(() -> {
                // MapLibre's compass also reports "idle" when its fade-out ends, even in the middle of an animated move,
                // and the real idle at the end is then dropped: during ease() the end comes from its callback instead.
                if (e.easing == null) cameraIdle(e);
            });
            m.addOnMapClickListener(ll -> { onTap(e, ll); return true; });
            m.addOnMapLongClickListener(ll -> {
                PointF p = m.getProjection().toScreenLocation(ll);
                double[] g = guiFromPoint(p, e);
                send(e, event(EV_LONG_PRESS, e.id, ll.getLatitude(), wrapLon(ll.getLongitude()), g[0], g[1], 0, 0, 0, 0, 0, false, 0, 0, ""));
                return true;
            });
            loadStyle(e);
            for (MarkerEntry mk : e.markers.values()) attachMarker(e, mk);
            if (e.showUser) updateUserDot(e);
        });
    }

    private void loadStyle(MapEntry e) {
        if (e.map == null) return;
        e.style = null;
        e.layerIds.clear();
        e.map.setStyle(new Style.Builder().fromUri(styleFor(e.type, e.styleUrl)), style -> {
            if (e.destroyed) return;
            e.style = style;
            style.addSource(new GeoJsonSource(SOURCE));
            boolean first = !e.ready;
            e.ready = true;
            shapesChanged(e, true);
            placeMarkers(e);
            if (first) send(e, simpleEvent(EV_READY, e.id));
        });
    }

    private void mapError(MapEntry e, String msg) {
        long now = System.currentTimeMillis();
        if (now - e.lastErrorAt < 5000) return; // one Error event per 5 s: tiles fail in bursts
        e.lastErrorAt = now;
        String m = msg == null ? "map error" : msg;
        String low = m.toLowerCase(Locale.ROOT);
        int code = low.contains("network") || low.contains("connect") || low.contains("http") || low.contains("resolve") || low.contains("load") ? NETWORK : FAILED;
        send(e, errorEvent(e.id, code, m));
    }

    private double[] cameraOf(MapEntry e) {
        if (e.map == null) return new double[] { e.camLat, e.camLon, e.camZoom, e.camBearing, e.camTilt };
        CameraPosition c = e.map.getCameraPosition();
        return new double[] { c.target.getLatitude(), wrapLon(c.target.getLongitude()), c.zoom + 1, wrap360(c.bearing), c.tilt };
    }

    private void cameraIdle(MapEntry e) {
        placeMarkers(e);
        if (!e.moving) return;
        e.moving = false;
        send(e, cameraEvent(e, EV_CAMERA_IDLE));
    }

    /** Animated move: CameraIdle comes once, when the move ends or something else takes over the camera. */
    private void ease(MapEntry e, CameraUpdate to, int durationMs) {
        MapLibreMap.CancelableCallback end = new MapLibreMap.CancelableCallback() {
            @Override public void onFinish() { done(); }
            @Override public void onCancel() { done(); }
            private void done() {
                if (e.easing != this) return; // a newer ease() took over: that one reports the end
                e.easing = null;
                if (!e.destroyed) cameraIdle(e);
            }
        };
        e.easing = end;
        e.map.easeCamera(to, durationMs, end);
    }

    private MapsEvent cameraEvent(MapEntry e, int type) {
        double[] c = cameraOf(e);
        return event(type, e.id, c[0], c[1], 0, 0, 0, 0, c[2], c[3], c[4], e.moveGesture, 0, 0, "");
    }

    private void onTap(MapEntry e, LatLng ll) {
        PointF p = e.map.getProjection().toScreenLocation(ll);
        double[] g = guiFromPoint(p, e);
        int hit = shapeAt(e, p);
        send(e, event(hit > 0 ? EV_SHAPE_TAP : EV_TAP, e.id, ll.getLatitude(), wrapLon(ll.getLongitude()), g[0], g[1], 0, hit, 0, 0, 0, false, 0, 0, ""));
    }

    private void applyGestures(MapEntry e) {
        if (e.map == null) return;
        UiSettings u = e.map.getUiSettings();
        u.setScrollGesturesEnabled(e.gScroll);
        u.setZoomGesturesEnabled(e.gZoom);
        u.setDoubleTapGesturesEnabled(e.gZoom);
        u.setQuickZoomGesturesEnabled(e.gZoom);
        u.setRotateGesturesEnabled(e.gRotate);
        u.setTiltGesturesEnabled(e.gTilt);
    }

    private void applyControls(MapEntry e) {
        if (e.map == null) return;
        UiSettings u = e.map.getUiSettings();
        u.setCompassEnabled(e.compass);
        u.setLogoEnabled(false);       // the attribution "i" stays: the map data needs it
        u.setAttributionEnabled(true);
        // MapLibre Native for Android has no scale bar widget: scale_bar is accepted and not drawn (see the docs)
    }

    private void destroyEntry(MapEntry e) {
        e.destroyed = true;
        if (e.view != null) {
            try { e.view.onPause(); e.view.onStop(); e.view.onDestroy(); } catch (Throwable t) { /* already gone */ }
        }
        if (e.box != null && e.box.getParent() instanceof ViewGroup) ((ViewGroup) e.box.getParent()).removeView(e.box);
        e.view = null; e.map = null; e.style = null; e.box = null; e.overlay = null;
        if (e.cb != null) { e.cb.release(); e.cb = null; }
        maps.remove(e.id);
        updateWatch();
    }

    @Override
    public int maps_destroy(int map) {
        return onUi(FAILED, "maps_destroy", () -> {
            MapEntry e = findMap(map, "maps_destroy");
            if (e == null) return INVALID_HANDLE;
            destroyEntry(e);
            return ok();
        });
    }

    @Override public boolean maps_is_valid(int map) { return onUi(false, "maps_is_valid", () -> maps.containsKey(map)); }

    @Override
    public int maps_set_rect(int map, double x, double y, double width, double height) {
        if (!finite(x) || !finite(y) || !finite(width) || !finite(height) || width <= 0 || height <= 0)
            return fail(INVALID_ARGUMENT, "maps_set_rect: width and height must be > 0");
        return onUi(FAILED, "maps_set_rect", () -> {
            MapEntry e = findMap(map, "maps_set_rect");
            if (e == null) return INVALID_HANDLE;
            e.gx = x; e.gy = y; e.gw = width; e.gh = height;
            layout(e);
            return ok();
        });
    }

    @Override
    public int maps_set_visible(int map, boolean visible) {
        return onUi(FAILED, "maps_set_visible", () -> {
            MapEntry e = findMap(map, "maps_set_visible");
            if (e == null) return INVALID_HANDLE;
            e.shown = visible;
            if (e.box != null) e.box.setVisibility(visible ? View.VISIBLE : View.GONE);
            return ok();
        });
    }

    @Override public boolean maps_is_ready(int map) { return onUi(false, "maps_is_ready", () -> { MapEntry e = maps.get(map); return e != null && e.ready; }); }

    @Override
    public int maps_set_camera(int map, MapsCamera camera, int duration_ms) {
        return onUi(FAILED, "maps_set_camera", () -> {
            MapEntry e = findMap(map, "maps_set_camera");
            if (e == null) return INVALID_HANDLE;
            double[] cur = cameraOf(e);
            double lat = opt(camera.latitude(), cur[0]), lon = opt(camera.longitude(), cur[1]);
            double zoom = opt(camera.zoom(), cur[2]), bearing = opt(camera.bearing(), cur[3]), tilt = opt(camera.tilt(), cur[4]);
            if (!validLat(lat) || !validLon(lon)) return fail(INVALID_ARGUMENT, "maps_set_camera: latitude must be -90..90 and longitude -180..180");
            if (!finite(zoom) || !finite(bearing) || !finite(tilt)) return fail(INVALID_ARGUMENT, "maps_set_camera: zoom, bearing and tilt must be numbers");
            zoom = clamp(zoom, e.minZoom, e.maxZoom);
            tilt = clamp(tilt, 0, 60);
            bearing = wrap360(bearing);
            if (e.map == null) {
                e.camLat = lat; e.camLon = lon; e.camZoom = zoom; e.camBearing = bearing; e.camTilt = tilt;
                return ok();
            }
            CameraPosition p = new CameraPosition.Builder().target(new LatLng(lat, lon)).zoom(Math.max(0, zoom - 1)).bearing(bearing).tilt(tilt).build();
            if (duration_ms > 0) ease(e, CameraUpdateFactory.newCameraPosition(p), duration_ms);
            else e.map.moveCamera(CameraUpdateFactory.newCameraPosition(p));
            return ok();
        });
    }

    @Override
    public Optional<MapsCamera> maps_get_camera(int map) {
        return onUi(Optional.<MapsCamera>empty(), "maps_get_camera", () -> {
            MapEntry e = findMap(map, "maps_get_camera");
            if (e == null) return Optional.<MapsCamera>empty();
            double[] c = cameraOf(e);
            ok();
            return Optional.of(new MapsCamera(Optional.of(c[0]), Optional.of(c[1]), Optional.of(c[2]), Optional.of(c[3]), Optional.of(c[4])));
        });
    }

    @Override
    public int maps_fit_bounds(int map, double south, double west, double north, double east, double padding, int duration_ms) {
        if (!validLat(south) || !validLat(north) || !validLon(west) || !validLon(east) || south > north || !finite(padding) || padding < 0)
            return fail(INVALID_ARGUMENT, "maps_fit_bounds: needs south <= north, valid longitudes and padding >= 0");
        return onUi(FAILED, "maps_fit_bounds", () -> {
            MapEntry e = findMap(map, "maps_fit_bounds");
            if (e == null) return INVALID_HANDLE;
            double eastX = east < west ? east + 360 : east; // crosses the 180th meridian
            float sx = scaleX(), sy = scaleY();
            if (e.map == null || e.view == null || e.view.getWidth() <= 0) {
                // Before the map exists: centre on the box and pick the zoom that fits it (dp, as the map counts them)
                double w = Math.max(1, e.gw * sx - 2 * padding * sx) / density(), hh = Math.max(1, e.gh * sy - 2 * padding * sy) / density();
                double dx = (eastX - west) / 360, dy = Math.abs(mercY(clamp(north, -85, 85)) - mercY(clamp(south, -85, 85)));
                double z = Math.min(log2(w / 512 / Math.max(dx, 1e-9)), log2(hh / 512 / Math.max(dy, 1e-9))) + 1;
                e.camLat = (south + north) / 2; e.camLon = wrapLon((west + eastX) / 2);
                e.camZoom = clamp(z, e.minZoom, e.maxZoom);
                return ok();
            }
            int px = Math.round((float) padding * sx), py = Math.round((float) padding * sy);
            if (2 * px >= e.view.getWidth() || 2 * py >= e.view.getHeight())
                return fail(INVALID_ARGUMENT, "maps_fit_bounds: the padding leaves no room for the box");
            LatLngBounds b = LatLngBounds.from(north, eastX > 180 ? eastX - 360 : eastX, south, west);
            CameraPosition now = e.map.getCameraPosition();
            CameraPosition c = e.map.getCameraForLatLngBounds(b, new int[] { px, py, px, py }, now.bearing, now.tilt);
            if (c == null) return fail(FAILED, "maps_fit_bounds: no camera fits the box");
            CameraPosition target = new CameraPosition.Builder(c).zoom(clamp(c.zoom, Math.max(0, e.minZoom - 1), Math.max(0, e.maxZoom - 1))).build();
            if (duration_ms > 0) ease(e, CameraUpdateFactory.newCameraPosition(target), duration_ms);
            else e.map.moveCamera(CameraUpdateFactory.newCameraPosition(target));
            return ok();
        });
    }
    private static double mercY(double lat) { double s = Math.sin(lat * Math.PI / 180); return Math.log((1 + s) / (1 - s)) / (4 * Math.PI); }
    private static double log2(double v) { return Math.log(v) / Math.log(2); }

    @Override
    public int maps_set_zoom_limits(int map, double min_zoom, double max_zoom) {
        if (!finite(min_zoom) || !finite(max_zoom) || min_zoom < 0 || max_zoom > 22 || min_zoom > max_zoom)
            return fail(INVALID_ARGUMENT, "maps_set_zoom_limits: needs 0 <= min_zoom <= max_zoom <= 22");
        return onUi(FAILED, "maps_set_zoom_limits", () -> {
            MapEntry e = findMap(map, "maps_set_zoom_limits");
            if (e == null) return INVALID_HANDLE;
            e.minZoom = min_zoom; e.maxZoom = max_zoom;
            e.camZoom = clamp(e.camZoom, min_zoom, max_zoom);
            if (e.map != null) {
                e.map.setMinZoomPreference(Math.max(0, min_zoom - 1));
                e.map.setMaxZoomPreference(Math.max(0, max_zoom - 1));
            }
            return ok();
        });
    }

    private int setStyle(MapEntry e, int type, String url, String fn) {
        String problem = styleProblem(type, url, fn);
        if (!problem.isEmpty()) return fail(type == T_SATELLITE || type == T_HYBRID ? UNSUPPORTED : INVALID_ARGUMENT, problem);
        e.type = type;
        if (type == T_CUSTOM) e.styleUrl = url;
        loadStyle(e);
        return ok();
    }

    @Override
    public int maps_set_type(int map, MapsType type) {
        return onUi(FAILED, "maps_set_type", () -> {
            MapEntry e = findMap(map, "maps_set_type");
            if (e == null) return INVALID_HANDLE;
            if (type == null) return fail(INVALID_ARGUMENT, "maps_set_type: unknown MapsType");
            return setStyle(e, type.value(), e.styleUrl, "maps_set_type");
        });
    }

    @Override
    public int maps_set_style_url(int map, String url) {
        return onUi(FAILED, "maps_set_style_url", () -> {
            MapEntry e = findMap(map, "maps_set_style_url");
            if (e == null) return INVALID_HANDLE;
            String u = url == null ? "" : url.trim();
            if (u.isEmpty()) return fail(INVALID_ARGUMENT, "maps_set_style_url: empty url");
            return setStyle(e, T_CUSTOM, u, "maps_set_style_url");
        });
    }

    @Override
    public int maps_set_gestures(int map, boolean scroll, boolean zoom, boolean rotate, boolean tilt) {
        return onUi(FAILED, "maps_set_gestures", () -> {
            MapEntry e = findMap(map, "maps_set_gestures");
            if (e == null) return INVALID_HANDLE;
            e.gScroll = scroll; e.gZoom = zoom; e.gRotate = rotate; e.gTilt = tilt;
            applyGestures(e);
            return ok();
        });
    }

    @Override
    public int maps_set_controls(int map, boolean compass, boolean scale_bar) {
        return onUi(FAILED, "maps_set_controls", () -> {
            MapEntry e = findMap(map, "maps_set_controls");
            if (e == null) return INVALID_HANDLE;
            e.compass = compass; e.scaleBar = scale_bar;
            applyControls(e);
            return ok();
        });
    }

    @Override
    public int maps_set_user_location(int map, boolean show, boolean follow) {
        return onUi(FAILED, "maps_set_user_location", () -> {
            MapEntry e = findMap(map, "maps_set_user_location");
            if (e == null) return INVALID_HANDLE;
            if (!show) {
                e.showUser = false; e.follow = false;
                removeUserDot(e);
                updateWatch();
                return ok();
            }
            if (permissionStatus() != PERM_GRANTED)
                return fail(PERMISSION_DENIED, "maps_set_user_location: no location permission (maps_location_permission_request)");
            e.showUser = true;
            e.follow = follow;
            updateWatch();
            if (lastFix != null) updateUserDot(e);
            return ok();
        });
    }

    @Override
    public MapsPoint maps_gui_to_world(int map, double x, double y) {
        return onUi(pointFailure(FAILED), "maps_gui_to_world", () -> {
            MapEntry e = findMap(map, "maps_gui_to_world");
            if (e == null) return pointFailure(INVALID_HANDLE);
            if (!finite(x) || !finite(y)) return pointFailure(fail(INVALID_ARGUMENT, "maps_gui_to_world: x and y must be numbers"));
            if (e.map == null || e.view == null) return pointFailure(fail(FAILED, "maps_gui_to_world: the map is still loading (wait for the Ready event)"));
            float px = (float) ((x - e.gx) * scaleX()), py = (float) ((y - e.gy) * scaleY());
            LatLng ll = e.map.getProjection().fromScreenLocation(new PointF(px, py));
            ok();
            return new MapsPoint(OK, ll.getLatitude(), wrapLon(ll.getLongitude()), x, y,
                                 px >= 0 && py >= 0 && px <= e.view.getWidth() && py <= e.view.getHeight());
        });
    }

    @Override
    public MapsPoint maps_world_to_gui(int map, double latitude, double longitude) {
        return onUi(pointFailure(FAILED), "maps_world_to_gui", () -> {
            MapEntry e = findMap(map, "maps_world_to_gui");
            if (e == null) return pointFailure(INVALID_HANDLE);
            if (!validLat(latitude) || !validLon(longitude))
                return pointFailure(fail(INVALID_ARGUMENT, "maps_world_to_gui: latitude must be -90..90 and longitude -180..180"));
            if (e.map == null || e.view == null) return pointFailure(fail(FAILED, "maps_world_to_gui: the map is still loading (wait for the Ready event)"));
            PointF q = e.map.getProjection().toScreenLocation(new LatLng(latitude, longitude));
            double[] g = guiFromPoint(q, e);
            ok();
            return new MapsPoint(OK, latitude, longitude, g[0], g[1], q.x >= 0 && q.y >= 0 && q.x <= e.view.getWidth() && q.y <= e.view.getHeight());
        });
    }

    // ------------------------------------------------------------------------------------------------------------
    // Markers: views over the map, placed on every camera change
    // ------------------------------------------------------------------------------------------------------------

    private MarkerEntry findMarker(MapEntry e, int id, String fn) {
        MarkerEntry m = e.markers.get(id);
        if (m == null) fail(INVALID_HANDLE, fn + ": no marker " + id + " on map " + e.id);
        return m;
    }

    private static String applyMarkerFields(MarkerEntry m, MapsMarker o) {
        if (has(o.latitude()) || has(o.longitude())) {
            double lat = opt(o.latitude(), m.lat), lon = opt(o.longitude(), m.lon);
            if (!validLat(lat) || !validLon(lon)) return "latitude must be -90..90 and longitude -180..180";
            m.lat = lat; m.lon = lon;
        }
        if (has(o.title())) m.title = o.title().get();
        if (has(o.color())) m.color = o.color().get();
        if (has(o.alpha())) m.alpha = clamp(o.alpha().get(), 0, 1);
        if (has(o.rotation())) m.rotation = o.rotation().get();
        if (has(o.flat())) m.flat = o.flat().get();
        if (has(o.anchor_x())) m.anchorX = clamp(o.anchor_x().get(), 0, 1);
        if (has(o.anchor_y())) m.anchorY = clamp(o.anchor_y().get(), 0, 1);
        if (has(o.z_index())) m.zIndex = o.z_index().get();
        if (has(o.visible())) m.shown = o.visible().get();
        return "";
    }

    // The default pin: 27 x 39 dp, its tip at the bottom centre
    private Bitmap pinBitmap(double color) {
        float d = density();
        int w = Math.round(27 * d), h = Math.round(39 * d);
        Bitmap b = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888);
        Canvas c = new Canvas(b);
        Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        float r = 12.5f * d, cx = w / 2f, cy = r + 1 * d;
        Path path = new Path();
        path.moveTo(cx, h - 0.5f * d);
        path.cubicTo(cx - 3 * d, h - 10 * d, cx - r, cy + r * 0.75f, cx - r, cy);
        path.arcTo(new RectF(cx - r, cy - r, cx + r, cy + r), 180, 180);
        path.cubicTo(cx + r, cy + r * 0.75f, cx + 3 * d, h - 10 * d, cx, h - 0.5f * d);
        path.close();
        p.setColor(argb(color, 1));
        p.setStyle(Paint.Style.FILL);
        c.drawPath(path, p);
        p.setColor(0x40000000);
        p.setStyle(Paint.Style.STROKE);
        p.setStrokeWidth(1 * d);
        c.drawPath(path, p);
        p.setStyle(Paint.Style.FILL);
        p.setColor(Color.WHITE);
        c.drawCircle(cx, cy, 4.5f * d, p);
        return b;
    }

    private void attachMarker(MapEntry e, MarkerEntry m) {
        if (e.overlay == null) return;
        if (m.body != null) { styleMarker(e, m); return; }
        Activity a = activity();
        m.body = new ImageView(a);
        m.body.setScaleType(ImageView.ScaleType.FIT_XY);
        m.body.setOnClickListener(v -> {
            double[] g = new double[] { 0, 0 };
            if (e.map != null) g = guiFromPoint(e.map.getProjection().toScreenLocation(new LatLng(m.lat, m.lon)), e);
            send(e, event(EV_MARKER_TAP, e.id, m.lat, m.lon, g[0], g[1], m.id, 0, 0, 0, 0, false, 0, 0, ""));
        });
        m.label = new TextView(a);
        m.label.setTextSize(TypedValue.COMPLEX_UNIT_SP, 12);
        m.label.setTextColor(0xFF202020);
        m.label.setShadowLayer(3f, 0, 0, Color.WHITE);
        m.label.setTypeface(m.label.getTypeface(), android.graphics.Typeface.BOLD);
        m.label.setClickable(false);
        e.overlay.addView(m.body, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT));
        e.overlay.addView(m.label, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT));
        styleMarker(e, m);
    }

    private void styleMarker(MapEntry e, MarkerEntry m) {
        if (m.body == null) return;
        int w, h;
        if (m.image != null) {
            w = Math.max(1, Math.round((float) (m.image.getWidth() / m.imageScale) * scaleX()));
            h = Math.max(1, Math.round((float) (m.image.getHeight() / m.imageScale) * scaleY()));
            m.body.setImageBitmap(m.image);
        } else {
            Bitmap pin = pinBitmap(m.color);
            w = pin.getWidth(); h = pin.getHeight();
            m.body.setImageBitmap(pin);
        }
        ViewGroup.LayoutParams lp = m.body.getLayoutParams();
        lp.width = w; lp.height = h;
        m.body.setLayoutParams(lp);
        m.body.setAlpha((float) m.alpha);
        m.body.setPivotX((float) (m.anchorX * w));
        m.body.setPivotY((float) (m.anchorY * h));
        m.body.setZ((float) m.zIndex);
        m.body.setContentDescription(m.title);
        m.label.setText(m.title);
        m.label.setAlpha((float) m.alpha);
        m.label.setZ((float) m.zIndex);
        m.body.setVisibility(m.shown ? View.VISIBLE : View.GONE);
        m.label.setVisibility(m.shown && !m.title.isEmpty() ? View.VISIBLE : View.GONE);
        placeMarker(e, m);
        // The label's width is known after layout: place it again then
        m.label.post(() -> placeMarker(e, m));
    }

    private void placeMarker(MapEntry e, MarkerEntry m) {
        if (m.body == null || m.label == null || e.map == null) return;
        PointF p = e.map.getProjection().toScreenLocation(new LatLng(m.lat, m.lon));
        ViewGroup.LayoutParams lp = m.body.getLayoutParams();
        float w = lp.width, h = lp.height;
        m.body.setX(p.x - (float) m.anchorX * w);
        m.body.setY(p.y - (float) m.anchorY * h);
        double bearing = e.map.getCameraPosition().bearing;
        m.body.setRotation((float) (m.flat ? m.rotation - bearing : m.rotation));
        if (m.label.getVisibility() == View.VISIBLE) {
            float lw = m.label.getWidth() > 0 ? m.label.getWidth() : m.label.getPaint().measureText(m.title);
            m.label.setX(p.x - lw / 2f);
            m.label.setY(p.y - (float) m.anchorY * h + h);
        }
    }

    private void placeMarkers(MapEntry e) {
        if (e.map == null || e.destroyed) return;
        for (MarkerEntry m : e.markers.values()) placeMarker(e, m);
        if (e.userDot != null && lastFix != null) {
            PointF p = e.map.getProjection().toScreenLocation(new LatLng(lastFix[0], lastFix[1]));
            e.userDot.setX(p.x - e.userDot.getLayoutParams().width / 2f);
            e.userDot.setY(p.y - e.userDot.getLayoutParams().height / 2f);
        }
    }

    private void removeMarkerView(MarkerEntry m) {
        if (m.body != null && m.body.getParent() instanceof ViewGroup) ((ViewGroup) m.body.getParent()).removeView(m.body);
        if (m.label != null && m.label.getParent() instanceof ViewGroup) ((ViewGroup) m.label.getParent()).removeView(m.label);
        m.body = null; m.label = null;
    }

    @Override
    public int maps_marker_add(int map, MapsMarker marker) {
        return onUi(FAILED, "maps_marker_add", () -> {
            MapEntry e = findMap(map, "maps_marker_add");
            if (e == null) return INVALID_HANDLE;
            if (!has(marker.latitude()) || !has(marker.longitude()))
                return fail(INVALID_ARGUMENT, "maps_marker_add: latitude and longitude are required");
            MarkerEntry m = new MarkerEntry();
            String err = applyMarkerFields(m, marker);
            if (!err.isEmpty()) return fail(INVALID_ARGUMENT, "maps_marker_add: " + err);
            m.id = e.nextId++;
            e.markers.put(m.id, m);
            if (e.map != null) attachMarker(e, m);
            ok();
            return m.id;
        });
    }

    @Override
    public int maps_marker_update(int map, int marker, MapsMarker changes) {
        return onUi(FAILED, "maps_marker_update", () -> {
            MapEntry e = findMap(map, "maps_marker_update");
            if (e == null) return INVALID_HANDLE;
            MarkerEntry m = findMarker(e, marker, "maps_marker_update");
            if (m == null) return INVALID_HANDLE;
            String err = applyMarkerFields(m, changes);
            if (!err.isEmpty()) return fail(INVALID_ARGUMENT, "maps_marker_update: " + err);
            styleMarker(e, m);
            return ok();
        });
    }

    @Override
    public int maps_marker_set_position(int map, int marker, double latitude, double longitude) {
        if (!validLat(latitude) || !validLon(longitude))
            return fail(INVALID_ARGUMENT, "maps_marker_set_position: latitude must be -90..90 and longitude -180..180");
        return onUi(FAILED, "maps_marker_set_position", () -> {
            MapEntry e = findMap(map, "maps_marker_set_position");
            if (e == null) return INVALID_HANDLE;
            MarkerEntry m = findMarker(e, marker, "maps_marker_set_position");
            if (m == null) return INVALID_HANDLE;
            m.lat = latitude; m.lon = longitude;
            placeMarker(e, m);
            return ok();
        });
    }

    @Override
    public int maps_marker_set_image(int map, int marker, ByteBuffer buffer, int offset, int width, int height, double scale) {
        if (width <= 0 || height <= 0 || width > MAX_MARKER_SIDE || height > MAX_MARKER_SIDE || offset < 0 || !(scale > 0) || !finite(scale))
            return fail(INVALID_ARGUMENT, "maps_marker_set_image: needs 1..1024 pixels per side, offset >= 0 and scale > 0");
        long need = (long) width * height * 4;
        if (buffer == null || offset + need > buffer.capacity())
            return fail(INVALID_ARGUMENT, "maps_marker_set_image: the buffer holds fewer than width * height * 4 bytes after offset");
        // Copy the pixels now, on this thread: the GameMaker buffer may change after this call returns
        int[] px = new int[width * height];
        for (int i = 0; i < px.length; i++) {
            int o = offset + i * 4;
            int r = buffer.get(o) & 255, g = buffer.get(o + 1) & 255, b = buffer.get(o + 2) & 255, a = buffer.get(o + 3) & 255;
            px[i] = (a << 24) | (r << 16) | (g << 8) | b;
        }
        return onUi(FAILED, "maps_marker_set_image", () -> {
            MapEntry e = findMap(map, "maps_marker_set_image");
            if (e == null) return INVALID_HANDLE;
            MarkerEntry m = findMarker(e, marker, "maps_marker_set_image");
            if (m == null) return INVALID_HANDLE;
            Bitmap bmp = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888);
            bmp.setPixels(px, 0, width, 0, 0, width, height);
            m.image = bmp;
            m.imageScale = scale;
            styleMarker(e, m);
            return ok();
        });
    }

    @Override
    public int maps_marker_clear_image(int map, int marker) {
        return onUi(FAILED, "maps_marker_clear_image", () -> {
            MapEntry e = findMap(map, "maps_marker_clear_image");
            if (e == null) return INVALID_HANDLE;
            MarkerEntry m = findMarker(e, marker, "maps_marker_clear_image");
            if (m == null) return INVALID_HANDLE;
            if (m.image != null) { m.image = null; styleMarker(e, m); }
            return ok();
        });
    }

    @Override
    public int maps_marker_remove(int map, int marker) {
        return onUi(FAILED, "maps_marker_remove", () -> {
            MapEntry e = findMap(map, "maps_marker_remove");
            if (e == null) return INVALID_HANDLE;
            MarkerEntry m = findMarker(e, marker, "maps_marker_remove");
            if (m == null) return INVALID_HANDLE;
            removeMarkerView(m);
            e.markers.remove(m.id);
            return ok();
        });
    }

    // ------------------------------------------------------------------------------------------------------------
    // Shapes: one GeoJSON source, a fill and a line layer per shape (in z order)
    // ------------------------------------------------------------------------------------------------------------

    private static List<Point> circleRing(double lat, double lon, double radius) {
        List<Point> ring = new ArrayList<>();
        int n = 72;
        double d = radius / EARTH_RADIUS, la = Math.toRadians(lat), lo = Math.toRadians(lon);
        for (int i = 0; i <= n; i++) {
            double b = (double) (i % n) / n * 2 * Math.PI;
            double lat2 = Math.asin(Math.sin(la) * Math.cos(d) + Math.cos(la) * Math.sin(d) * Math.cos(b));
            double lon2 = lo + Math.atan2(Math.sin(b) * Math.sin(d) * Math.cos(la), Math.cos(d) - Math.sin(la) * Math.sin(lat2));
            ring.add(Point.fromLngLat(Math.toDegrees(lon2), Math.toDegrees(lat2)));
        }
        return ring;
    }

    private Feature shapeFeature(ShapeEntry s) {
        Feature f;
        if (s.kind == 0) {
            List<Point> line = new ArrayList<>();
            for (int i = 0; i < s.pts.length; i += 2) line.add(Point.fromLngLat(s.pts[i + 1], s.pts[i]));
            f = Feature.fromGeometry(LineString.fromLngLats(line));
        } else {
            List<Point> ring;
            if (s.kind == 1) {
                ring = new ArrayList<>();
                for (int i = 0; i < s.pts.length; i += 2) ring.add(Point.fromLngLat(s.pts[i + 1], s.pts[i]));
                ring.add(ring.get(0));
            } else ring = circleRing(s.lat, s.lon, s.radius);
            f = Feature.fromGeometry(Polygon.fromLngLats(Collections.singletonList(ring)));
        }
        f.addNumberProperty("sid", s.id);
        f.addStringProperty("sc", rgb(s.strokeColor));
        f.addNumberProperty("sa", s.strokeAlpha);
        f.addNumberProperty("sw", s.strokeWidth * scaleX() / density()); // GUI units -> dp
        f.addStringProperty("fc", rgb(s.fillColor));
        f.addNumberProperty("fa", s.fillAlpha);
        return f;
    }

    private List<ShapeEntry> sortedShapes(MapEntry e) {
        List<ShapeEntry> list = new ArrayList<>(e.shapes.values());
        list.sort((a, b) -> a.zIndex != b.zIndex ? Double.compare(a.zIndex, b.zIndex) : Integer.compare(a.id, b.id));
        return list;
    }

    private void flushShapes(MapEntry e) {
        Style st = e.style;
        if (st == null || !e.ready || (!e.shapesDirty && !e.layersDirty)) return;
        GeoJsonSource src = st.getSourceAs(SOURCE);
        if (src == null) return;
        List<ShapeEntry> list = sortedShapes(e);
        if (e.layersDirty) {
            for (String id : e.layerIds) st.removeLayer(id);
            e.layerIds.clear();
            for (ShapeEntry s : list) {
                if (!s.shown) continue;
                Expression filter = Expression.eq(Expression.get("sid"), Expression.literal(s.id));
                if (s.kind != 0) {
                    String fid = "gmmaps-" + s.id + "-fill";
                    st.addLayer(new FillLayer(fid, SOURCE).withFilter(filter).withProperties(
                        PropertyFactory.fillColor(Expression.toColor(Expression.get("fc"))),
                        PropertyFactory.fillOpacity(Expression.get("fa"))));
                    e.layerIds.add(fid);
                }
                String lid = "gmmaps-" + s.id + "-line";
                st.addLayer(new LineLayer(lid, SOURCE).withFilter(filter).withProperties(
                    PropertyFactory.lineJoin(Property.LINE_JOIN_ROUND),
                    PropertyFactory.lineCap(Property.LINE_CAP_ROUND),
                    PropertyFactory.lineColor(Expression.toColor(Expression.get("sc"))),
                    PropertyFactory.lineOpacity(Expression.get("sa")),
                    PropertyFactory.lineWidth(Expression.get("sw"))));
                e.layerIds.add(lid);
            }
            e.layersDirty = false;
        }
        List<Feature> feats = new ArrayList<>();
        for (ShapeEntry s : list) if (s.shown) feats.add(shapeFeature(s));
        src.setGeoJson(FeatureCollection.fromFeatures(feats));
        e.shapesDirty = false;
    }

    private void shapesChanged(MapEntry e, boolean layers) {
        if (layers) e.layersDirty = true;
        e.shapesDirty = true;
        flushShapes(e);
    }

    // The top shape under a point (lines get a few pixels of slack), or 0
    private int shapeAt(MapEntry e, PointF p) {
        if (e.map == null || e.layerIds.isEmpty()) return 0;
        List<String> lines = new ArrayList<>(), fills = new ArrayList<>();
        for (String id : e.layerIds) (id.endsWith("-fill") ? fills : lines).add(id);
        List<Feature> hits = new ArrayList<>();
        float pad = 4 * density();
        if (!lines.isEmpty()) hits.addAll(e.map.queryRenderedFeatures(new RectF(p.x - pad, p.y - pad, p.x + pad, p.y + pad), lines.toArray(new String[0])));
        if (!fills.isEmpty()) hits.addAll(e.map.queryRenderedFeatures(p, fills.toArray(new String[0])));
        ShapeEntry best = null;
        for (Feature f : hits) {
            if (!f.hasProperty("sid")) continue;
            ShapeEntry s = e.shapes.get(f.getNumberProperty("sid").intValue());
            if (s == null) continue;
            if (best == null || s.zIndex > best.zIndex || (s.zIndex == best.zIndex && s.id > best.id)) best = s;
        }
        return best != null ? best.id : 0;
    }

    private ShapeEntry findShape(MapEntry e, int id, String fn) {
        ShapeEntry s = e.shapes.get(id);
        if (s == null) fail(INVALID_HANDLE, fn + ": no shape " + id + " on map " + e.id);
        return s;
    }

    private static boolean readStyleInto(ShapeEntry s, MapsShapeStyle st) {
        boolean zOrShown = false;
        if (has(st.stroke_color())) s.strokeColor = st.stroke_color().get();
        if (has(st.stroke_alpha())) s.strokeAlpha = clamp(st.stroke_alpha().get(), 0, 1);
        if (has(st.stroke_width())) s.strokeWidth = Math.max(0, st.stroke_width().get());
        if (has(st.fill_color())) s.fillColor = st.fill_color().get();
        if (has(st.fill_alpha())) s.fillAlpha = clamp(st.fill_alpha().get(), 0, 1);
        if (has(st.z_index()) && st.z_index().get() != s.zIndex) { s.zIndex = st.z_index().get(); zOrShown = true; }
        if (has(st.visible()) && st.visible().get() != s.shown) { s.shown = st.visible().get(); zOrShown = true; }
        return zOrShown;
    }

    private static double[] readPoints(List<Double> p, int minPoints, String fn) {
        if (p == null || p.size() % 2 != 0 || p.size() / 2 < minPoints) {
            fail(INVALID_ARGUMENT, fn + ": points must be [lat, lon, lat, lon, ...] with at least " + minPoints + " points");
            return null;
        }
        double[] out = new double[p.size()];
        for (int i = 0; i < p.size(); i += 2) {
            double lat = p.get(i) == null ? Double.NaN : p.get(i), lon = p.get(i + 1) == null ? Double.NaN : p.get(i + 1);
            if (!validLat(lat) || !validLon(lon)) {
                fail(INVALID_ARGUMENT, fn + ": point " + (i / 2) + " is not a valid latitude / longitude");
                return null;
            }
            out[i] = lat; out[i + 1] = lon;
        }
        return out;
    }

    private int addShape(MapEntry e, ShapeEntry s, Optional<MapsShapeStyle> style) {
        if (has(style)) readStyleInto(s, style.get());
        e.shapes.put(s.id, s);
        shapesChanged(e, true);
        ok();
        return s.id;
    }

    private int addPointsShape(int map, List<Double> points, Optional<MapsShapeStyle> style, int kind, int minPoints, String fn) {
        double[] pts = readPoints(points, minPoints, fn);
        if (pts == null) return INVALID_ARGUMENT;
        return onUi(FAILED, fn, () -> {
            MapEntry e = findMap(map, fn);
            if (e == null) return INVALID_HANDLE;
            ShapeEntry s = new ShapeEntry();
            s.id = e.nextId++;
            s.kind = kind;
            s.pts = pts;
            return addShape(e, s, style);
        });
    }

    @Override public int maps_polyline_add(int map, List<Double> points, Optional<MapsShapeStyle> style) { return addPointsShape(map, points, style, 0, 2, "maps_polyline_add"); }
    @Override public int maps_polygon_add(int map, List<Double> points, Optional<MapsShapeStyle> style) { return addPointsShape(map, points, style, 1, 3, "maps_polygon_add"); }

    @Override
    public int maps_circle_add(int map, double latitude, double longitude, double radius, Optional<MapsShapeStyle> style) {
        if (!validLat(latitude) || !validLon(longitude) || !finite(radius) || radius <= 0)
            return fail(INVALID_ARGUMENT, "maps_circle_add: needs a valid latitude / longitude and radius > 0");
        return onUi(FAILED, "maps_circle_add", () -> {
            MapEntry e = findMap(map, "maps_circle_add");
            if (e == null) return INVALID_HANDLE;
            ShapeEntry s = new ShapeEntry();
            s.id = e.nextId++;
            s.kind = 2;
            s.lat = latitude; s.lon = longitude; s.radius = radius;
            return addShape(e, s, style);
        });
    }

    @Override
    public int maps_shape_set_points(int map, int shape, List<Double> points) {
        return onUi(FAILED, "maps_shape_set_points", () -> {
            MapEntry e = findMap(map, "maps_shape_set_points");
            if (e == null) return INVALID_HANDLE;
            ShapeEntry s = findShape(e, shape, "maps_shape_set_points");
            if (s == null) return INVALID_HANDLE;
            if (s.kind == 2) return fail(INVALID_ARGUMENT, "maps_shape_set_points: shape is a circle (use maps_circle_set)");
            double[] pts = readPoints(points, s.kind == 1 ? 3 : 2, "maps_shape_set_points");
            if (pts == null) return INVALID_ARGUMENT;
            s.pts = pts;
            shapesChanged(e, false);
            return ok();
        });
    }

    @Override
    public int maps_circle_set(int map, int shape, double latitude, double longitude, double radius) {
        if (!validLat(latitude) || !validLon(longitude) || !finite(radius) || radius <= 0)
            return fail(INVALID_ARGUMENT, "maps_circle_set: needs a valid latitude / longitude and radius > 0");
        return onUi(FAILED, "maps_circle_set", () -> {
            MapEntry e = findMap(map, "maps_circle_set");
            if (e == null) return INVALID_HANDLE;
            ShapeEntry s = findShape(e, shape, "maps_circle_set");
            if (s == null) return INVALID_HANDLE;
            if (s.kind != 2) return fail(INVALID_ARGUMENT, "maps_circle_set: shape is not a circle");
            s.lat = latitude; s.lon = longitude; s.radius = radius;
            shapesChanged(e, false);
            return ok();
        });
    }

    @Override
    public int maps_shape_set_style(int map, int shape, MapsShapeStyle style) {
        return onUi(FAILED, "maps_shape_set_style", () -> {
            MapEntry e = findMap(map, "maps_shape_set_style");
            if (e == null) return INVALID_HANDLE;
            ShapeEntry s = findShape(e, shape, "maps_shape_set_style");
            if (s == null) return INVALID_HANDLE;
            shapesChanged(e, readStyleInto(s, style));
            return ok();
        });
    }

    @Override
    public int maps_shape_remove(int map, int shape) {
        return onUi(FAILED, "maps_shape_remove", () -> {
            MapEntry e = findMap(map, "maps_shape_remove");
            if (e == null) return INVALID_HANDLE;
            ShapeEntry s = findShape(e, shape, "maps_shape_remove");
            if (s == null) return INVALID_HANDLE;
            e.shapes.remove(s.id);
            shapesChanged(e, true);
            return ok();
        });
    }

    @Override
    public int maps_clear(int map) {
        return onUi(FAILED, "maps_clear", () -> {
            MapEntry e = findMap(map, "maps_clear");
            if (e == null) return INVALID_HANDLE;
            for (MarkerEntry m : e.markers.values()) removeMarkerView(m);
            e.markers.clear();
            e.shapes.clear();
            shapesChanged(e, true);
            return ok();
        });
    }

    // ------------------------------------------------------------------------------------------------------------
    // Location permission and the user dot
    // ------------------------------------------------------------------------------------------------------------

    private boolean declares(String permission) {
        Activity a = activity();
        if (a == null) return false;
        try {
            PackageInfo info = a.getPackageManager().getPackageInfo(a.getPackageName(), PackageManager.GET_PERMISSIONS);
            if (info.requestedPermissions == null) return false;
            for (String p : info.requestedPermissions) if (permission.equals(p)) return true;
        } catch (Exception e) { /* unknown package: no */ }
        return false;
    }

    private int permissionStatus() {
        Activity a = activity();
        if (a == null) return PERM_NOT_DETERMINED;
        if (a.checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
            || a.checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED)
            return PERM_GRANTED;
        if (!declares(Manifest.permission.ACCESS_COARSE_LOCATION)) return PERM_RESTRICTED; // android_location is off
        SharedPreferences prefs = a.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
        return prefs.getBoolean(PREF_ASKED, false) ? PERM_DENIED : PERM_NOT_DETERMINED;
    }

    @Override public int maps_location_permission_status() { return onUi(PERM_NOT_DETERMINED, "maps_location_permission_status", this::permissionStatus); }

    @Override
    public int maps_location_permission_request(GMFunction callback) {
        return onUi(FAILED, "maps_location_permission_request", () -> {
            int status = permissionStatus();
            if (permissionCb != null) {
                int err = fail(BUSY, "maps_location_permission_request: a question is already open");
                answer(callback, new MapsPermissionResult(status, err, lastError));
                return err;
            }
            if (status == PERM_RESTRICTED) {
                int err = fail(UNSUPPORTED, "maps_location_permission_request: the game does not declare the location permission (GMMaps option android_location)");
                answer(callback, new MapsPermissionResult(status, err, lastError));
                return err;
            }
            Activity a = activity();
            if (a == null) {
                int err = fail(NO_VIEW, "maps_location_permission_request: no activity");
                answer(callback, new MapsPermissionResult(status, err, lastError));
                return err;
            }
            if (status == PERM_GRANTED) {
                answer(callback, new MapsPermissionResult(status, OK, ""));
                return ok();
            }
            // Android asks again until the player ticks "don't ask again": a player who said no gets the question again
            a.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putBoolean(PREF_ASKED, true).apply();
            permissionCb = callback;
            a.requestPermissions(new String[] { Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION }, PERMISSION_REQUEST);
            return ok();
        });
    }

    private void updateWatch() {
        boolean any = false;
        for (MapEntry e : maps.values()) if (e.showUser) any = true;
        if (any && activityResumed && locationListener == null && permissionStatus() == PERM_GRANTED) startWatch();
        else if ((!any || !activityResumed) && locationListener != null) stopWatch();
    }

    @SuppressWarnings("MissingPermission")
    private void startWatch() {
        Activity a = activity();
        if (a == null) return;
        locationManager = (LocationManager) a.getSystemService(Context.LOCATION_SERVICE);
        if (locationManager == null) return;
        locationListener = new LocationListener() {
            @Override public void onLocationChanged(Location l) { onFix(l); }
            @Override public void onProviderEnabled(String p) { }
            @Override public void onProviderDisabled(String p) { }
            @Override public void onStatusChanged(String p, int s, Bundle b) { }
        };
        try {
            for (String p : new String[] { LocationManager.GPS_PROVIDER, LocationManager.NETWORK_PROVIDER }) {
                if (!locationManager.getAllProviders().contains(p)) continue;
                locationManager.requestLocationUpdates(p, 2000, 0, locationListener, Looper.getMainLooper());
                Location last = locationManager.getLastKnownLocation(p);
                if (last != null && lastFix == null) onFix(last);
            }
        } catch (SecurityException ex) {
            stopWatch();
        }
    }

    private void stopWatch() {
        if (locationManager != null && locationListener != null) {
            try { locationManager.removeUpdates(locationListener); } catch (Throwable t) { /* gone */ }
        }
        locationListener = null;
    }

    private void onFix(Location l) {
        lastFix = new double[] { l.getLatitude(), l.getLongitude(), l.hasAccuracy() ? l.getAccuracy() : -1 };
        for (MapEntry e : maps.values()) {
            if (!e.showUser) continue;
            updateUserDot(e);
            send(e, event(EV_USER_LOCATION, e.id, lastFix[0], lastFix[1], 0, 0, 0, 0, 0, 0, 0, false, lastFix[2], 0, ""));
        }
    }

    private void updateUserDot(MapEntry e) {
        if (!e.showUser || e.overlay == null || lastFix == null) return;
        if (e.userDot == null) {
            float d = density();
            int size = Math.round(16 * d);
            GradientDrawable g = new GradientDrawable();
            g.setShape(GradientDrawable.OVAL);
            g.setColor(0xFF1A73E8);
            g.setStroke(Math.round(3 * d), Color.WHITE);
            e.userDot = new View(activity());
            e.userDot.setBackground(g);
            e.userDot.setZ(1e6f);
            e.overlay.addView(e.userDot, new FrameLayout.LayoutParams(size, size));
        }
        placeMarkers(e);
        if (e.follow && e.map != null)
            ease(e, CameraUpdateFactory.newLatLng(new LatLng(lastFix[0], lastFix[1])), 500);
    }

    private void removeUserDot(MapEntry e) {
        if (e.userDot != null && e.userDot.getParent() instanceof ViewGroup) ((ViewGroup) e.userDot.getParent()).removeView(e.userDot);
        e.userDot = null;
    }

    // ------------------------------------------------------------------------------------------------------------
    // Geocoding: Android's Geocoder, or Nominatim (geocoder_url) on devices without one; one request at a time
    // ------------------------------------------------------------------------------------------------------------

    private static String nz(String s) { return s == null ? "" : s; }

    private static MapsPlace placeFrom(Address a) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i <= a.getMaxAddressLineIndex(); i++) { if (sb.length() > 0) sb.append(", "); sb.append(nz(a.getAddressLine(i))); }
        String city = a.getLocality() != null ? a.getLocality() : nz(a.getSubAdminArea());
        String name = a.getFeatureName() != null && !a.getFeatureName().equals(a.getSubThoroughfare()) ? a.getFeatureName() : "";
        return new MapsPlace(a.getLatitude(), a.getLongitude(), sb.toString(), name, nz(a.getThoroughfare()), nz(a.getSubThoroughfare()),
                             city, nz(a.getAdminArea()), nz(a.getPostalCode()), nz(a.getCountryName()), nz(a.getCountryCode()).toUpperCase(Locale.ROOT));
    }

    private static String pick(JSONObject o, String... keys) {
        for (String k : keys) { String v = o.optString(k, ""); if (!v.isEmpty()) return v; }
        return "";
    }

    private static MapsPlace placeFrom(JSONObject r) {
        JSONObject a = r.optJSONObject("address");
        if (a == null) a = new JSONObject();
        return new MapsPlace(r.optDouble("lat", Double.NaN), r.optDouble("lon", Double.NaN), r.optString("display_name", ""),
                             r.optString("name", ""), pick(a, "road", "pedestrian", "footway"), pick(a, "house_number"),
                             pick(a, "city", "town", "village", "hamlet", "municipality"), pick(a, "state", "region", "county"),
                             pick(a, "postcode"), pick(a, "country"), pick(a, "country_code").toUpperCase(Locale.ROOT));
    }

    private static String language() { return Locale.getDefault().toLanguageTag(); }

    private static final class HttpError extends Exception {
        final int status;
        HttpError(int s) { super("the geocoder answered HTTP " + s); status = s; }
    }

    // Nominatim: GET url, answer the places (blocking; geocode thread only)
    private List<MapsPlace> nominatim(String url, int limit, String packageName) throws Exception {
        long wait = geocodeLast + 1100 - System.currentTimeMillis(); // its usage policy: one request a second
        if (wait > 0) Thread.sleep(wait);
        geocodeLast = System.currentTimeMillis();
        HttpURLConnection c = (HttpURLConnection) new URL(url).openConnection();
        c.setRequestProperty("User-Agent", "GMMaps/" + VERSION + " (GameMaker extension; " + packageName + ")");
        c.setRequestProperty("Accept", "application/json");
        c.setConnectTimeout(15000);
        c.setReadTimeout(20000);
        try {
            int code = c.getResponseCode();
            if (code != 200) throw new HttpError(code);
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            try (InputStream in = c.getInputStream()) {
                byte[] b = new byte[8192];
                int n;
                while ((n = in.read(b)) > 0) out.write(b, 0, n);
            }
            String text = out.toString("UTF-8").trim();
            List<MapsPlace> places = new ArrayList<>();
            JSONArray list;
            if (text.startsWith("[")) list = new JSONArray(text);
            else { JSONObject o = new JSONObject(text); list = new JSONArray(); if (!o.has("error")) list.put(o); }
            for (int i = 0; i < list.length() && places.size() < limit; i++) {
                MapsPlace p = placeFrom(list.getJSONObject(i));
                if (finite(p.latitude()) && finite(p.longitude())) places.add(p);
            }
            return places;
        } finally {
            c.disconnect();
        }
    }

    private interface GeocodeWork { List<MapsPlace> run() throws Exception; }

    private int startGeocode(GMFunction cb, String fn, GeocodeWork work) {
        if (jobs.size() >= MAX_PENDING) {
            int err = fail(BUSY, fn + ": too many requests running");
            answer(cb, geocodeFailure(0, err, lastError));
            return err;
        }
        if (geocodeThread == null) geocodeThread = Executors.newSingleThreadExecutor();
        Job j = new Job();
        j.request = nextRequestId();
        j.cb = cb;
        jobs.put(j.request, j);
        j.future = geocodeThread.submit(() -> {
            MapsGeocodeResult r;
            try {
                List<MapsPlace> places = work.run();
                r = new MapsGeocodeResult(j.request, places.isEmpty() ? NOT_FOUND : OK, places.isEmpty() ? "no place found" : "", places);
            } catch (InterruptedException ex) {
                return; // maps_shutdown answered it
            } catch (HttpError ex) {
                r = geocodeFailure(j.request, ex.status == 429 ? BUSY : NETWORK, ex.getMessage());
            } catch (java.io.IOException ex) {
                r = geocodeFailure(j.request, NETWORK, "could not reach the geocoder (" + ex.getMessage() + ")");
            } catch (Throwable ex) {
                r = geocodeFailure(j.request, FAILED, String.valueOf(ex));
            }
            final MapsGeocodeResult result = r;
            MAIN.post(() -> { if (jobs.remove(j.request) != null) answer(j.cb, result); });
        });
        ok();
        return j.request;
    }

    private static String geocoderBase() {
        String b = option("geocoder_url", "https://nominatim.openstreetmap.org");
        while (b.endsWith("/")) b = b.substring(0, b.length() - 1);
        return b;
    }

    // A geocoder_url other than the public Nominatim means the game wants its own server, even where Android has one
    private static boolean customGeocoder() {
        String v = option("geocoder_url", "");
        return !v.isEmpty() && !v.contains("nominatim.openstreetmap.org");
    }

    @Override
    public int maps_geocode(String address, int max_results, GMFunction callback) {
        return onUi(FAILED, "maps_geocode", () -> {
            String q = address == null ? "" : address.trim();
            if (q.isEmpty()) {
                int err = fail(INVALID_ARGUMENT, "maps_geocode: empty address");
                answer(callback, geocodeFailure(0, err, lastError));
                return err;
            }
            int limit = max_results <= 0 ? 5 : Math.min(max_results, 20);
            Activity a = activity();
            Context ctx = a != null ? a.getApplicationContext() : null;
            String pkg = a != null ? a.getPackageName() : "android";
            boolean platform = ctx != null && Geocoder.isPresent() && !customGeocoder();
            String url = geocoderBase() + "/search?format=jsonv2&addressdetails=1&limit=" + limit + "&accept-language="
                + URLEncoder.encode(language(), "UTF-8") + "&q=" + URLEncoder.encode(q, "UTF-8");
            return startGeocode(callback, "maps_geocode", () -> {
                if (!platform) return nominatim(url, limit, pkg);
                List<MapsPlace> out = new ArrayList<>();
                @SuppressWarnings("deprecation") List<Address> list = new Geocoder(ctx, Locale.getDefault()).getFromLocationName(q, limit);
                if (list != null) for (Address ad : list) if (ad.hasLatitude() && ad.hasLongitude()) out.add(placeFrom(ad));
                return out;
            });
        });
    }

    @Override
    public int maps_reverse_geocode(double latitude, double longitude, int max_results, GMFunction callback) {
        return onUi(FAILED, "maps_reverse_geocode", () -> {
            if (!validLat(latitude) || !validLon(longitude)) {
                int err = fail(INVALID_ARGUMENT, "maps_reverse_geocode: latitude must be -90..90 and longitude -180..180");
                answer(callback, geocodeFailure(0, err, lastError));
                return err;
            }
            int limit = max_results <= 0 ? 5 : Math.min(max_results, 20);
            Activity a = activity();
            Context ctx = a != null ? a.getApplicationContext() : null;
            String pkg = a != null ? a.getPackageName() : "android";
            boolean platform = ctx != null && Geocoder.isPresent() && !customGeocoder();
            String url = geocoderBase() + "/reverse?format=jsonv2&addressdetails=1&accept-language=" + URLEncoder.encode(language(), "UTF-8")
                + "&lat=" + latitude + "&lon=" + longitude;
            return startGeocode(callback, "maps_reverse_geocode", () -> {
                if (!platform) return nominatim(url, limit, pkg);
                List<MapsPlace> out = new ArrayList<>();
                @SuppressWarnings("deprecation") List<Address> list = new Geocoder(ctx, Locale.getDefault()).getFromLocation(latitude, longitude, limit);
                if (list != null) for (Address ad : list) out.add(placeFrom(ad));
                return out;
            });
        });
    }

    // ------------------------------------------------------------------------------------------------------------
    // Snapshots: MapSnapshotter (no view needed), kept as RGBA bytes until maps_snapshot_read / maps_snapshot_free
    // ------------------------------------------------------------------------------------------------------------

    private int failSnapshot(GMFunction cb, int code, String msg) {
        fail(code, msg);
        answer(cb, snapshotFailure(0, code, msg));
        return code;
    }

    @Override
    public int maps_snapshot(MapsSnapshotOptions o, GMFunction callback) {
        return onUi(FAILED, "maps_snapshot", () -> {
            if (!validLat(o.latitude()) || !validLon(o.longitude()) || !finite(o.zoom()) || o.zoom() < 0 || o.zoom() > 22)
                return failSnapshot(callback, INVALID_ARGUMENT, "maps_snapshot: needs a valid latitude / longitude and zoom 0..22");
            if (o.width() < 1 || o.height() < 1 || o.width() > MAX_IMAGE_SIDE || o.height() > MAX_IMAGE_SIDE)
                return failSnapshot(callback, INVALID_ARGUMENT, "maps_snapshot: width and height must be 1..2048");
            int type = has(o.type()) ? o.type().get().value() : (has(o.style_url()) ? T_CUSTOM : T_STANDARD);
            String url = opt(o.style_url(), "").trim();
            String problem = styleProblem(type, url, "maps_snapshot");
            if (!problem.isEmpty()) return failSnapshot(callback, type >= T_SATELLITE && type <= T_CUSTOM ? UNSUPPORTED : INVALID_ARGUMENT, problem);
            if (snapshots.size() >= MAX_SNAPSHOTS)
                return failSnapshot(callback, LIMIT_REACHED, "maps_snapshot: 32 snapshots are waiting for maps_snapshot_read / maps_snapshot_free");
            if (jobs.size() >= MAX_PENDING) return failSnapshot(callback, BUSY, "maps_snapshot: too many requests running");
            Activity a = activity();
            if (a == null || !ensureMapLibre()) return failSnapshot(callback, NO_VIEW, "maps_snapshot: the game has no activity yet");

            Job j = new Job();
            j.request = nextRequestId();
            j.snapshot = true;
            j.cb = callback;
            jobs.put(j.request, j);
            int w = o.width(), h = o.height();
            CameraPosition cam = new CameraPosition.Builder().target(new LatLng(o.latitude(), o.longitude()))
                .zoom(Math.max(0, o.zoom() - 1)).bearing(wrap360(opt(o.bearing(), 0.0))).tilt(clamp(opt(o.tilt(), 0.0), 0, 60)).build();
            MapSnapshotter.Options so = new MapSnapshotter.Options(w, h)
                .withStyle(styleFor(type, url)).withCameraPosition(cam).withPixelRatio(1f).withLogo(false);
            j.snapshotter = new MapSnapshotter(a.getApplicationContext(), so);
            j.snapshotter.start(snapshot -> {
                if (jobs.remove(j.request) == null) return; // shut down meanwhile
                Bitmap b = snapshot.getBitmap();
                if (b.getConfig() != Bitmap.Config.ARGB_8888) b = b.copy(Bitmap.Config.ARGB_8888, false);
                if (b.getWidth() != w || b.getHeight() != h) b = Bitmap.createScaledBitmap(b, w, h, true);
                int[] px = new int[w * h];
                b.getPixels(px, 0, w, 0, 0, w, h); // not premultiplied
                byte[] rgba = new byte[w * h * 4];
                for (int i = 0; i < px.length; i++) {
                    int c = px[i];
                    rgba[i * 4] = (byte) (c >> 16); rgba[i * 4 + 1] = (byte) (c >> 8); rgba[i * 4 + 2] = (byte) c; rgba[i * 4 + 3] = (byte) (c >>> 24);
                }
                snapshots.put(j.request, rgba);
                answer(j.cb, new MapsSnapshotResult(j.request, OK, "", w, h, rgba.length));
            }, error -> {
                if (jobs.remove(j.request) == null) return;
                String msg = error == null ? "snapshot failed" : error;
                String low = msg.toLowerCase(Locale.ROOT);
                answer(j.cb, snapshotFailure(j.request, low.contains("network") || low.contains("connect") || low.contains("http") ? NETWORK : FAILED, msg));
            });
            ok();
            return j.request;
        });
    }

    @Override
    public int maps_snapshot_read(int request, ByteBuffer buffer, int offset) {
        return onUi(FAILED, "maps_snapshot_read", () -> {
            byte[] snap = snapshots.get(request);
            if (snap == null) return fail(INVALID_HANDLE, "maps_snapshot_read: no finished snapshot with id " + request);
            if (buffer == null || offset < 0) return fail(INVALID_ARGUMENT, "maps_snapshot_read: bad buffer or offset");
            if ((long) offset + snap.length > buffer.capacity())
                return fail(INVALID_ARGUMENT, "maps_snapshot_read: the buffer needs " + snap.length + " bytes after the offset (width * height * 4)");
            ByteBuffer dst = buffer.duplicate();
            dst.clear();
            dst.position(offset);
            dst.put(snap);
            snapshots.remove(request);
            ok();
            return snap.length;
        });
    }

    @Override
    public int maps_snapshot_free(int request) {
        return onUi(FAILED, "maps_snapshot_free", () -> {
            if (snapshots.remove(request) == null) return fail(INVALID_HANDLE, "maps_snapshot_free: no finished snapshot with id " + request);
            return ok();
        });
    }
}
