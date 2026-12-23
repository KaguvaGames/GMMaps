# Testing GMMaps

State on 2026-12-09, GameMaker runtime 2024.14.4.268.

## What ran, and what passed

| Platform | Machine | Result |
|---|---|---|
| HTML5 | laptop, headless Edge (CDP) | **98 passed, 0 failed**. Also by hand through CDP: tap, long press (held 1.2 s), marker tap and shape tap events, the sprite marker drawn and turned along its route, the snapshot turned into a sprite. |
| macOS | Mac mini, YoYo runner (VM) | **98 passed, 0 failed** (Apple MapKit, CLGeocoder, MKMapSnapshotter) |
| Windows | Windows PC, runner (VM) | **13 passed, 0 failed**: the stub answers `Unsupported` everywhere and every async callback runs once |
| iOS | iPhone 13, iOS 27.2 | **98 of 98** (2026-12-13). The iOS 27 simulator can't run GameMaker 2024.14 games: it requires the UIScene lifecycle |
| Android emulator, online autostart build (`-AutoTest`) | 100 / 100 | 2026-12-23: the whole self-test with the internet (OpenFreeMap tiles, Android's Geocoder), started by itself. |
| Pixel 9 (real), online | 100 / 100 | 2026-12-23, Android 17, `-AutoTest` build: real OpenFreeMap tiles, Android's Geocoder found the Eiffel Tower and its address, snapshot from real tiles. |
| Pixel 9 (real), offline | 90 / 90 | 2026-12-22, Android 17, phone test build (`tools/build_android.ps1 -Phone`): the self-test starts by itself, the map style is `tools/android_offline_style.json` inside the APK (no internet), geocoding is not tried. It also checks that no `maps_*` call freezes a frame: while Android starts, rotates or resumes the app, its main thread waits for the game's frame, and a call made in that frame now answers `Failed` at once (call again later) instead of waiting 5 s (seen once on the emulator before the fix). |
| Android | 98 / 98 | 2026-12-12, Android 15 arm64 emulator on the Mac mini, runtime 2024.14.4.268. The first run failed "CameraIdle event carries the camera": MapLibre's compass reports "camera idle" when its fade-out ends, even in the middle of an animated move. `GMMaps.java` now takes the end of an animated move from its own callback. Touch gestures and a real phone are not tested; in the same way, a finger move that starts while the compass is fading may still get its CameraIdle early. |
| Linux | – | Not built (waits for the Ubuntu VM) |

The self-test (`objects/obj_maps_tests`) checks every function's argument errors and handles, the Ready event, camera
set / get / animate with CameraStarted and CameraIdle (gesture false), GUI <-> world conversion, markers (add, update,
move, sprite image, rotation, flat, remove), polylines, polygons and circles (add, change, style, remove), map types and
style URLs, gestures, controls, zoom limits, visibility, rect changes, fit bounds (both corners visible), geocoding (the
Eiffel Tower), reverse geocoding (country FR), a nonsense query, snapshots (size, a real picture, read and free), clear
and destroy, and that **every async callback ran exactly once**.

## Running it

| Platform | Command |
|---|---|
| HTML5 | Build with Igor `-- HTML5 zip` (or `GameNetworkingSockets/tools/html5_check/build_html5.ps1`), serve the folder and open `index.html?maps_autotest=1`; the result is in the console (`checks: N passed`) |
| macOS | `bash tools/mac/run_autotest.sh` on the Mac (over SSH is fine: the runner starts with `open`) |
| iOS simulator | `bash tools/mac/ios_sim.sh` on the Mac: builds the xcframework, the Xcode project, the app for the simulator, then runs it with `GMMAPS_AUTOTEST=1` in its own simulator `gmmaps_autotest_sim` |
| Windows | `tools/windows/build.ps1` for the DLL, then `tools/windows/task.ps1` (runs the game as a scheduled task in the logged-in desktop session, because a game started from SSH has no window) |
| Android | `tools/build_android.ps1` (`-Jobs 2` on a busy laptop) makes `gmmaps-demo-debugkey-<date>-<commit>.apk`. On the Mac mini's emulator: copy the APK to `~/emu/apk/`, then `TAP=730,708 bash tools/mac/android_emulator.sh ~/emu/apk/<apk> 180 140`. It taps Self-test and stops at the final `checks:` line |

## Android: what to check on a device

The Java follows the HTML5 version line by line, but nothing of it has run. On a device:

1. Map page: the map shows (OpenFreeMap tiles), pinch / rotate / tilt work, Standard / Muted / Dark switch, Satellite
   answers Unsupported, the map keeps its place when the screen rotates and after the app goes to the background.
2. Markers page: pins show with their labels under them, the sprite marker shows and turns along its route, tap drops a
   pin, long press drops a circle, tapping a pin or a shape changes its colour.
3. Geocoding page: a search answers (Android's Geocoder, or Nominatim on devices without Google services), a long press
   reverse-geocodes, the snapshot sprite shows a map.
4. Self-test: expect 98 passed.
5. Location: allow the permission, turn on the user dot, check the blue dot and the UserLocation events.

## HTML5 fixes in the generated code

`tools/sync_yy.py` patches the generated GML after every extgen run; without these, callbacks fail on HTML5 only:

1. `GMMaps_API.gml`: the dispatcher gets a GML function that calls `__GMMaps_invocation_handler` (passing the extension
   function as a value compiles to an undefined instance variable on HTML5: "unable to call function undefined").
   The same wrapper sets the async buffer's used size: the JS writes through the ArrayBuffer, which never moves the
   used size, and HTML5's `buffer_read(buffer_string)` stops there, so every string read as "".
2. `ExtensionCore_api.gml`: `int64(ptr(callable))` is 0 on HTML5, so each registration gets its own counter value.
3. `ExtensionCore_api.gml`: HTML5's ds_map treats every int64 key as the same key, so in a browser the function map is
   keyed by the handle's text (when registering and when dispatching).

These are bugs in extgen's ExtensionCore templates, not in GMMaps; they should be fixed there.

## Traps met while testing

- Several sessions share the laptop: the HTML5 test serves on port 8794 and drives Edge on CDP port 9347, because the
  default ports were taken by other sessions' servers and browsers.
- extgen's iOS ObjC wrapper needs the **native** flavour: build the xcframework with preset
  `ios-xcframework-native-release` (`CMakeUserPresets.json` adds the build preset extgen leaves out); the other preset
  links with ~45 undefined `__EXT_NATIVE__*` symbols.
- Igor writes `output/<Project>` under the folder it starts in: every script starts it inside a work copy.
