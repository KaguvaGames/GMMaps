/// Self-test: checks every function's answers, waits for the async ones (map ready, camera, geocoding, snapshots),
/// counts that every async callback runs exactly once. Writes <save folder>/gmmaps_autotest_log.txt; in an autotest
/// run (-maps_autotest) it ends the game when done.
passed = 0;
failed = 0;
lines = [];
events = [];
answers = {};          // request id -> how many times its callback ran
step = 0;
step_started = false;
step_time = 0;
wait_until = 0;
map = 0;
map_rect = [520, 120, 480, 320];
snap = undefined;
done = false;
LOG = game_save_id + "gmmaps_autotest_log.txt";
if (file_exists(LOG)) file_delete(LOG);

log = function(_line)
{
    show_debug_message("[GMMaps autotest] " + _line);
    array_push(lines, _line);
    if (array_length(lines) > 26) array_delete(lines, 0, 1);
    var _f = file_text_open_append(LOG);
    file_text_write_string(_f, _line);
    file_text_writeln(_f);
    file_text_close(_f);
};

check = function(_name, _ok, _detail = "")
{
    if (_ok) passed++; else failed++;
    log((_ok ? "PASS " : "FAIL ") + _name + (_ok || _detail == "" ? "" : "  (" + string(_detail) + ")"));
    return _ok;
};

/// expects an error code
expect = function(_name, _got, _want)
{
    return check(_name, _got == _want, $"got {maps_error_name(_got)}, want {maps_error_name(_want)}; {maps_last_error()}");
};

near = function(_a, _b, _tol) { return is_numeric(_a) && is_numeric(_b) && abs(_a - _b) <= _tol; };

/// counts callback answers per request id (and remembers the last one)
answer = function(_kind, _r)
{
    var _key = _kind + string(_r.request);
    answers[$ _key] = (answers[$ _key] ?? 0) + 1;
    last_answer = _r;
};
last_answer = undefined;

on_event = function(_e) { array_push(events, _e); };

find_event = function(_type, _map, _since = 0)
{
    for (var _i = _since; _i < array_length(events); _i++)
        if (events[_i].type == _type && events[_i].map == _map) return events[_i];
    return undefined;
};

supported = global.maps_ok;
probe_done = false; // Android start-up check in step 0
probe_max_ms = 0;
probe_tries = 0;
frame_max_ms = 0; // Android: slowest per-frame call, and calls that gave up because the main thread waited
frame_fails = 0;
log($"phone test (offline style, no geocoding): {MAPS_PHONE_TEST}");
log($"start os_type={os_type} browser={os_browser} {extension_exists("GMMaps") ? maps_get_version() : "no GMMaps"}");
