// GMMaps for HTML5: MapLibre GL JS maps over the game canvas, Nominatim geocoding, offscreen snapshots.
//
// extgen has no web target, so this file speaks extgen's wire format itself: the generated GML wrappers
// (scripts/GMMaps_API) call the same external functions (__EXT_NATIVE__maps_*) as on the native platforms.
// In an HTML5 build buffer_get_address() returns the buffer's ArrayBuffer, so argument buffers are read here, return
// buffers written here, and callbacks are queued here and handed to ExtensionCore's dispatcher by
// __EXT_NATIVE__GMMaps_invocation_handler, exactly like code_gen/core/GMExtWire.h does natively.
// The behaviour mirrors the MapKit backend (source/src/apple/GMMaps_apple.mm) and the Android Java: keep them in step.
//
// Units are the same on every platform: latitude / longitude in degrees, zoom in web-map zoom (256-point tiles:
// MapLibre's own zoom is one less), positions and sizes in GUI units (maps_set_gui_size; 0, 0 = canvas pixels).
(function () {
    "use strict";

    var VERSION = "1.0.0";
    var OK = 0, INVALID_HANDLE = -1, INVALID_ARGUMENT = -2, UNSUPPORTED = -3, NO_VIEW = -4, BUSY = -5, NOT_FOUND = -6,
        NETWORK = -7, PERMISSION_DENIED = -8, FAILED = -9, CANCELLED = -10, LIMIT_REACHED = -11;
    var EV_READY = 1, EV_TAP = 2, EV_LONG_PRESS = 3, EV_MARKER_TAP = 4, EV_SHAPE_TAP = 5, EV_CAMERA_STARTED = 6,
        EV_CAMERA_IDLE = 7, EV_USER_LOCATION = 8, EV_ERROR = 9;
    var T_STANDARD = 0, T_MUTED = 1, T_DARK = 2, T_SATELLITE = 3, T_HYBRID = 4, T_CUSTOM = 5;
    var PERM_NOT_DETERMINED = 0, PERM_DENIED = 1, PERM_RESTRICTED = 2, PERM_GRANTED = 3;
    var MAX_MAPS = 16, MAX_SNAPSHOTS = 32, MAX_PENDING = 8, MAX_IMAGE_SIDE = 2048;
    var EARTH = 40075016.686, EARTH_RADIUS = 6378137;
    var LONG_PRESS_MS = 500, LONG_PRESS_SLOP = 8;

    // ExtensionCore wire tags and the codec ids of the generated decoders (__GMMaps_get_decoders)
    var TAG_ARRAY = 254, TAG_TYPED_STRUCT = 249;
    var CODEC_EVENT = 2, CODEC_SNAPSHOT_RESULT = 8, CODEC_PERMISSION_RESULT = 9, CODEC_GEOCODE_RESULT = 10;
    var CMD_EXECUTE = 1, CMD_RELEASE = 2;

    // Defaults of the extension options (GMMaps.yy)
    var DEFAULT_OPTIONS = {
        maplibre_js_url: "https://unpkg.com/maplibre-gl@5.24.1/dist/maplibre-gl.js",
        maplibre_css_url: "https://unpkg.com/maplibre-gl@5.24.1/dist/maplibre-gl.css",
        style_standard: "https://tiles.openfreemap.org/styles/liberty",
        style_muted: "https://tiles.openfreemap.org/styles/positron",
        style_dark: "https://tiles.openfreemap.org/styles/dark",
        style_satellite: "",
        style_hybrid: "",
        geocoder_url: "https://nominatim.openstreetmap.org"
    };

    // ------------------------------------------------------------------------------------------------------------
    // Wire: reading argument buffers, writing values
    // ------------------------------------------------------------------------------------------------------------

    var utf8enc = new TextEncoder(), utf8dec = new TextDecoder();

    function Reader(ab) {
        this.dv = new DataView(ab);
        this.u8 = new Uint8Array(ab);
        this.pos = 0;
    }
    Reader.prototype.bool = function () { return this.dv.getUint8(this.pos++) !== 0; };
    Reader.prototype.i32 = function () { var v = this.dv.getInt32(this.pos, true); this.pos += 4; return v; };
    Reader.prototype.u32 = function () { var v = this.dv.getUint32(this.pos, true); this.pos += 4; return v; };
    Reader.prototype.f64 = function () { var v = this.dv.getFloat64(this.pos, true); this.pos += 8; return v; };
    Reader.prototype.str = function () {
        var n = this.u32();
        var s = utf8dec.decode(this.u8.subarray(this.pos, this.pos + n));
        this.pos += n + 1; // + NUL
        return s;
    };
    Reader.prototype.f64s = function () {
        var n = this.u32(), out = new Array(n);
        for (var i = 0; i < n; i++) out[i] = this.f64();
        return out;
    };
    // A callback handle: 8 bytes kept as they are and sent back as they are
    Reader.prototype.fn = function () {
        var h = this.u8.slice(this.pos, this.pos + 8);
        this.pos += 8;
        return new GMFunction(h);
    };
    Reader.prototype.opt = function (read) { return this.bool() ? read.call(this) : undefined; };

    var R = Reader.prototype;

    function Writer() { this.bytes = []; }
    Writer.prototype.u8 = function (v) { this.bytes.push(v & 255); };
    Writer.prototype.raw = function (arr) { for (var i = 0; i < arr.length; i++) this.bytes.push(arr[i]); };
    Writer.prototype.bool = function (v) { this.u8(v ? 1 : 0); };
    Writer.prototype.u16 = function (v) { this.u8(v); this.u8(v >> 8); };
    Writer.prototype.u32 = function (v) { this.u8(v); this.u8(v >> 8); this.u8(v >> 16); this.u8(v >>> 24); };
    Writer.prototype.i32 = function (v) { this.u32(v | 0); };
    var f64buf = new DataView(new ArrayBuffer(8));
    Writer.prototype.f64 = function (v) {
        f64buf.setFloat64(0, +v, true);
        for (var i = 0; i < 8; i++) this.u8(f64buf.getUint8(i));
    };
    Writer.prototype.str = function (s) {
        var b = utf8enc.encode(s == null ? "" : String(s));
        this.u32(b.length);
        this.raw(b);
        this.u8(0);
    };

    // Struct fields, in the generated codecs' order (spec.gmidl)
    function putEvent(w, e) {
        w.i32(e.type); w.i32(e.map); w.f64(e.latitude); w.f64(e.longitude); w.f64(e.x); w.f64(e.y);
        w.i32(e.marker); w.i32(e.shape); w.f64(e.zoom); w.f64(e.bearing); w.f64(e.tilt); w.bool(e.gesture);
        w.f64(e.accuracy); w.i32(e.error); w.str(e.message);
    }
    function putPlace(w, p) {
        w.f64(p.latitude); w.f64(p.longitude); w.str(p.formatted); w.str(p.name); w.str(p.street);
        w.str(p.house_number); w.str(p.city); w.str(p.region); w.str(p.postal_code); w.str(p.country);
        w.str(p.country_code);
    }
    function putGeocode(w, r) {
        w.i32(r.request); w.i32(r.error); w.str(r.message);
        w.u32(r.places.length);
        for (var i = 0; i < r.places.length; i++) putPlace(w, r.places[i]);
    }
    function putSnapshot(w, r) { w.i32(r.request); w.i32(r.error); w.str(r.message); w.i32(r.width); w.i32(r.height); w.i32(r.size); }
    function putPermission(w, r) { w.i32(r.status); w.i32(r.error); w.str(r.message); }
    function putPoint(w, p) { w.i32(p.error); w.f64(p.latitude); w.f64(p.longitude); w.f64(p.x); w.f64(p.y); w.bool(p.visible); }
    var PUT = {};
    PUT[CODEC_EVENT] = putEvent; PUT[CODEC_GEOCODE_RESULT] = putGeocode; PUT[CODEC_SNAPSHOT_RESULT] = putSnapshot;
    PUT[CODEC_PERMISSION_RESULT] = putPermission;

    function readOptions(r) {
        return {
            type: r.opt(R.i32), style_url: r.opt(R.str),
            latitude: r.opt(R.f64), longitude: r.opt(R.f64), zoom: r.opt(R.f64), bearing: r.opt(R.f64), tilt: r.opt(R.f64),
            scroll_gestures: r.opt(R.bool), zoom_gestures: r.opt(R.bool), rotate_gestures: r.opt(R.bool),
            tilt_gestures: r.opt(R.bool), compass: r.opt(R.bool), scale_bar: r.opt(R.bool), user_location: r.opt(R.bool),
            min_zoom: r.opt(R.f64), max_zoom: r.opt(R.f64), visible: r.opt(R.bool)
        };
    }
    function readCamera(r) {
        return { latitude: r.opt(R.f64), longitude: r.opt(R.f64), zoom: r.opt(R.f64), bearing: r.opt(R.f64), tilt: r.opt(R.f64) };
    }
    function readMarker(r) {
        return {
            latitude: r.opt(R.f64), longitude: r.opt(R.f64), title: r.opt(R.str), color: r.opt(R.f64), alpha: r.opt(R.f64),
            rotation: r.opt(R.f64), flat: r.opt(R.bool), anchor_x: r.opt(R.f64), anchor_y: r.opt(R.f64),
            z_index: r.opt(R.f64), visible: r.opt(R.bool)
        };
    }
    function readStyle(r) {
        return {
            stroke_color: r.opt(R.f64), stroke_alpha: r.opt(R.f64), stroke_width: r.opt(R.f64), fill_color: r.opt(R.f64),
            fill_alpha: r.opt(R.f64), z_index: r.opt(R.f64), visible: r.opt(R.bool)
        };
    }
    function readSnapshotOptions(r) {
        return {
            latitude: r.f64(), longitude: r.f64(), zoom: r.f64(), width: r.i32(), height: r.i32(),
            type: r.opt(R.i32), style_url: r.opt(R.str), bearing: r.opt(R.f64), tilt: r.opt(R.f64)
        };
    }

    function writeTo(ab, size, write) {
        var w = new Writer();
        write(w);
        var u8 = new Uint8Array(ab);
        if (w.bytes.length > Math.min(size, u8.length)) return -w.bytes.length;
        u8.set(w.bytes, 0);
        return w.bytes.length;
    }

    // Buffers passed to a function arrive first through __GMMaps_queue_buffer, in argument order
    var queuedBuffers = [];
    function takeBuffer() {
        var b = queuedBuffers.shift();
        return b || { ab: null, size: 0 };
    }

    // ------------------------------------------------------------------------------------------------------------
    // Callbacks: the dispatch queue that ExtensionCore drains every frame
    // ------------------------------------------------------------------------------------------------------------

    var queue = []; // packets (byte arrays)

    function GMFunction(handle) { this.handle = handle; this.released = false; }
    GMFunction.prototype.call = function (codec, value) {
        if (this.released) return;
        var w = new Writer();
        w.raw(this.handle);
        w.u8(CMD_EXECUTE);
        w.u8(TAG_ARRAY);
        w.u16(1);
        w.u8(TAG_TYPED_STRUCT);
        w.u32(codec);
        PUT[codec](w, value);
        queue.push(w.bytes);
    };
    GMFunction.prototype.release = function () {
        if (this.released) return;
        this.released = true;
        var w = new Writer();
        w.raw(this.handle);
        w.u8(CMD_RELEASE);
        queue.push(w.bytes);
    };
    // One-shot callbacks: answer once, then let GML forget the function
    function answer(cb, codec, value) { cb.call(codec, value); cb.release(); }

    // ------------------------------------------------------------------------------------------------------------
    // Small helpers
    // ------------------------------------------------------------------------------------------------------------

    var S = {
        lastError: "",
        guiW: 0, guiH: 0,
        maps: {}, mapCount: 0, nextMap: 1,
        nextRequest: 1,
        snapshots: {}, snapshotCount: 0,
        jobs: {}, jobCount: 0,           // request -> { kind: "geocode" | "snapshot", cb, cancel }
        geoQueue: [], geoBusy: false, geoLast: 0,
        permission: PERM_NOT_DETERMINED, permissionKnown: false, permissionCb: null,
        watchId: null, lastFix: null,
        host: null, hostRect: null, scale: { x: 1, y: 1 }, ticking: false,
        lib: null, libState: 0, libWaiters: [], libError: "",   // libState 0 idle, 1 loading, 2 ready, 3 failed
        webgl: null
    };

    function fail(code, msg) { S.lastError = msg; return code; }
    function ok() { S.lastError = ""; return OK; }
    function finite(v) { return typeof v === "number" && isFinite(v); }
    function validLat(v) { return finite(v) && v >= -90 && v <= 90; }
    function validLon(v) { return finite(v) && v >= -180 && v <= 180; }
    function clamp(v, a, b) { return v < a ? a : (v > b ? b : v); }
    function wrap360(v) { v = v % 360; return v < 0 ? v + 360 : v; }
    function nextRequestId() { if (S.nextRequest >= 0x7FFFFFFF) S.nextRequest = 1; return S.nextRequest++; }

    function option(name) {
        var v;
        try {
            if (typeof GMS_API !== "undefined" && GMS_API.extension_get_option_value)
                v = GMS_API.extension_get_option_value("GMMaps", name);
        } catch (e) { v = undefined; }
        if (typeof v !== "string" || v === "") v = DEFAULT_OPTIONS[name];
        return v == null ? "" : v;
    }

    // GameMaker colour (0xBBGGRR) -> "rgb(r,g,b)"
    function cssColor(c) {
        c = finite(c) ? (Math.floor(c) & 0xFFFFFF) : 0;
        return "rgb(" + (c & 255) + "," + ((c >> 8) & 255) + "," + ((c >> 16) & 255) + ")";
    }

    function makeEvent(type, map) {
        return { type: type, map: map, latitude: 0, longitude: 0, x: 0, y: 0, marker: 0, shape: 0, zoom: 0, bearing: 0,
                 tilt: 0, gesture: false, accuracy: 0, error: 0, message: "" };
    }
    function pointFailure(error) { return { error: error, latitude: 0, longitude: 0, x: 0, y: 0, visible: false }; }
    function geocodeFailure(request, error, message) { return { request: request, error: error, message: message, places: [] }; }
    function snapshotFailure(request, error, message) {
        return { request: request, error: error, message: message, width: 0, height: 0, size: 0 };
    }

    function webglSupported() {
        if (S.webgl === null) {
            try {
                var c = document.createElement("canvas");
                S.webgl = !!(c.getContext("webgl2") || c.getContext("webgl"));
            } catch (e) { S.webgl = false; }
        }
        return S.webgl;
    }

    // ------------------------------------------------------------------------------------------------------------
    // MapLibre GL JS: loaded from maplibre_js_url the first time a map or snapshot needs it
    // ------------------------------------------------------------------------------------------------------------

    function withLibrary(done) {
        if (S.libState === 2) { done(S.lib, ""); return; }
        if (S.libState === 3) { done(null, S.libError); return; }
        S.libWaiters.push(done);
        if (S.libState === 1) return;
        S.libState = 1;
        var finish = function (lib, err) {
            S.lib = lib;
            S.libState = lib ? 2 : 3;
            S.libError = err;
            var w = S.libWaiters;
            S.libWaiters = [];
            for (var i = 0; i < w.length; i++) w[i](lib, err);
        };
        if (typeof window !== "undefined" && window.maplibregl) { finish(window.maplibregl, ""); return; }
        var css = option("maplibre_css_url");
        if (css) {
            var link = document.createElement("link");
            link.rel = "stylesheet";
            link.href = css;
            document.head.appendChild(link);
        }
        var script = document.createElement("script");
        script.src = option("maplibre_js_url");
        script.async = true;
        script.onload = function () {
            if (window.maplibregl) finish(window.maplibregl, "");
            else finish(null, "MapLibre GL JS loaded but window.maplibregl is missing (" + script.src + ")");
        };
        script.onerror = function () { finish(null, "could not load MapLibre GL JS from " + script.src); };
        document.head.appendChild(script);
    }

    function styleFor(type, styleUrl) {
        switch (type) {
            case T_STANDARD: return option("style_standard");
            case T_MUTED: return option("style_muted");
            case T_DARK: return option("style_dark");
            case T_SATELLITE: return option("style_satellite");
            case T_HYBRID: return option("style_hybrid");
            case T_CUSTOM: return styleUrl || "";
        }
        return null;
    }
    // Checks a type / style pair: returns "" when it can be shown, else the reason
    function styleProblem(type, styleUrl, fn) {
        if (!finite(type) || type < 0 || type > 5 || Math.floor(type) !== type) return fn + ": unknown MapsType " + type;
        var url = styleFor(type, styleUrl);
        if (url) return "";
        if (type === T_CUSTOM) return fn + ": MapsType.Custom needs a style_url";
        return fn + ": no style for " + (type === T_SATELLITE ? "Satellite" : "Hybrid") +
            " on this platform (set the GMMaps option style_" + (type === T_SATELLITE ? "satellite" : "hybrid") +
            " to a MapLibre style URL with imagery you may use)";
    }

    // ------------------------------------------------------------------------------------------------------------
    // Placing maps over the game: GUI units -> CSS pixels of the game canvas
    // ------------------------------------------------------------------------------------------------------------

    function gameCanvas() {
        return document.getElementById("canvas") || document.querySelector("canvas");
    }

    function host() {
        if (S.host && S.host.parentNode) return S.host;
        if (!document.body) return null;
        var h = document.createElement("div");
        h.id = "gmmaps-host";
        h.style.cssText = "position:fixed;left:0;top:0;width:0;height:0;pointer-events:none;z-index:10;overflow:hidden;";
        document.body.appendChild(h);
        S.host = h;
        S.hostRect = null;
        return h;
    }

    // CSS pixels per GUI unit
    function updateScale() {
        var c = gameCanvas();
        var rect = c ? c.getBoundingClientRect() : { left: 0, top: 0, width: window.innerWidth, height: window.innerHeight };
        var sx, sy;
        if (S.guiW > 0 && S.guiH > 0) {
            sx = rect.width / S.guiW;
            sy = rect.height / S.guiH;
        } else {
            sx = c && c.width > 0 ? rect.width / c.width : 1;
            sy = c && c.height > 0 ? rect.height / c.height : 1;
        }
        if (!(sx > 0)) sx = 1;
        if (!(sy > 0)) sy = 1;
        var changed = sx !== S.scale.x || sy !== S.scale.y;
        S.scale = { x: sx, y: sy };
        var h = S.host;
        if (h && (!S.hostRect || S.hostRect.left !== rect.left || S.hostRect.top !== rect.top ||
                  S.hostRect.width !== rect.width || S.hostRect.height !== rect.height)) {
            h.style.left = rect.left + "px";
            h.style.top = rect.top + "px";
            h.style.width = rect.width + "px";
            h.style.height = rect.height + "px";
            S.hostRect = { left: rect.left, top: rect.top, width: rect.width, height: rect.height };
        }
        return changed;
    }

    function layout(e) {
        var s = S.scale;
        var st = e.div.style;
        var l = e.gui.x * s.x, t = e.gui.y * s.y, w = Math.max(1, e.gui.w * s.x), h = Math.max(1, e.gui.h * s.y);
        if (e.css && e.css.l === l && e.css.t === t && e.css.w === w && e.css.h === h) return;
        st.left = l + "px"; st.top = t + "px"; st.width = w + "px"; st.height = h + "px";
        var resized = !e.css || e.css.w !== w || e.css.h !== h;
        e.css = { l: l, t: t, w: w, h: h };
        if (resized && e.map) e.map.resize();
    }

    // One loop while maps are open: follows the canvas (page resize, rotation), flushes shape changes
    function tick() {
        if (S.mapCount === 0) { S.ticking = false; return; }
        var rescaled = updateScale();
        for (var id in S.maps) {
            var e = S.maps[id];
            layout(e);
            if (rescaled) rescale(e);
            flushShapes(e);
        }
        requestAnimationFrame(tick);
    }
    function startTicking() {
        if (S.ticking) return;
        S.ticking = true;
        requestAnimationFrame(tick);
    }

    function guiFromPoint(e, p) { return { x: e.gui.x + p.x / S.scale.x, y: e.gui.y + p.y / S.scale.y }; }

    // ------------------------------------------------------------------------------------------------------------
    // Maps
    // ------------------------------------------------------------------------------------------------------------

    function send(e, ev) { if (e.cb) e.cb.call(CODEC_EVENT, ev); }

    function cameraOf(e) {
        if (!e.map) return { latitude: e.cam.lat, longitude: e.cam.lon, zoom: e.cam.zoom, bearing: e.cam.bearing, tilt: e.cam.tilt };
        var c = e.map.getCenter();
        return { latitude: c.lat, longitude: c.lng, zoom: e.map.getZoom() + 1, bearing: wrap360(e.map.getBearing()), tilt: e.map.getPitch() };
    }
    function fillCamera(e, ev) {
        var c = cameraOf(e);
        ev.latitude = c.latitude; ev.longitude = c.longitude; ev.zoom = c.zoom; ev.bearing = c.bearing; ev.tilt = c.tilt;
    }

    function findMap(map, fn) {
        var e = S.maps[map | 0];
        if (!e) fail(INVALID_HANDLE, fn + ": no map " + map);
        return e;
    }

    function createMapView(e, lib) {
        if (!S.maps[e.id]) return; // destroyed while the library loaded
        updateScale();
        layout(e);
        var style = styleFor(e.type, e.styleUrl);
        var opts = {
            container: e.inner,
            style: style,
            center: [e.cam.lon, e.cam.lat],
            zoom: e.cam.zoom - 1,
            bearing: e.cam.bearing,
            pitch: e.cam.tilt,
            minZoom: e.minZoom - 1,
            maxZoom: e.maxZoom - 1,
            maxPitch: 60,
            attributionControl: { compact: true },
            dragRotate: e.gestures.rotate,
            pitchWithRotate: e.gestures.tilt,
            touchPitch: e.gestures.tilt,
            fadeDuration: 0
        };
        var map;
        try {
            map = new lib.Map(opts);
        } catch (err) {
            var ev = makeEvent(EV_ERROR, e.id);
            ev.error = FAILED;
            ev.message = "MapLibre could not create the map: " + (err && err.message ? err.message : err);
            send(e, ev);
            return;
        }
        e.map = map;
        applyGestures(e);
        applyControls(e, lib);
        // Ready when the style is in (markers and shapes can show), not when every first tile is ("load"):
        // tiles keep loading after it, and a failure to load them sends an Error event. setStyle drops our source
        // and layers: each later style.load puts them back.
        map.on("style.load", function () {
            if (!S.maps[e.id]) return;
            var first = !e.ready;
            e.ready = true;
            installShapeLayers(e);
            if (first) send(e, makeEvent(EV_READY, e.id));
        });
        map.on("error", function (ev) {
            var now = Date.now();
            if (now - e.lastErrorAt < 5000) return; // one Error event per 5 s, tiles fail in bursts
            e.lastErrorAt = now;
            var out = makeEvent(EV_ERROR, e.id);
            var msg = ev && ev.error ? (ev.error.message || String(ev.error)) : "map error";
            out.error = /fetch|network|load|status/i.test(msg) ? NETWORK : FAILED;
            out.message = msg;
            send(e, out);
        });
        map.on("movestart", function (ev) {
            e.moveGesture = !!(ev && ev.originalEvent);
            var out = makeEvent(EV_CAMERA_STARTED, e.id);
            fillCamera(e, out);
            out.gesture = e.moveGesture;
            send(e, out);
        });
        map.on("moveend", function () {
            var out = makeEvent(EV_CAMERA_IDLE, e.id);
            fillCamera(e, out);
            out.gesture = e.moveGesture;
            send(e, out);
        });
        map.on("rotate", function () { updateFlatMarkers(e); });
        map.on("click", function (ev) { onClick(e, ev); });
        map.on("contextmenu", function (ev) {
            if (ev.originalEvent) ev.originalEvent.preventDefault();
            if (Date.now() - e.longPressAt < 700) return; // the long press already answered this press
            longPress(e, ev.point, ev.lngLat);
        });
        installLongPress(e);
        for (var id in e.markers) attachMarker(e, e.markers[id]);
        if (e.showUser) attachUserDot(e);
        if (S.lastFix && e.showUser) updateUserDot(e, S.lastFix);
    }

    function applyGestures(e) {
        var m = e.map, g = e.gestures;
        if (!m) return;
        var set = function (h, on) { if (h) { if (on) h.enable(); else h.disable(); } };
        set(m.dragPan, g.scroll);
        set(m.keyboard, g.scroll || g.zoom);
        set(m.scrollZoom, g.zoom);
        set(m.doubleClickZoom, g.zoom);
        set(m.boxZoom, g.zoom);
        set(m.dragRotate, g.rotate || g.tilt);
        set(m.touchPitch, g.tilt);
        if (m.touchZoomRotate) {
            if (g.zoom || g.rotate) m.touchZoomRotate.enable(); else m.touchZoomRotate.disable();
            if (g.rotate) m.touchZoomRotate.enableRotation(); else m.touchZoomRotate.disableRotation();
        }
        // Mouse drag-rotate also tilts; with tilt off keep the camera flat unless the game tilts it
        if (!g.tilt && !e.programmaticTilt) m.setMaxPitch(Math.max(0, m.getPitch()));
        else m.setMaxPitch(60);
    }

    function applyControls(e, lib) {
        var m = e.map;
        if (!m) return;
        lib = lib || S.lib;
        if (e.compassCtl) { m.removeControl(e.compassCtl); e.compassCtl = null; }
        if (e.scaleCtl) { m.removeControl(e.scaleCtl); e.scaleCtl = null; }
        if (e.controls.compass) {
            e.compassCtl = new lib.NavigationControl({ showZoom: false, showCompass: true, visualizePitch: true });
            m.addControl(e.compassCtl, "top-right");
        }
        if (e.controls.scale) {
            e.scaleCtl = new lib.ScaleControl({ unit: "metric" });
            m.addControl(e.scaleCtl, "bottom-left");
        }
    }

    function destroyEntry(e) {
        if (e.map) { try { e.map.remove(); } catch (err) { /* already gone */ } }
        e.map = null;
        if (e.div && e.div.parentNode) e.div.parentNode.removeChild(e.div);
        if (e.cb) { e.cb.release(); e.cb = null; }
        delete S.maps[e.id];
        S.mapCount--;
        updateWatch();
    }

    // ------------------------------------------------------------------------------------------------------------
    // Taps and long presses
    // ------------------------------------------------------------------------------------------------------------

    function onClick(e, ev) {
        if (e.markerClicked) { e.markerClicked = false; return; }
        if (e.pressWasLong) { e.pressWasLong = false; return; } // the release that ends a long press is not a tap
        var p = ev.point, ll = ev.lngLat;
        var g = guiFromPoint(e, p);
        var hit = shapeAt(e, p);
        var out = makeEvent(hit ? EV_SHAPE_TAP : EV_TAP, e.id);
        out.latitude = ll.lat; out.longitude = wrapLon(ll.lng); out.x = g.x; out.y = g.y;
        if (hit) out.shape = hit;
        send(e, out);
    }

    function longPress(e, p, ll) {
        e.longPressAt = Date.now();
        e.pressWasLong = true;
        var g = guiFromPoint(e, p);
        var out = makeEvent(EV_LONG_PRESS, e.id);
        out.latitude = ll.lat; out.longitude = wrapLon(ll.lng); out.x = g.x; out.y = g.y;
        send(e, out);
    }

    // MapLibre has no long-press event: a press held still for LONG_PRESS_MS (mouse or one finger)
    function installLongPress(e) {
        var m = e.map, timer = null, start = null;
        var cancel = function () { if (timer) { clearTimeout(timer); timer = null; } start = null; };
        var begin = function (ev) {
            cancel();
            e.pressWasLong = false;
            start = ev.point;
            var p = ev.point, ll = ev.lngLat;
            timer = setTimeout(function () { timer = null; if (S.maps[e.id] && e.map) longPress(e, p, ll); }, LONG_PRESS_MS);
        };
        var move = function (ev) {
            if (!start) return;
            var dx = ev.point.x - start.x, dy = ev.point.y - start.y;
            if (dx * dx + dy * dy > LONG_PRESS_SLOP * LONG_PRESS_SLOP) cancel();
        };
        m.on("mousedown", function (ev) { if (ev.originalEvent && ev.originalEvent.button === 0) begin(ev); });
        m.on("mousemove", move);
        m.on("mouseup", cancel);
        m.on("touchstart", function (ev) {
            if (ev.originalEvent && ev.originalEvent.touches && ev.originalEvent.touches.length === 1) begin(ev); else cancel();
        });
        m.on("touchmove", move);
        m.on("touchend", cancel);
        m.on("touchcancel", cancel);
        m.on("dragstart", cancel);
        m.on("zoomstart", cancel);
    }

    function wrapLon(lon) { lon = ((lon + 180) % 360 + 360) % 360 - 180; return lon; }

    // ------------------------------------------------------------------------------------------------------------
    // Markers: DOM elements (a pin, or the game's picture) with an optional title under them
    // ------------------------------------------------------------------------------------------------------------

    var PIN_W = 27, PIN_H = 41;

    function pinSvg(color) {
        return '<svg xmlns="http://www.w3.org/2000/svg" width="' + PIN_W + '" height="' + PIN_H + '" viewBox="0 0 27 41">' +
            '<ellipse cx="13.5" cy="38" rx="6" ry="2.5" fill="rgba(0,0,0,0.25)"/>' +
            '<path d="M13.5 0C6.04 0 0 6.04 0 13.5 0 23.6 13.5 38 13.5 38S27 23.6 27 13.5C27 6.04 20.96 0 13.5 0z" fill="' +
            color + '" stroke="rgba(0,0,0,0.35)" stroke-width="1"/>' +
            '<circle cx="13.5" cy="13.5" r="5" fill="#fff"/></svg>';
    }

    function buildMarkerElement(e, m) {
        var root = document.createElement("div");
        root.className = "gmmaps-marker";
        root.style.cssText = "position:absolute;cursor:pointer;";
        var body = document.createElement("div");
        body.style.cssText = "position:absolute;left:0;top:0;";
        root.appendChild(body);
        var label = document.createElement("div");
        label.style.cssText = "position:absolute;left:50%;transform:translateX(-50%);white-space:nowrap;pointer-events:none;" +
            "font:600 12px sans-serif;color:#222;text-shadow:0 0 2px #fff,0 0 2px #fff,0 0 3px #fff;";
        root.appendChild(label);
        root.addEventListener("click", function (ev) {
            ev.stopPropagation();
            e.markerClicked = true;
            setTimeout(function () { e.markerClicked = false; }, 0);
            var out = makeEvent(EV_MARKER_TAP, e.id);
            out.marker = m.id;
            out.latitude = m.lat; out.longitude = m.lon;
            if (e.map) {
                var g = guiFromPoint(e, e.map.project([m.lon, m.lat]));
                out.x = g.x; out.y = g.y;
            }
            send(e, out);
        });
        root.addEventListener("contextmenu", function (ev) { ev.preventDefault(); ev.stopPropagation(); });
        m.el = root; m.body = body; m.label = label;
    }

    // Size, picture, rotation, anchor, title, alpha and z of a marker
    function styleMarker(e, m) {
        if (!m.el) return;
        var w, h, body = m.body;
        if (m.image) {
            var sx = S.scale.x;
            w = m.image.width / m.imageScale * sx;
            h = m.image.height / m.imageScale * sx;
            if (body.firstChild !== m.image.canvas) { body.innerHTML = ""; body.appendChild(m.image.canvas); }
            m.image.canvas.style.cssText = "display:block;width:" + w + "px;height:" + h + "px;";
            var angle = m.flat && e.map ? m.rotation - e.map.getBearing() : m.rotation;
            body.style.transformOrigin = "50% 50%";
            body.style.transform = angle ? "rotate(" + angle + "deg)" : "";
            body.style.width = w + "px";
            body.style.height = h + "px";
            m.marker.setOffset([-m.anchorX * w, -m.anchorY * h]);
        } else {
            w = PIN_W; h = PIN_H;
            var color = cssColor(m.color);
            if (m.pinColor !== color || body.firstChild === null || body.firstChild.tagName !== "svg") {
                body.innerHTML = pinSvg(color);
                m.pinColor = color;
            }
            body.style.transform = "";
            body.style.width = w + "px";
            body.style.height = h + "px";
            m.marker.setOffset([-0.5 * w, -38]); // the pin's tip is on the place
        }
        m.el.style.width = w + "px";
        m.el.style.height = h + "px";
        m.label.textContent = m.title || "";
        m.label.style.top = (h + 1) + "px";
        m.label.style.display = m.title ? "block" : "none";
        m.el.style.opacity = String(clamp(m.alpha, 0, 1));
        m.el.style.display = m.shown ? "block" : "none";
        m.el.style.zIndex = String(Math.round(clamp(m.zIndex, -1000, 1000)) + 1000);
    }

    function attachMarker(e, m) {
        if (!e.map || m.marker) return;
        buildMarkerElement(e, m);
        m.marker = new S.lib.Marker({ element: m.el, anchor: "top-left" }).setLngLat([m.lon, m.lat]).addTo(e.map);
        styleMarker(e, m);
    }

    function removeMarkerView(m) {
        if (m.marker) m.marker.remove();
        m.marker = null; m.el = null; m.body = null; m.label = null; m.pinColor = null;
    }

    function updateFlatMarkers(e) {
        for (var id in e.markers) {
            var m = e.markers[id];
            if (m.flat && m.image) styleMarker(e, m);
        }
    }

    function rescale(e) {
        for (var id in e.markers) if (e.markers[id].image) styleMarker(e, e.markers[id]);
        e.shapesDirty = true;
    }

    function applyMarkerFields(m, o) {
        if (o.latitude !== undefined || o.longitude !== undefined) {
            var lat = o.latitude !== undefined ? o.latitude : m.lat, lon = o.longitude !== undefined ? o.longitude : m.lon;
            if (!validLat(lat) || !validLon(lon)) return "latitude must be -90..90 and longitude -180..180";
            m.lat = lat; m.lon = lon;
        }
        if (o.title !== undefined) m.title = o.title;
        if (o.color !== undefined) m.color = o.color;
        if (o.alpha !== undefined) m.alpha = clamp(o.alpha, 0, 1);
        if (o.rotation !== undefined) m.rotation = o.rotation;
        if (o.flat !== undefined) m.flat = o.flat;
        if (o.anchor_x !== undefined) m.anchorX = clamp(o.anchor_x, 0, 1);
        if (o.anchor_y !== undefined) m.anchorY = clamp(o.anchor_y, 0, 1);
        if (o.z_index !== undefined) m.zIndex = o.z_index;
        if (o.visible !== undefined) m.shown = o.visible;
        return "";
    }

    // ------------------------------------------------------------------------------------------------------------
    // Shapes: one GeoJSON source per map, a fill and a line layer per shape (in z order)
    // ------------------------------------------------------------------------------------------------------------

    var SOURCE = "gmmaps-shapes";

    function circleRing(lat, lon, radius) {
        var ring = [], n = 72, d = radius / EARTH_RADIUS, la = lat * Math.PI / 180, lo = lon * Math.PI / 180;
        for (var i = 0; i <= n; i++) {
            var b = (i % n) / n * 2 * Math.PI;
            var lat2 = Math.asin(Math.sin(la) * Math.cos(d) + Math.cos(la) * Math.sin(d) * Math.cos(b));
            var lon2 = lo + Math.atan2(Math.sin(b) * Math.sin(d) * Math.cos(la), Math.cos(d) - Math.sin(la) * Math.sin(lat2));
            ring.push([lon2 * 180 / Math.PI, lat2 * 180 / Math.PI]);
        }
        return ring;
    }

    function shapeFeature(s) {
        var geom;
        if (s.kind === 0) {
            geom = { type: "LineString", coordinates: s.pts.map(function (p) { return [p[1], p[0]]; }) };
        } else if (s.kind === 1) {
            var ring = s.pts.map(function (p) { return [p[1], p[0]]; });
            ring.push(ring[0]);
            geom = { type: "Polygon", coordinates: [ring] };
        } else {
            geom = { type: "Polygon", coordinates: [circleRing(s.lat, s.lon, s.radius)] };
        }
        return {
            type: "Feature", geometry: geom,
            properties: {
                sid: s.id, sc: cssColor(s.strokeColor), sa: s.strokeAlpha, sw: s.strokeWidth * S.scale.x,
                fc: cssColor(s.fillColor), fa: s.fillAlpha
            }
        };
    }

    function sortedShapes(e) {
        var list = [];
        for (var id in e.shapes) list.push(e.shapes[id]);
        list.sort(function (a, b) { return a.zIndex !== b.zIndex ? a.zIndex - b.zIndex : a.id - b.id; });
        return list;
    }

    function installShapeLayers(e) {
        var m = e.map;
        if (!m || !m.isStyleLoaded || !e.ready) return;
        if (!m.getSource(SOURCE)) m.addSource(SOURCE, { type: "geojson", data: { type: "FeatureCollection", features: [] } });
        e.layerIds = [];
        e.layersDirty = true;
        e.shapesDirty = true;
        flushShapes(e);
    }

    function flushShapes(e) {
        var m = e.map;
        if (!m || !e.ready || (!e.shapesDirty && !e.layersDirty)) return;
        var src = m.getSource(SOURCE);
        if (!src) return;
        var list = sortedShapes(e);
        if (e.layersDirty) {
            for (var i = 0; i < e.layerIds.length; i++) if (m.getLayer(e.layerIds[i])) m.removeLayer(e.layerIds[i]);
            e.layerIds = [];
            list.forEach(function (s) {
                if (!s.shown) return;
                var filter = ["==", ["get", "sid"], s.id];
                if (s.kind !== 0) {
                    var fid = "gmmaps-" + s.id + "-fill";
                    m.addLayer({ id: fid, type: "fill", source: SOURCE, filter: filter,
                                 paint: { "fill-color": ["get", "fc"], "fill-opacity": ["get", "fa"] } });
                    e.layerIds.push(fid);
                }
                var lid = "gmmaps-" + s.id + "-line";
                m.addLayer({ id: lid, type: "line", source: SOURCE, filter: filter,
                             layout: { "line-join": "round", "line-cap": "round" },
                             paint: { "line-color": ["get", "sc"], "line-opacity": ["get", "sa"], "line-width": ["get", "sw"] } });
                e.layerIds.push(lid);
            });
            e.layersDirty = false;
        }
        src.setData({ type: "FeatureCollection", features: list.filter(function (s) { return s.shown; }).map(shapeFeature) });
        e.shapesDirty = false;
    }

    // The top shape under a point (lines get a few pixels of slack), or 0
    function shapeAt(e, p) {
        if (!e.layerIds || e.layerIds.length === 0) return 0;
        var pad = 4;
        var feats = e.map.queryRenderedFeatures([[p.x - pad, p.y - pad], [p.x + pad, p.y + pad]], { layers: e.layerIds });
        // Rendered order is top first; a fill only counts when the point itself is inside
        var best = null, bestZ = -Infinity;
        for (var i = 0; i < feats.length; i++) {
            var sid = feats[i].properties && feats[i].properties.sid;
            var s = e.shapes[sid];
            if (!s) continue;
            if (feats[i].layer && feats[i].layer.type === "fill" && !insideFill(e, s, p)) continue;
            if (s.zIndex > bestZ || (s.zIndex === bestZ && best && s.id > best.id)) { best = s; bestZ = s.zIndex; }
        }
        return best ? best.id : 0;
    }
    function insideFill(e, s, p) {
        var ll = e.map.unproject([p.x, p.y]);
        var ring = s.kind === 2 ? circleRing(s.lat, s.lon, s.radius) : s.pts.map(function (q) { return [q[1], q[0]]; });
        var x = ll.lng, y = ll.lat, inside = false;
        for (var i = 0, j = ring.length - 1; i < ring.length; j = i++) {
            var xi = ring[i][0], yi = ring[i][1], xj = ring[j][0], yj = ring[j][1];
            if (((yi > y) !== (yj > y)) && (x < (xj - xi) * (y - yi) / (yj - yi) + xi)) inside = !inside;
        }
        return inside;
    }

    function newShape(e, kind) {
        return { id: e.nextId++, kind: kind, pts: [], lat: 0, lon: 0, radius: 0, strokeColor: 0xFF0000, strokeAlpha: 1,
                 strokeWidth: 3, fillColor: 0xFF0000, fillAlpha: 0.25, zIndex: 0, shown: true };
    }
    function readStyleInto(s, st) {
        var zOrShown = false;
        if (st.stroke_color !== undefined) s.strokeColor = st.stroke_color;
        if (st.stroke_alpha !== undefined) s.strokeAlpha = clamp(st.stroke_alpha, 0, 1);
        if (st.stroke_width !== undefined) s.strokeWidth = Math.max(0, st.stroke_width);
        if (st.fill_color !== undefined) s.fillColor = st.fill_color;
        if (st.fill_alpha !== undefined) s.fillAlpha = clamp(st.fill_alpha, 0, 1);
        if (st.z_index !== undefined && st.z_index !== s.zIndex) { s.zIndex = st.z_index; zOrShown = true; }
        if (st.visible !== undefined && st.visible !== s.shown) { s.shown = st.visible; zOrShown = true; }
        return zOrShown;
    }
    function readPoints(p, minPoints, fn) {
        if (p.length % 2 !== 0 || p.length / 2 < minPoints) {
            fail(INVALID_ARGUMENT, fn + ": points must be [lat, lon, lat, lon, ...] with at least " + minPoints + " points");
            return null;
        }
        var out = [];
        for (var i = 0; i < p.length; i += 2) {
            if (!validLat(p[i]) || !validLon(p[i + 1])) {
                fail(INVALID_ARGUMENT, fn + ": point " + (i / 2) + " is not a valid latitude / longitude");
                return null;
            }
            out.push([p[i], p[i + 1]]);
        }
        return out;
    }
    function addShape(e, s, style) {
        if (style) readStyleInto(s, style);
        e.shapes[s.id] = s;
        e.layersDirty = true;
        e.shapesDirty = true;
        ok();
        return s.id;
    }

    // ------------------------------------------------------------------------------------------------------------
    // User location: one watchPosition shared by the maps that show the dot
    // ------------------------------------------------------------------------------------------------------------

    function geo() { return (typeof navigator !== "undefined" && navigator.geolocation) ? navigator.geolocation : null; }
    function geoAllowed() { return !!geo() && (typeof isSecureContext === "undefined" || isSecureContext); }

    function refreshPermission() {
        if (!geoAllowed()) { S.permission = PERM_RESTRICTED; S.permissionKnown = true; return; }
        if (S.permissionKnown || !navigator.permissions || !navigator.permissions.query) return;
        S.permissionKnown = true;
        try {
            navigator.permissions.query({ name: "geolocation" }).then(function (st) {
                var map = function (s) { return s === "granted" ? PERM_GRANTED : s === "denied" ? PERM_DENIED : PERM_NOT_DETERMINED; };
                S.permission = map(st.state);
                st.onchange = function () { S.permission = map(st.state); };
            }, function () { /* unknown: stays NotDetermined */ });
        } catch (err) { /* old browser */ }
    }

    function attachUserDot(e) {
        if (!e.map || e.userMarker) return;
        var dot = document.createElement("div");
        dot.style.cssText = "width:16px;height:16px;border-radius:50%;background:#1a73e8;border:3px solid #fff;" +
            "box-shadow:0 0 4px rgba(0,0,0,0.4);box-sizing:border-box;pointer-events:none;";
        e.userMarker = new S.lib.Marker({ element: dot, anchor: "center" });
    }
    function updateUserDot(e, fix) {
        if (!e.showUser || !e.map) return;
        attachUserDot(e);
        e.userMarker.setLngLat([fix.lon, fix.lat]);
        if (!e.userMarker._map) e.userMarker.addTo(e.map);
        if (e.follow) e.map.easeTo({ center: [fix.lon, fix.lat], duration: 500 });
    }
    function removeUserDot(e) { if (e.userMarker) { e.userMarker.remove(); e.userMarker = null; } }

    function updateWatch() {
        var any = false;
        for (var id in S.maps) if (S.maps[id].showUser) any = true;
        if (any && S.watchId === null && geoAllowed()) {
            S.watchId = geo().watchPosition(function (pos) {
                var fix = { lat: pos.coords.latitude, lon: pos.coords.longitude, acc: finite(pos.coords.accuracy) ? pos.coords.accuracy : -1 };
                S.lastFix = fix;
                S.permission = PERM_GRANTED;
                for (var k in S.maps) {
                    var e = S.maps[k];
                    if (!e.showUser) continue;
                    updateUserDot(e, fix);
                    var out = makeEvent(EV_USER_LOCATION, e.id);
                    out.latitude = fix.lat; out.longitude = fix.lon; out.accuracy = fix.acc;
                    send(e, out);
                }
            }, function (err) {
                if (err && err.code === 1) S.permission = PERM_DENIED;
            }, { enableHighAccuracy: true, maximumAge: 5000 });
        } else if (!any && S.watchId !== null) {
            geo().clearWatch(S.watchId);
            S.watchId = null;
        }
    }

    // ------------------------------------------------------------------------------------------------------------
    // Geocoding: Nominatim (or geocoder_url), one request a second as its usage policy asks
    // ------------------------------------------------------------------------------------------------------------

    function placeFrom(r) {
        var a = r.address || {};
        return {
            latitude: parseFloat(r.lat), longitude: parseFloat(r.lon),
            formatted: r.display_name || "",
            name: r.name || "",
            street: a.road || a.pedestrian || a.footway || "",
            house_number: a.house_number || "",
            city: a.city || a.town || a.village || a.hamlet || a.municipality || "",
            region: a.state || a.region || a.county || "",
            postal_code: a.postcode || "",
            country: a.country || "",
            country_code: (a.country_code || "").toUpperCase()
        };
    }

    function pumpGeocoder() {
        if (S.geoBusy || S.geoQueue.length === 0) return;
        var wait = S.geoLast + 1100 - Date.now();
        if (wait > 0) { setTimeout(pumpGeocoder, wait); return; }
        var job = S.geoQueue.shift();
        if (!S.jobs[job.request]) { pumpGeocoder(); return; } // cancelled while waiting
        S.geoBusy = true;
        S.geoLast = Date.now();
        var ctl = typeof AbortController !== "undefined" ? new AbortController() : null;
        S.jobs[job.request].cancel = function () { if (ctl) ctl.abort(); };
        var done = function (result) {
            S.geoBusy = false;
            if (finishJob(job.request)) answer(job.cb, CODEC_GEOCODE_RESULT, result);
            pumpGeocoder();
        };
        fetch(job.url, { signal: ctl ? ctl.signal : undefined, headers: { "Accept": "application/json" } }).then(function (res) {
            if (!res.ok) throw { http: res.status };
            return res.json();
        }).then(function (data) {
            var list = Array.isArray(data) ? data : (data && !data.error ? [data] : []);
            var places = [];
            for (var i = 0; i < list.length && places.length < job.limit; i++) {
                var p = placeFrom(list[i]);
                if (finite(p.latitude) && finite(p.longitude)) places.push(p);
            }
            var r = geocodeFailure(job.request, places.length ? OK : NOT_FOUND, places.length ? "" : "no place found");
            r.places = places;
            done(r);
        }).catch(function (err) {
            if (err && err.name === "AbortError") { S.geoBusy = false; pumpGeocoder(); return; }
            var msg = err && err.http ? "the geocoder answered HTTP " + err.http : "could not reach the geocoder (" + (err && err.message ? err.message : err) + ")";
            done(geocodeFailure(job.request, err && err.http === 429 ? BUSY : NETWORK, msg));
        });
    }

    function startGeocode(url, maxResults, cb, fn) {
        if (S.jobCount >= MAX_PENDING) {
            var err = fail(BUSY, fn + ": too many requests running");
            answer(cb, CODEC_GEOCODE_RESULT, geocodeFailure(0, err, S.lastError));
            return err;
        }
        var request = nextRequestId();
        var limit = maxResults <= 0 ? 5 : Math.min(maxResults, 20);
        S.jobs[request] = { kind: "geocode", cb: cb, cancel: null };
        S.jobCount++;
        S.geoQueue.push({ request: request, url: url, limit: limit, cb: cb });
        pumpGeocoder();
        ok();
        return request;
    }

    // true when the request was still waiting (false: maps_shutdown already answered it with Cancelled)
    function finishJob(request) {
        if (!S.jobs[request]) return false;
        delete S.jobs[request];
        S.jobCount--;
        return true;
    }

    function geocoderBase() { return option("geocoder_url").replace(/\/+$/, ""); }
    function lang() { return (typeof navigator !== "undefined" && navigator.language) ? navigator.language : "en"; }

    // ------------------------------------------------------------------------------------------------------------
    // Snapshots: an offscreen MapLibre map rendered once at 1 CSS pixel per pixel
    // ------------------------------------------------------------------------------------------------------------

    function runSnapshot(o, request, cb, lib, style) {
        var w = o.width, h = o.height;
        var div = document.createElement("div");
        div.style.cssText = "position:fixed;left:-" + (w + 100) + "px;top:0;width:" + w + "px;height:" + h + "px;opacity:0;pointer-events:none;";
        document.body.appendChild(div);
        var map = null, timer = null, finished = false;
        var finish = function (result) {
            if (finished) return;
            finished = true;
            if (timer) clearTimeout(timer);
            try { if (map) map.remove(); } catch (err) { /* gone */ }
            if (div.parentNode) div.parentNode.removeChild(div);
            if (result && finishJob(request)) answer(cb, CODEC_SNAPSHOT_RESULT, result);
        };
        S.jobs[request].cancel = function () { finish(null); };
        try {
            map = new lib.Map({
                container: div, style: style, center: [o.longitude, o.latitude], zoom: o.zoom - 1,
                bearing: o.bearing !== undefined ? o.bearing : 0, pitch: clamp(o.tilt !== undefined ? o.tilt : 0, 0, 60),
                interactive: false, attributionControl: false, fadeDuration: 0, pixelRatio: 1,
                preserveDrawingBuffer: true, canvasContextAttributes: { preserveDrawingBuffer: true, antialias: true }
            });
        } catch (err) {
            finish(snapshotFailure(request, FAILED, "MapLibre could not create the snapshot map: " + (err && err.message ? err.message : err)));
            return;
        }
        timer = setTimeout(function () { finish(snapshotFailure(request, NETWORK, "maps_snapshot: the map did not finish loading in 30 s")); }, 30000);
        map.on("error", function (ev) {
            if (map.loaded()) return; // a tile failing after the style loaded still lets the picture finish
            var msg = ev && ev.error ? (ev.error.message || String(ev.error)) : "map error";
            finish(snapshotFailure(request, NETWORK, "maps_snapshot: " + msg));
        });
        map.once("load", function () {
            map.once("idle", function () {
                var out = document.createElement("canvas");
                out.width = w; out.height = h;
                var ctx = out.getContext("2d");
                var rgba;
                try {
                    ctx.drawImage(map.getCanvas(), 0, 0, w, h);
                    rgba = ctx.getImageData(0, 0, w, h).data;
                } catch (err) {
                    finish(snapshotFailure(request, FAILED, "maps_snapshot: could not read the picture (" + (err && err.message ? err.message : err) + ")"));
                    return;
                }
                if (S.snapshotCount >= MAX_SNAPSHOTS) {
                    finish(snapshotFailure(request, LIMIT_REACHED, "maps_snapshot: 32 snapshots are waiting for maps_snapshot_read / maps_snapshot_free"));
                    return;
                }
                S.snapshots[request] = { width: w, height: h, rgba: new Uint8Array(rgba.buffer.slice(0)) };
                S.snapshotCount++;
                finish({ request: request, error: OK, message: "", width: w, height: h, size: w * h * 4 });
            });
        });
    }

    // ------------------------------------------------------------------------------------------------------------
    // API (the names GameMaker calls: externalName in GMMaps.yy)
    // ------------------------------------------------------------------------------------------------------------

    var api = {};

    api.GMMaps_invocation_handler = function (ab, size) {
        if (queue.length === 0) return 0;
        var w = new Writer();
        var n = Math.min(queue.length, 65535);
        w.u8(TAG_ARRAY);
        w.u16(n);
        for (var i = 0; i < n; i++) w.raw(queue[i]);
        var u8 = new Uint8Array(ab);
        if (w.bytes.length > Math.min(size, u8.length)) return -w.bytes.length; // GML grows the buffer and asks again
        u8.set(w.bytes, 0);
        queue.splice(0, n);
        return w.bytes.length;
    };

    api.GMMaps_queue_buffer = function (ab, size) {
        queuedBuffers.push({ ab: ab instanceof ArrayBuffer ? ab : null, size: size | 0 });
        if (queuedBuffers.length > 16) queuedBuffers.shift();
        return 0;
    };

    api.maps_get_version = function () { return "GMMaps " + VERSION + " (MapLibre GL JS, HTML5)"; };
    api.maps_is_supported = function () { return webglSupported() ? 1 : 0; };
    api.maps_last_error = function () { return S.lastError; };

    api.maps_set_gui_size = function (width, height) {
        if (!finite(width) || !finite(height) || width < 0 || height < 0)
            return fail(INVALID_ARGUMENT, "maps_set_gui_size: width and height must be >= 0");
        S.guiW = width; S.guiH = height;
        refreshPermission();
        if (S.mapCount > 0) {
            updateScale();
            for (var id in S.maps) { layout(S.maps[id]); rescale(S.maps[id]); }
        }
        return ok();
    };

    api.maps_shutdown = function () {
        for (var id in S.maps) destroyEntry(S.maps[id]);
        S.maps = {}; S.mapCount = 0;
        var jobs = S.jobs;
        S.jobs = {}; S.jobCount = 0; S.geoQueue = [];
        Object.keys(jobs).forEach(function (k) {
            var j = jobs[k];
            if (j.cancel) { try { j.cancel(); } catch (err) { /* ignore */ } }
            if (j.kind === "snapshot") answer(j.cb, CODEC_SNAPSHOT_RESULT, snapshotFailure(+k, CANCELLED, "maps_shutdown"));
            else answer(j.cb, CODEC_GEOCODE_RESULT, geocodeFailure(+k, CANCELLED, "maps_shutdown"));
        });
        if (S.permissionCb) {
            var cb = S.permissionCb;
            S.permissionCb = null;
            answer(cb, CODEC_PERMISSION_RESULT, { status: S.permission, error: CANCELLED, message: "maps_shutdown" });
        }
        if (S.watchId !== null && geo()) geo().clearWatch(S.watchId);
        S.watchId = null;
        S.snapshots = {}; S.snapshotCount = 0;
        if (S.host && S.host.parentNode) S.host.parentNode.removeChild(S.host);
        S.host = null;
        return 0;
    };

    api.maps_create = function (ab) {
        var r = new Reader(ab);
        var x = r.f64(), y = r.f64(), width = r.f64(), height = r.f64();
        var o = r.opt(function () { return readOptions(this); }) || {};
        var cb = r.fn();
        var failCreate = function (code, msg) {
            fail(code, msg);
            var ev = makeEvent(EV_ERROR, 0);
            ev.error = code; ev.message = msg;
            answer(cb, CODEC_EVENT, ev);
            return code;
        };
        if (!finite(x) || !finite(y) || !finite(width) || !finite(height) || width <= 0 || height <= 0)
            return failCreate(INVALID_ARGUMENT, "maps_create: width and height must be > 0");
        var lat = o.latitude !== undefined ? o.latitude : 0, lon = o.longitude !== undefined ? o.longitude : 0;
        if (!validLat(lat) || !validLon(lon))
            return failCreate(INVALID_ARGUMENT, "maps_create: latitude must be -90..90 and longitude -180..180");
        if (!webglSupported()) return failCreate(UNSUPPORTED, "maps_create: this browser has no WebGL");
        var type = o.type !== undefined ? o.type : (o.style_url !== undefined ? T_CUSTOM : T_STANDARD);
        var problem = styleProblem(type, o.style_url, "maps_create");
        if (problem) return failCreate(type === T_SATELLITE || type === T_HYBRID || type === T_CUSTOM ? UNSUPPORTED : INVALID_ARGUMENT, problem);
        if (S.mapCount >= MAX_MAPS) return failCreate(LIMIT_REACHED, "maps_create: " + MAX_MAPS + " maps are already open");
        var h = host();
        if (!h) return failCreate(NO_VIEW, "maps_create: the page has no body yet");

        var minZoom = clamp(o.min_zoom !== undefined ? o.min_zoom : 0, 0, 22);
        var maxZoom = clamp(o.max_zoom !== undefined ? o.max_zoom : 22, minZoom, 22);
        var e = {
            id: S.nextMap++, cb: cb, gui: { x: x, y: y, w: width, h: height }, css: null,
            shown: o.visible !== undefined ? o.visible : true,
            type: type, styleUrl: o.style_url || "",
            minZoom: minZoom, maxZoom: maxZoom,
            cam: {
                lat: lat, lon: lon, zoom: clamp(o.zoom !== undefined ? o.zoom : 1, minZoom, maxZoom),
                bearing: o.bearing !== undefined ? o.bearing : 0, tilt: clamp(o.tilt !== undefined ? o.tilt : 0, 0, 60)
            },
            gestures: {
                scroll: o.scroll_gestures !== undefined ? o.scroll_gestures : true,
                zoom: o.zoom_gestures !== undefined ? o.zoom_gestures : true,
                rotate: o.rotate_gestures !== undefined ? o.rotate_gestures : true,
                tilt: o.tilt_gestures !== undefined ? o.tilt_gestures : true
            },
            controls: { compass: o.compass !== undefined ? o.compass : true, scale: o.scale_bar !== undefined ? o.scale_bar : false },
            markers: {}, shapes: {}, nextId: 1, layerIds: [], layersDirty: true, shapesDirty: true,
            map: null, ready: false, moveGesture: false, lastErrorAt: 0, longPressAt: 0, pressWasLong: false, markerClicked: false,
            showUser: false, follow: false, userMarker: null, programmaticTilt: false
        };
        e.div = document.createElement("div");
        e.div.className = "gmmaps-map";
        e.div.style.cssText = "position:absolute;pointer-events:auto;overflow:hidden;background:#e8e4dc;";
        e.div.style.display = e.shown ? "block" : "none";
        e.inner = document.createElement("div");
        e.inner.style.cssText = "position:absolute;left:0;top:0;width:100%;height:100%;";
        e.div.appendChild(e.inner);
        h.appendChild(e.div);
        S.maps[e.id] = e;
        S.mapCount++;
        updateScale();
        layout(e);
        startTicking();

        if (o.user_location) {
            refreshPermission();
            if (S.permission === PERM_GRANTED) { e.showUser = true; updateWatch(); }
        }
        withLibrary(function (lib, err) {
            if (!S.maps[e.id]) return;
            if (!lib) {
                var ev = makeEvent(EV_ERROR, e.id);
                ev.error = NETWORK; ev.message = err;
                send(e, ev);
                return;
            }
            createMapView(e, lib);
        });
        ok();
        return e.id;
    };

    api.maps_destroy = function (map) {
        var e = findMap(map, "maps_destroy");
        if (!e) return INVALID_HANDLE;
        destroyEntry(e);
        return ok();
    };

    api.maps_is_valid = function (map) { return S.maps[map | 0] ? 1 : 0; };

    api.maps_set_rect = function (map, x, y, width, height) {
        if (!finite(x) || !finite(y) || !finite(width) || !finite(height) || width <= 0 || height <= 0)
            return fail(INVALID_ARGUMENT, "maps_set_rect: width and height must be > 0");
        var e = findMap(map, "maps_set_rect");
        if (!e) return INVALID_HANDLE;
        e.gui = { x: x, y: y, w: width, h: height };
        updateScale();
        layout(e);
        return ok();
    };

    api.maps_set_visible = function (map, visible) {
        var e = findMap(map, "maps_set_visible");
        if (!e) return INVALID_HANDLE;
        e.shown = !!visible;
        e.div.style.display = e.shown ? "block" : "none";
        if (e.shown && e.map) e.map.resize();
        return ok();
    };

    api.maps_is_ready = function (map) { var e = S.maps[map | 0]; return e && e.ready ? 1 : 0; };

    function setCamera(e, c, duration, fn) {
        var cur = cameraOf(e);
        var lat = c.latitude !== undefined ? c.latitude : cur.latitude, lon = c.longitude !== undefined ? c.longitude : cur.longitude;
        var zoom = c.zoom !== undefined ? c.zoom : cur.zoom, bearing = c.bearing !== undefined ? c.bearing : cur.bearing;
        var tilt = c.tilt !== undefined ? c.tilt : cur.tilt;
        if (!validLat(lat) || !validLon(lon)) return fail(INVALID_ARGUMENT, fn + ": latitude must be -90..90 and longitude -180..180");
        if (!finite(zoom) || !finite(bearing) || !finite(tilt)) return fail(INVALID_ARGUMENT, fn + ": zoom, bearing and tilt must be numbers");
        zoom = clamp(zoom, e.minZoom, e.maxZoom);
        tilt = clamp(tilt, 0, 60);
        bearing = wrap360(bearing);
        if (!e.map) {
            e.cam = { lat: lat, lon: lon, zoom: zoom, bearing: bearing, tilt: tilt };
            return ok();
        }
        if (tilt > 0 && !e.gestures.tilt) { e.programmaticTilt = true; e.map.setMaxPitch(60); }
        var target = { center: [lon, lat], zoom: zoom - 1, bearing: bearing, pitch: tilt };
        if (duration > 0) { target.duration = duration; e.map.easeTo(target); }
        else e.map.jumpTo(target);
        return ok();
    }

    api.maps_set_camera = function (ab) {
        var r = new Reader(ab);
        var map = r.i32(), cam = readCamera(r), duration = r.i32();
        var e = findMap(map, "maps_set_camera");
        if (!e) return INVALID_HANDLE;
        return setCamera(e, cam, duration, "maps_set_camera");
    };

    api.maps_get_camera = function (map, rab, rsize) {
        var e = findMap(map, "maps_get_camera");
        writeTo(rab, rsize, function (w) {
            if (!e) { w.bool(false); return; }
            var c = cameraOf(e);
            w.bool(true);
            w.bool(true); w.f64(c.latitude);
            w.bool(true); w.f64(c.longitude);
            w.bool(true); w.f64(c.zoom);
            w.bool(true); w.f64(c.bearing);
            w.bool(true); w.f64(c.tilt);
        });
        if (e) ok();
        return 0;
    };

    api.maps_fit_bounds = function (map, south, west, north, east, padding, duration) {
        if (!validLat(south) || !validLat(north) || !validLon(west) || !validLon(east) || south > north || !finite(padding) || padding < 0)
            return fail(INVALID_ARGUMENT, "maps_fit_bounds: needs south <= north, valid longitudes and padding >= 0");
        var e = findMap(map, "maps_fit_bounds");
        if (!e) return INVALID_HANDLE;
        if (east < west) east += 360; // crosses the 180th meridian
        if (!e.map) {
            // Before the map exists: centre on the box and pick the zoom that fits it
            var w = Math.max(1, e.gui.w * S.scale.x - 2 * padding * S.scale.x), h = Math.max(1, e.gui.h * S.scale.y - 2 * padding * S.scale.y);
            var latC = (south + north) / 2, lonC = wrapLon((west + east) / 2);
            var mercY = function (lat) { var s = Math.sin(lat * Math.PI / 180); return Math.log((1 + s) / (1 - s)) / (4 * Math.PI); };
            var dx = (east - west) / 360, dy = Math.abs(mercY(clamp(north, -85, 85)) - mercY(clamp(south, -85, 85)));
            var z = Math.min(Math.log2(w / 256 / Math.max(dx, 1e-9)), Math.log2(h / 256 / Math.max(dy, 1e-9)));
            e.cam.lat = latC; e.cam.lon = lonC; e.cam.zoom = clamp(z, e.minZoom, e.maxZoom);
            return ok();
        }
        var pad = { top: padding * S.scale.y, bottom: padding * S.scale.y, left: padding * S.scale.x, right: padding * S.scale.x };
        try {
            e.map.fitBounds([[west, south], [east, north]], { padding: pad, duration: duration > 0 ? duration : 0,
                                                           bearing: e.map.getBearing(), pitch: e.map.getPitch() });
        } catch (err) {
            return fail(INVALID_ARGUMENT, "maps_fit_bounds: the padding leaves no room for the box");
        }
        return ok();
    };

    api.maps_set_zoom_limits = function (map, minZoom, maxZoom) {
        if (!finite(minZoom) || !finite(maxZoom) || minZoom < 0 || maxZoom > 22 || minZoom > maxZoom)
            return fail(INVALID_ARGUMENT, "maps_set_zoom_limits: needs 0 <= min_zoom <= max_zoom <= 22");
        var e = findMap(map, "maps_set_zoom_limits");
        if (!e) return INVALID_HANDLE;
        e.minZoom = minZoom; e.maxZoom = maxZoom;
        e.cam.zoom = clamp(e.cam.zoom, minZoom, maxZoom);
        if (e.map) { e.map.setMinZoom(minZoom - 1); e.map.setMaxZoom(maxZoom - 1); }
        return ok();
    };

    function setStyle(e, type, url, fn) {
        var problem = styleProblem(type, url, fn);
        if (problem) return fail(type === T_SATELLITE || type === T_HYBRID ? UNSUPPORTED : INVALID_ARGUMENT, problem);
        e.type = type;
        if (type === T_CUSTOM) e.styleUrl = url;
        if (e.map) e.map.setStyle(styleFor(type, e.styleUrl), { diff: false });
        return ok();
    }

    api.maps_set_type = function (ab) {
        var r = new Reader(ab);
        var map = r.i32(), type = r.i32();
        var e = findMap(map, "maps_set_type");
        if (!e) return INVALID_HANDLE;
        return setStyle(e, type, e.styleUrl, "maps_set_type");
    };

    api.maps_set_style_url = function (map, url) {
        var e = findMap(map, "maps_set_style_url");
        if (!e) return INVALID_HANDLE;
        url = String(url == null ? "" : url).trim();
        if (!url) return fail(INVALID_ARGUMENT, "maps_set_style_url: empty url");
        return setStyle(e, T_CUSTOM, url, "maps_set_style_url");
    };

    api.maps_set_gestures = function (map, scroll, zoom, rotate, tilt) {
        var e = findMap(map, "maps_set_gestures");
        if (!e) return INVALID_HANDLE;
        e.gestures = { scroll: !!scroll, zoom: !!zoom, rotate: !!rotate, tilt: !!tilt };
        applyGestures(e);
        return ok();
    };

    api.maps_set_controls = function (map, compass, scaleBar) {
        var e = findMap(map, "maps_set_controls");
        if (!e) return INVALID_HANDLE;
        e.controls = { compass: !!compass, scale: !!scaleBar };
        applyControls(e);
        return ok();
    };

    api.maps_set_user_location = function (map, show, follow) {
        var e = findMap(map, "maps_set_user_location");
        if (!e) return INVALID_HANDLE;
        if (!show) {
            e.showUser = false; e.follow = false;
            removeUserDot(e);
            updateWatch();
            return ok();
        }
        refreshPermission();
        if (S.permission !== PERM_GRANTED)
            return fail(PERMISSION_DENIED, "maps_set_user_location: no location permission (maps_location_permission_request)");
        e.showUser = true;
        e.follow = !!follow;
        updateWatch();
        if (S.lastFix) updateUserDot(e, S.lastFix);
        return ok();
    };

    api.maps_gui_to_world = function (ab, len, rab, rsize) {
        var r = new Reader(ab);
        var map = r.i32(), x = r.f64(), y = r.f64();
        var e = findMap(map, "maps_gui_to_world"), p;
        if (!e) p = pointFailure(INVALID_HANDLE);
        else if (!finite(x) || !finite(y)) p = pointFailure(fail(INVALID_ARGUMENT, "maps_gui_to_world: x and y must be numbers"));
        else if (!e.map) p = pointFailure(fail(FAILED, "maps_gui_to_world: the map is still loading (wait for the Ready event)"));
        else {
            var px = (x - e.gui.x) * S.scale.x, py = (y - e.gui.y) * S.scale.y;
            var ll = e.map.unproject([px, py]);
            p = { error: OK, latitude: ll.lat, longitude: wrapLon(ll.lng), x: x, y: y,
                  visible: px >= 0 && py >= 0 && px <= e.css.w && py <= e.css.h };
            ok();
        }
        writeTo(rab, rsize, function (w) { putPoint(w, p); });
        return 0;
    };

    api.maps_world_to_gui = function (ab, len, rab, rsize) {
        var r = new Reader(ab);
        var map = r.i32(), lat = r.f64(), lon = r.f64();
        var e = findMap(map, "maps_world_to_gui"), p;
        if (!e) p = pointFailure(INVALID_HANDLE);
        else if (!validLat(lat) || !validLon(lon)) p = pointFailure(fail(INVALID_ARGUMENT, "maps_world_to_gui: latitude must be -90..90 and longitude -180..180"));
        else if (!e.map) p = pointFailure(fail(FAILED, "maps_world_to_gui: the map is still loading (wait for the Ready event)"));
        else {
            var q = e.map.project([lon, lat]);
            var g = guiFromPoint(e, q);
            p = { error: OK, latitude: lat, longitude: lon, x: g.x, y: g.y,
                  visible: q.x >= 0 && q.y >= 0 && q.x <= e.css.w && q.y <= e.css.h };
            ok();
        }
        writeTo(rab, rsize, function (w) { putPoint(w, p); });
        return 0;
    };

    // --- markers

    function findMarker(e, id, fn) {
        var m = e.markers[id | 0];
        if (!m) fail(INVALID_HANDLE, fn + ": no marker " + id + " on map " + e.id);
        return m;
    }

    api.maps_marker_add = function (ab) {
        var r = new Reader(ab);
        var map = r.i32(), o = readMarker(r);
        var e = findMap(map, "maps_marker_add");
        if (!e) return INVALID_HANDLE;
        if (o.latitude === undefined || o.longitude === undefined)
            return fail(INVALID_ARGUMENT, "maps_marker_add: latitude and longitude are required");
        var m = { id: e.nextId, lat: 0, lon: 0, title: "", color: 0x0000FF, alpha: 1, rotation: 0, flat: false, anchorX: 0.5,
                  anchorY: 1, zIndex: 0, shown: true, image: null, imageScale: 1, marker: null };
        var err = applyMarkerFields(m, o);
        if (err) return fail(INVALID_ARGUMENT, "maps_marker_add: " + err);
        e.nextId++;
        e.markers[m.id] = m;
        attachMarker(e, m);
        ok();
        return m.id;
    };

    api.maps_marker_update = function (ab) {
        var r = new Reader(ab);
        var map = r.i32(), id = r.i32(), o = readMarker(r);
        var e = findMap(map, "maps_marker_update");
        if (!e) return INVALID_HANDLE;
        var m = findMarker(e, id, "maps_marker_update");
        if (!m) return INVALID_HANDLE;
        var err = applyMarkerFields(m, o);
        if (err) return fail(INVALID_ARGUMENT, "maps_marker_update: " + err);
        if (m.marker) { m.marker.setLngLat([m.lon, m.lat]); styleMarker(e, m); }
        return ok();
    };

    api.maps_marker_set_position = function (map, id, lat, lon) {
        if (!validLat(lat) || !validLon(lon))
            return fail(INVALID_ARGUMENT, "maps_marker_set_position: latitude must be -90..90 and longitude -180..180");
        var e = findMap(map, "maps_marker_set_position");
        if (!e) return INVALID_HANDLE;
        var m = findMarker(e, id, "maps_marker_set_position");
        if (!m) return INVALID_HANDLE;
        m.lat = lat; m.lon = lon;
        if (m.marker) m.marker.setLngLat([lon, lat]);
        return ok();
    };

    api.maps_marker_set_image = function (ab) {
        var r = new Reader(ab);
        var map = r.i32(), id = r.i32(), buf = takeBuffer(), offset = r.i32(), width = r.i32(), height = r.i32(), scale = r.f64();
        if (width <= 0 || height <= 0 || width > 1024 || height > 1024 || offset < 0 || !(scale > 0) || !finite(scale))
            return fail(INVALID_ARGUMENT, "maps_marker_set_image: needs 1..1024 pixels per side, offset >= 0 and scale > 0");
        var need = width * height * 4;
        var avail = buf.ab ? Math.min(buf.size, buf.ab.byteLength) : 0;
        if (!buf.ab || offset + need > avail)
            return fail(INVALID_ARGUMENT, "maps_marker_set_image: the buffer holds fewer than width * height * 4 bytes after offset");
        var e = findMap(map, "maps_marker_set_image");
        if (!e) return INVALID_HANDLE;
        var m = findMarker(e, id, "maps_marker_set_image");
        if (!m) return INVALID_HANDLE;
        // Copy the pixels now: the GameMaker buffer may change after this call returns
        var canvas = document.createElement("canvas");
        canvas.width = width; canvas.height = height;
        var ctx = canvas.getContext("2d");
        var img = ctx.createImageData(width, height);
        img.data.set(new Uint8Array(buf.ab, offset, need));
        ctx.putImageData(img, 0, 0);
        m.image = { canvas: canvas, width: width, height: height };
        m.imageScale = scale;
        styleMarker(e, m);
        return ok();
    };

    api.maps_marker_clear_image = function (map, id) {
        var e = findMap(map, "maps_marker_clear_image");
        if (!e) return INVALID_HANDLE;
        var m = findMarker(e, id, "maps_marker_clear_image");
        if (!m) return INVALID_HANDLE;
        if (m.image) { m.image = null; m.pinColor = null; styleMarker(e, m); }
        return ok();
    };

    api.maps_marker_remove = function (map, id) {
        var e = findMap(map, "maps_marker_remove");
        if (!e) return INVALID_HANDLE;
        var m = findMarker(e, id, "maps_marker_remove");
        if (!m) return INVALID_HANDLE;
        removeMarkerView(m);
        delete e.markers[m.id];
        return ok();
    };

    // --- shapes

    function findShape(e, id, fn) {
        var s = e.shapes[id | 0];
        if (!s) fail(INVALID_HANDLE, fn + ": no shape " + id + " on map " + e.id);
        return s;
    }

    function addPointsShape(ab, kind, minPoints, fn) {
        var r = new Reader(ab);
        var map = r.i32(), points = r.f64s(), style = r.opt(function () { return readStyle(this); });
        var pts = readPoints(points, minPoints, fn);
        if (!pts) return INVALID_ARGUMENT;
        var e = findMap(map, fn);
        if (!e) return INVALID_HANDLE;
        var s = newShape(e, kind);
        s.pts = pts;
        return addShape(e, s, style);
    }
    api.maps_polyline_add = function (ab) { return addPointsShape(ab, 0, 2, "maps_polyline_add"); };
    api.maps_polygon_add = function (ab) { return addPointsShape(ab, 1, 3, "maps_polygon_add"); };

    api.maps_circle_add = function (ab) {
        var r = new Reader(ab);
        var map = r.i32(), lat = r.f64(), lon = r.f64(), radius = r.f64(), style = r.opt(function () { return readStyle(this); });
        if (!validLat(lat) || !validLon(lon) || !finite(radius) || radius <= 0)
            return fail(INVALID_ARGUMENT, "maps_circle_add: needs a valid latitude / longitude and radius > 0");
        var e = findMap(map, "maps_circle_add");
        if (!e) return INVALID_HANDLE;
        var s = newShape(e, 2);
        s.lat = lat; s.lon = lon; s.radius = radius;
        return addShape(e, s, style);
    };

    api.maps_shape_set_points = function (ab) {
        var r = new Reader(ab);
        var map = r.i32(), id = r.i32(), points = r.f64s();
        var e = findMap(map, "maps_shape_set_points");
        if (!e) return INVALID_HANDLE;
        var s = findShape(e, id, "maps_shape_set_points");
        if (!s) return INVALID_HANDLE;
        if (s.kind === 2) return fail(INVALID_ARGUMENT, "maps_shape_set_points: shape is a circle (use maps_circle_set)");
        var pts = readPoints(points, s.kind === 1 ? 3 : 2, "maps_shape_set_points");
        if (!pts) return INVALID_ARGUMENT;
        s.pts = pts;
        e.shapesDirty = true;
        return ok();
    };

    api.maps_circle_set = function (map, id, lat, lon, radius) {
        if (!validLat(lat) || !validLon(lon) || !finite(radius) || radius <= 0)
            return fail(INVALID_ARGUMENT, "maps_circle_set: needs a valid latitude / longitude and radius > 0");
        var e = findMap(map, "maps_circle_set");
        if (!e) return INVALID_HANDLE;
        var s = findShape(e, id, "maps_circle_set");
        if (!s) return INVALID_HANDLE;
        if (s.kind !== 2) return fail(INVALID_ARGUMENT, "maps_circle_set: shape is not a circle");
        s.lat = lat; s.lon = lon; s.radius = radius;
        e.shapesDirty = true;
        return ok();
    };

    api.maps_shape_set_style = function (ab) {
        var r = new Reader(ab);
        var map = r.i32(), id = r.i32(), style = readStyle(r);
        var e = findMap(map, "maps_shape_set_style");
        if (!e) return INVALID_HANDLE;
        var s = findShape(e, id, "maps_shape_set_style");
        if (!s) return INVALID_HANDLE;
        if (readStyleInto(s, style)) e.layersDirty = true;
        e.shapesDirty = true;
        return ok();
    };

    api.maps_shape_remove = function (map, id) {
        var e = findMap(map, "maps_shape_remove");
        if (!e) return INVALID_HANDLE;
        var s = findShape(e, id, "maps_shape_remove");
        if (!s) return INVALID_HANDLE;
        delete e.shapes[s.id];
        e.layersDirty = true;
        e.shapesDirty = true;
        return ok();
    };

    api.maps_clear = function (map) {
        var e = findMap(map, "maps_clear");
        if (!e) return INVALID_HANDLE;
        for (var id in e.markers) removeMarkerView(e.markers[id]);
        e.markers = {};
        e.shapes = {};
        e.layersDirty = true;
        e.shapesDirty = true;
        return ok();
    };

    // --- location permission

    api.maps_location_permission_status = function () {
        refreshPermission();
        return S.permission;
    };

    api.maps_location_permission_request = function (ab) {
        var r = new Reader(ab);
        var cb = r.fn();
        refreshPermission();
        if (S.permissionCb) {
            var err = fail(BUSY, "maps_location_permission_request: a question is already open");
            answer(cb, CODEC_PERMISSION_RESULT, { status: S.permission, error: err, message: S.lastError });
            return err;
        }
        if (!geoAllowed()) {
            var e2 = fail(UNSUPPORTED, "maps_location_permission_request: the page has no geolocation (it needs https or localhost)");
            answer(cb, CODEC_PERMISSION_RESULT, { status: PERM_RESTRICTED, error: e2, message: S.lastError });
            return e2;
        }
        if (S.permission === PERM_GRANTED || S.permission === PERM_DENIED) {
            answer(cb, CODEC_PERMISSION_RESULT, { status: S.permission, error: OK, message: "" });
            return ok();
        }
        // Browsers ask when the page first wants a position
        S.permissionCb = cb;
        geo().getCurrentPosition(function (pos) {
            S.permission = PERM_GRANTED;
            S.lastFix = { lat: pos.coords.latitude, lon: pos.coords.longitude, acc: finite(pos.coords.accuracy) ? pos.coords.accuracy : -1 };
            var c = S.permissionCb;
            S.permissionCb = null;
            if (c) answer(c, CODEC_PERMISSION_RESULT, { status: PERM_GRANTED, error: OK, message: "" });
        }, function (err) {
            // Only PERMISSION_DENIED means no; a timeout or no fix still means the player said yes
            if (err && err.code === 1) S.permission = PERM_DENIED;
            else S.permission = PERM_GRANTED;
            var c = S.permissionCb;
            S.permissionCb = null;
            if (c) answer(c, CODEC_PERMISSION_RESULT, { status: S.permission, error: OK, message: err && err.code !== 1 ? (err.message || "") : "" });
        }, { enableHighAccuracy: false, timeout: 60000, maximumAge: Infinity });
        return ok();
    };

    // --- geocoding

    api.maps_geocode = function (ab) {
        var r = new Reader(ab);
        var address = r.str().trim(), maxResults = r.i32(), cb = r.fn();
        if (!address) {
            var err = fail(INVALID_ARGUMENT, "maps_geocode: empty address");
            answer(cb, CODEC_GEOCODE_RESULT, geocodeFailure(0, err, S.lastError));
            return err;
        }
        var limit = maxResults <= 0 ? 5 : Math.min(maxResults, 20);
        var url = geocoderBase() + "/search?format=jsonv2&addressdetails=1&limit=" + limit +
            "&accept-language=" + encodeURIComponent(lang()) + "&q=" + encodeURIComponent(address);
        return startGeocode(url, maxResults, cb, "maps_geocode");
    };

    api.maps_reverse_geocode = function (ab) {
        var r = new Reader(ab);
        var lat = r.f64(), lon = r.f64(), maxResults = r.i32(), cb = r.fn();
        if (!validLat(lat) || !validLon(lon)) {
            var err = fail(INVALID_ARGUMENT, "maps_reverse_geocode: latitude must be -90..90 and longitude -180..180");
            answer(cb, CODEC_GEOCODE_RESULT, geocodeFailure(0, err, S.lastError));
            return err;
        }
        var url = geocoderBase() + "/reverse?format=jsonv2&addressdetails=1&accept-language=" + encodeURIComponent(lang()) +
            "&lat=" + lat + "&lon=" + lon;
        return startGeocode(url, maxResults, cb, "maps_reverse_geocode");
    };

    // --- snapshots

    api.maps_snapshot = function (ab) {
        var r = new Reader(ab);
        var o = readSnapshotOptions(r), cb = r.fn();
        var failNow = function (code, msg) {
            fail(code, msg);
            answer(cb, CODEC_SNAPSHOT_RESULT, snapshotFailure(0, code, msg));
            return code;
        };
        if (!validLat(o.latitude) || !validLon(o.longitude) || !finite(o.zoom) || o.zoom < 0 || o.zoom > 22)
            return failNow(INVALID_ARGUMENT, "maps_snapshot: needs a valid latitude / longitude and zoom 0..22");
        if (o.width < 1 || o.height < 1 || o.width > MAX_IMAGE_SIDE || o.height > MAX_IMAGE_SIDE)
            return failNow(INVALID_ARGUMENT, "maps_snapshot: width and height must be 1..2048");
        var type = o.type !== undefined ? o.type : (o.style_url !== undefined ? T_CUSTOM : T_STANDARD);
        var problem = styleProblem(type, o.style_url, "maps_snapshot");
        if (problem) return failNow(type >= T_SATELLITE && type <= T_CUSTOM ? UNSUPPORTED : INVALID_ARGUMENT, problem);
        if (!webglSupported()) return failNow(UNSUPPORTED, "maps_snapshot: this browser has no WebGL");
        if (S.snapshotCount >= MAX_SNAPSHOTS)
            return failNow(LIMIT_REACHED, "maps_snapshot: 32 snapshots are waiting for maps_snapshot_read / maps_snapshot_free");
        if (S.jobCount >= MAX_PENDING) return failNow(BUSY, "maps_snapshot: too many requests running");
        if (!document.body) return failNow(NO_VIEW, "maps_snapshot: the page has no body yet");
        var request = nextRequestId();
        S.jobs[request] = { kind: "snapshot", cb: cb, cancel: null };
        S.jobCount++;
        var style = styleFor(type, o.style_url);
        withLibrary(function (lib, err) {
            if (!S.jobs[request]) return; // shut down meanwhile
            if (!lib) {
                if (finishJob(request)) answer(cb, CODEC_SNAPSHOT_RESULT, snapshotFailure(request, NETWORK, err));
                return;
            }
            runSnapshot(o, request, cb, lib, style);
        });
        ok();
        return request;
    };

    api.maps_snapshot_read = function (ab) {
        var r = new Reader(ab);
        var request = r.i32(), buf = takeBuffer(), offset = r.i32();
        var snap = S.snapshots[request];
        if (!snap) return fail(INVALID_HANDLE, "maps_snapshot_read: no finished snapshot with id " + request);
        if (!buf.ab || offset < 0) return fail(INVALID_ARGUMENT, "maps_snapshot_read: bad buffer or offset");
        var need = snap.rgba.length, avail = Math.min(buf.size, buf.ab.byteLength);
        if (offset + need > avail)
            return fail(INVALID_ARGUMENT, "maps_snapshot_read: the buffer needs " + need + " bytes after the offset (width * height * 4)");
        new Uint8Array(buf.ab, offset, need).set(snap.rgba);
        delete S.snapshots[request];
        S.snapshotCount--;
        ok();
        return need;
    };

    api.maps_snapshot_free = function (request) {
        if (!S.snapshots[request | 0]) return fail(INVALID_HANDLE, "maps_snapshot_free: no finished snapshot with id " + request);
        delete S.snapshots[request | 0];
        S.snapshotCount--;
        return ok();
    };

    // The names GameMaker calls (externalName in GMMaps.yy)
    var root = (typeof window !== "undefined") ? window : this;
    Object.keys(api).forEach(function (k) { root["__EXT_NATIVE__" + k] = api[k]; });
})();
