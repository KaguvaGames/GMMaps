# GMMaps

Native maps for GameMaker: a real map view over the game, with camera control, map styles, markers (pins or your own
sprites), polylines, polygons, circles, the user-location dot, tap / long-press / marker / shape / camera events,
geocoding and reverse geocoding, and map snapshots into a buffer or sprite. One `maps_*` API on every platform.

| Platform | Map engine | Key needed | Built | Autotest |
|---|---|---|---|---|
| iOS | Apple MapKit | no | xcframework (device arm64 + simulator) | **98 passed** on a real iPhone 13, iOS 27.2 (2026-12-13). Not in the iOS 27 simulator: it needs UIScene, which the 2024.14 runner lacks |
| macOS | Apple MapKit | no | universal dylib (arm64 + x86_64) | **98 passed** (YoYo runner on the Mac mini) |
| Android | MapLibre Native 13.8.0 (`org.maplibre.gl:android-sdk-opengl`) | no | APK (arm64, runtime 2024.14.4.268) | **98 passed** on an Android 15 arm64 emulator (2026-12-12); **100 passed** on a real Pixel 9, Android 17 (2026-12-23): OpenFreeMap tiles and Android's Geocoder over the internet |
| HTML5 | MapLibre GL JS 5.24.1 (loaded from a CDN on first use) | no | yes | **98 passed** in headless Edge, plus taps, long press, marker and shape taps |
| Windows | none: every call answers `MapsError.Unsupported` | – | DLL (VS 2022) | **13 passed** (the Unsupported paths) |
| Linux | none (same stub) | – | not built yet | not run |

**Never tried:** touch gestures (pan, pinch, rotate) and the location permission request with a real user-location dot on
a real phone; Nominatim on a phone (the Pixel used its own Geocoder); Linux.

## When to use it

**A good choice for:**

- Showing a real street map inside the game with pins, lines, areas and address search, on iOS, macOS, Android and the web.
- Maps without an API key or a billing account: it uses Apple's maps, or free OpenStreetMap maps on Android and the web.

**Better with something else:**

- A fixed area or an invented world: a sprite or a tilemap works offline and the game can draw over it. This map always lies on top.
- Windows and Linux games: there is no map there, every call answers Unsupported.
- Only needing the position or a distance, with no map on screen: GMLocation is enough.

## Why MapLibre on Android (and not Google Maps)

Google's Maps SDK needs an API key tied to a Google Cloud billing account, and every game would have to bring its own.
MapLibre Native is open source (BSD), needs no key and no account, and draws the same vector styles as the HTML5
version, so a game looks the same on Android and in a browser. The default tiles come from
[OpenFreeMap](https://openfreemap.org) (OpenStreetMap data, free, no key, no request limit). Any MapLibre style URL
works instead (your own tile server, MapTiler, Stadia...), through the extension options or `maps_set_style_url`.

If a game really needs Google Maps on Android, that would be a separate backend that reads a key from an extension
option the game sets; GMMaps does not ship one and never contains a key.

## Quick start

```gml
// Create (any object)
maps_set_gui_size(display_get_gui_width(), display_get_gui_height());   // positions below are GUI coordinates

var _opts = new MapsOptions();
_opts.latitude = 48.8584;
_opts.longitude = 2.2945;
_opts.zoom = 15;

events = { pins: 0 };
map = maps_create(40, 80, 600, 400, _opts, method(events, function(_e)
{
    switch (_e.type)
    {
        case MapsEventType.Ready:     show_debug_message("map ready"); break;
        case MapsEventType.Tap:       pins++; break;                    // _e.latitude, _e.longitude, _e.x, _e.y
        case MapsEventType.MarkerTap: show_debug_message($"marker {_e.marker}"); break;
        case MapsEventType.Error:     show_debug_message($"map error {_e.error}: {_e.message}"); break;
    }
}));
if (map < 0) show_debug_message("no map: " + maps_last_error());

var _pin = new MapsMarker();
_pin.latitude = 48.8584;
_pin.longitude = 2.2945;
_pin.title = "Eiffel Tower";
maps_marker_add(map, _pin);

maps_circle_add(map, 48.8584, 2.2945, 300);                  // metres; default style: blue outline, light blue fill

// Clean Up
maps_destroy(map);
```

Bind callbacks to a **struct** (`method(struct, fn)`), not to an instance: an event queued just before
`maps_destroy` can still arrive on the next frame, and a destroyed instance would make it fail.

Geocoding (every request answers its callback exactly once, also on failure):

```gml
maps_geocode("Eiffel Tower, Paris", 5, function(_r)
{
    if (_r.error != MapsError.Ok) { show_debug_message($"geocode: {_r.message}"); exit; }
    var _p = _r.places[0];
    show_debug_message($"{_p.formatted} at {_p.latitude}, {_p.longitude}");
});
```

A snapshot into a sprite (no map view needed): see `maps_snapshot_to_sprite` in `scripts/GMMaps_tools`.

## Conventions

- **Coordinates**: latitude / longitude in degrees (WGS 84), the same as GMLocation. Distances in metres.
- **Zoom**: the web-map zoom (0 = the whole world in 256 points, +1 = twice as close), the same number on every
  platform. MapLibre counts one less internally; GMMaps converts.
- **Bearing**: degrees clockwise from north. **Tilt**: degrees from straight down, 0..60.
- **Screen positions** are GUI coordinates once you call `maps_set_gui_size`; call it again when the GUI size changes
  and every open map moves and resizes.
- **Colours** are GameMaker colours (`c_red`, `make_colour_rgb`) with a separate alpha 0..1.
- **Results**: functions that change something return a `MapsError` (`Ok` = 0); `maps_create` returns a handle (> 0)
  or a negative `MapsError`. `maps_last_error()` explains the last failure in words.
- **Events** arrive on the game thread at the start of a later frame (ExtensionCore's queue), never as async events.

The map is a native view: it is drawn **above** everything the game draws and takes the touches inside its rectangle.
Draw your HUD around it, or hide the map (`maps_set_visible`) while a menu is open.

## Extension options

| Option | Default | What it does |
|---|---|---|
| `style_standard` / `style_muted` / `style_dark` | OpenFreeMap Liberty / Positron / Dark | MapLibre style URLs for those `MapsType`s (Android, HTML5) |
| `style_satellite` / `style_hybrid` | empty | There is no free keyless aerial imagery: empty means `Satellite` / `Hybrid` answer `Unsupported` on Android and HTML5. iOS and macOS use Apple's imagery. |
| `geocoder_url` | `https://nominatim.openstreetmap.org` | Nominatim server for HTML5, and for Android devices without a system geocoder (or always on Android, when set to a server other than the public one) |
| `maplibre_js_url` / `maplibre_css_url` | unpkg, maplibre-gl 5.24.1 | Where the browser loads MapLibre GL JS from; host your own copy for offline or strict sites |
| `ios_location` / `ios_location_text` | on / "This game shows where you are on the map." | Adds `NSLocationWhenInUseUsageDescription`; turn it off when GMLocation already adds it |
| `android_location` | on | Adds the coarse and fine location permissions (needed for the user-location dot) |

**Usage policies.** The public Nominatim server allows one request a second and no heavy use
([policy](https://operations.osmfoundation.org/policies/nominatim/)); GMMaps spaces its requests 1.1 s apart and sends
an identifying User-Agent where the platform lets it. For a busy game, point `geocoder_url` at your own server or a
paid one. Keep the map's attribution visible: OpenStreetMap's licence requires it (GMMaps never hides it).
Small `maps_snapshot` pictures on Android (256 x 192, for example) have no room for it: draw "© OpenStreetMap, OpenFreeMap" beside them yourself.

## Platform notes

- **Android**: the map is a MapLibre `MapView` in texture mode inside a layout over GameMaker's view; markers are
  Android views. Geocoding uses Android's `Geocoder` when the device has one, else Nominatim. MapLibre Native for
  Android has no scale-bar widget: `scale_bar` is accepted and not drawn. The location dot uses `LocationManager`
  (GPS and network providers), so it also works on devices without Google Play services. Needs Android 6 (API 23).
- **HTML5**: MapLibre GL JS is loaded the first time a map or snapshot is made. The map is a `div` over the game canvas
  that follows the canvas when the page resizes. Location needs https (or localhost). Two ExtensionCore HTML5 bugs are
  patched by `tools/sync_yy.py` (see [TESTING.md](TESTING.md)).
- **iOS / macOS**: MapKit. `maps_set_style_url` answers `Unsupported` (MapKit has no style URLs); Satellite and Hybrid
  work. Geocoding uses `CLGeocoder`.
- **Windows / Linux**: no map view; every call answers `Unsupported`, and async calls still answer their callback.

## Building

The extension is generated with **extgen** from `extensions/GMMaps/source/spec.gmidl`; only `spec.gmidl`, `src/`, the
Android `GMMaps.java`, the HTML5 `GMMaps.js` and the demo are written by hand. **After every extgen run, run
`python tools/sync_yy.py`**: it restores the extension options, the iOS / Android injections, the HTML5 file entry and
the HTML5 fixes in the generated GML.

| Target | How |
|---|---|
| Windows DLL | `tools/windows/build.ps1` (CMake preset `win-x64-release`) |
| macOS dylib + autotest | `bash tools/mac/run_autotest.sh` on the Mac |
| iOS xcframework + simulator autotest | `bash tools/mac/ios_sim.sh` on the Mac (preset `ios-xcframework-native-release`) |
| Android demo APK | `powershell -ExecutionPolicy Bypass -File tools\build_android.ps1` |
| HTML5 | Igor `-- HTML5 zip`, then open `index.html?maps_autotest=1` |

## Demo

`source/GMMaps_gml` is a demo project: a menu with a map page (camera, types, gestures, user location), a markers and
shapes page (pins, a sprite marker, lines, areas, taps), a geocoding and snapshot page, and the self-test. Start it with
`-maps_autotest` (or `GMMAPS_AUTOTEST=1`, or `?maps_autotest=1` in a browser) to run the self-test unattended; it writes
`gmmaps_autotest_log.txt` to the save folder and ends the game.

## Support

GMMaps is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

GMMaps: free to use, also in games you sell. Your game's credits must say "Uses GMMaps by Kaguva Games". See [LICENSE](LICENSE).
