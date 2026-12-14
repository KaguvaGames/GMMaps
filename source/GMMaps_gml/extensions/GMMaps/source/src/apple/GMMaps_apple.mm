// GMMaps for iOS and macOS: Apple MapKit.
//
// Every maps_* entry point runs its UIKit / AppKit work on the main thread (inline when GameMaker already calls from
// it, else dispatch_sync). All map state lives on the main thread; callbacks go through GMFunction::call, which is
// thread-safe and delivers them on the game thread at the start of a later frame.
//
// Layout: one transparent host view fills the game's root view. It passes touches through except on the maps it
// holds, and re-lays every map out (GUI rectangle -> points) whenever its size changes (rotation, window resize).

#include "native/GMMapsInternal_native.h"
#include "common/maps_common.h"

#import <TargetConditionals.h>
#import <MapKit/MapKit.h>
#import <CoreLocation/CoreLocation.h>
#import <QuartzCore/QuartzCore.h>
#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
#define GMView UIView
#define GMColor UIColor
#else
#import <AppKit/AppKit.h>
#define GMView NSView
#define GMColor NSColor
#endif

#include <algorithm>
#include <cmath>
#include <map>
#include <memory>
#include <optional>
#include <type_traits>
#include <vector>

using namespace gm::wire;
using namespace gm_structs;
using namespace gm_enums;

#pragma clang diagnostic ignored "-Wdeprecated-declarations"          // CLGeocoder, keyWindow: still the APIs that work back to iOS 11
#pragma clang diagnostic ignored "-Wgnu-conditional-omitted-operand" // Objective-C `a ?: b`

// =====================================================================================================================
// Helpers
// =====================================================================================================================

namespace
{
    template <class F>
    auto on_main(F&& f) -> decltype(f())
    {
        using R = decltype(f());
        if ([NSThread isMainThread]) return f();
        if constexpr (std::is_void_v<R>)
        {
            dispatch_sync(dispatch_get_main_queue(), ^{ f(); });
        }
        else
        {
            __block std::optional<R> r;
            dispatch_sync(dispatch_get_main_queue(), ^{ r = f(); });
            return std::move(*r);
        }
    }

    constexpr double kDeg = 3.14159265358979323846 / 180.0;

    std::string str(NSString* s) { return s ? std::string(s.UTF8String ?: "") : std::string(); }
    NSString* ns(std::string_view s) { return [[NSString alloc] initWithBytes:s.data() length:s.size() encoding:NSUTF8StringEncoding] ?: @""; }

    double clampd(double v, double lo, double hi) { return std::max(lo, std::min(hi, v)); }

    GMColor* gm_color(double gm, double alpha)
    {
        double r, g, b;
        gmmaps::gm_color_to_rgb(gm, r, g, b);
#if TARGET_OS_IPHONE
        return [UIColor colorWithRed:r green:g blue:b alpha:clampd(alpha, 0, 1)];
#else
        return [NSColor colorWithSRGBRed:r green:g blue:b alpha:clampd(alpha, 0, 1)];
#endif
    }

    // MapKit camera distance = K * (visible ground height in meters). Measured once on an off-screen map.
    double g_distance_k = 0.0;
    double distance_k()
    {
        if (g_distance_k > 0) return g_distance_k;
        MKMapView* probe = [[MKMapView alloc] initWithFrame:CGRectMake(0, 0, 512, 512)];
        [probe setRegion:MKCoordinateRegionMake(CLLocationCoordinate2DMake(0, 0), MKCoordinateSpanMake(1, 1)) animated:NO];
        double visible_m = probe.visibleMapRect.size.height * MKMetersPerMapPointAtLatitude(0);
        double dist = probe.camera.centerCoordinateDistance;
        g_distance_k = (visible_m > 0 && dist > 0) ? dist / visible_m : 1.0 / (2.0 * std::tan(15.0 * kDeg));
        return g_distance_k;
    }

    double distance_for_zoom(double lat, double zoom, double height_pts)
    {
        return distance_k() * gmmaps::meters_per_point(lat, zoom) * std::max(height_pts, 1.0);
    }

    double zoom_for_distance(double lat, double distance, double height_pts)
    {
        double mpp = distance / (distance_k() * std::max(height_pts, 1.0));
        return clampd(gmmaps::zoom_for_meters_per_point(lat, mpp), 0, 22);
    }
}

// =====================================================================================================================
// Model objects
// =====================================================================================================================

@interface GMMarker : NSObject <MKAnnotation>
@property(nonatomic) CLLocationCoordinate2D coordinate;
@property(nonatomic, copy, nullable) NSString* title;
@property(nonatomic) int mid;
@property(nonatomic) double color;
@property(nonatomic) double alpha;
@property(nonatomic) double rotation;
@property(nonatomic) BOOL flat;
@property(nonatomic) double anchorX;
@property(nonatomic) double anchorY;
@property(nonatomic) double zIndex;
@property(nonatomic) BOOL shown;
@property(nonatomic, strong, nullable) id image; // CGImageRef
@property(nonatomic) double imageScale;
@end
@implementation GMMarker
@end

@interface GMShape : NSObject
@property(nonatomic) int sid;
@property(nonatomic) int kind; // 0 polyline, 1 polygon, 2 circle
@property(nonatomic) double lat;
@property(nonatomic) double lon;
@property(nonatomic) double radius;
@property(nonatomic) double strokeColor, strokeAlpha, strokeWidth, fillColor, fillAlpha, zIndex;
@property(nonatomic) BOOL shown;
@property(nonatomic, strong, nullable) id<MKOverlay> overlay;
@end
@implementation GMShape
{
@public
    std::vector<CLLocationCoordinate2D> pts;
}
@end

// Image marker: the picture is a sublayer so it can turn without moving the view MapKit positions.
@interface GMImageMarkerView : MKAnnotationView
@property(nonatomic, strong) CALayer* picture;
@property(nonatomic, strong) CATextLayer* label;
@end
@implementation GMImageMarkerView
- (instancetype)initWithAnnotation:(id<MKAnnotation>)annotation reuseIdentifier:(NSString*)rid
{
    self = [super initWithAnnotation:annotation reuseIdentifier:rid];
    if (self)
    {
#if !TARGET_OS_IPHONE
        self.wantsLayer = YES;
#endif
        _picture = [CALayer layer];
        _picture.contentsGravity = kCAGravityResize;
        [self.layer addSublayer:_picture];
        _label = [CATextLayer layer];
        _label.fontSize = 12;
        _label.alignmentMode = kCAAlignmentCenter;
        _label.foregroundColor = CGColorCreateGenericGray(0.1, 1);
        _label.shadowColor = CGColorCreateGenericGray(1, 1);
        _label.shadowOpacity = 1;
        _label.shadowRadius = 1.5;
        _label.shadowOffset = CGSizeZero;
        [self.layer addSublayer:_label];
        self.layer.masksToBounds = NO;
    }
    return self;
}
@end

// =====================================================================================================================
// Map entry
// =====================================================================================================================

@class GMMapEntry;
static void gm_relayout_all();
static GMView* gm_host();

#if TARGET_OS_IPHONE
@interface GMMapEntry : NSObject <MKMapViewDelegate, UIGestureRecognizerDelegate>
#else
@interface GMMapEntry : NSObject <MKMapViewDelegate, NSGestureRecognizerDelegate>
#endif
@property(nonatomic) int handle;
@property(nonatomic, strong) MKMapView* view;
@property(nonatomic) CGRect gui;
@property(nonatomic) BOOL shown;
@property(nonatomic) BOOL ready;
@property(nonatomic) BOOL failed;
@property(nonatomic) BOOL moving;
@property(nonatomic) int programmatic; // camera moves started by the game, not finished yet
@property(nonatomic) BOOL follow;
@property(nonatomic) double minZoom, maxZoom;
@property(nonatomic) int type;
@property(nonatomic) int nextId;
@property(nonatomic, strong) NSMutableDictionary<NSNumber*, GMMarker*>* markers;
@property(nonatomic, strong) NSMutableDictionary<NSNumber*, GMShape*>* shapes;
@end

@implementation GMMapEntry
{
@public
    GMFunction callback;
}

- (void)send:(const MapsEvent&)e
{
    callback.call(e);
}

- (void)guiScaleX:(double*)sx y:(double*)sy
{
    GMView* host = gm_host();
    double gw, gh;
    gmmaps::get_gui_size(gw, gh);
    CGSize s = host ? host.bounds.size : CGSizeMake(1, 1);
    if (gw > 0 && gh > 0)
    {
        *sx = s.width / gw;
        *sy = s.height / gh;
        return;
    }
#if TARGET_OS_IPHONE
    CGFloat px = host.window ? host.window.screen.scale : UIScreen.mainScreen.scale;
#else
    CGFloat px = host.window ? host.window.backingScaleFactor : 1.0;
#endif
    if (px <= 0) px = 1;
    *sx = *sy = 1.0 / px;
}

- (void)layout
{
    double sx, sy;
    [self guiScaleX:&sx y:&sy];
    CGRect r = CGRectMake(_gui.origin.x * sx, _gui.origin.y * sy, _gui.size.width * sx, _gui.size.height * sy);
    if (!CGRectEqualToRect(_view.frame, r)) _view.frame = r;
}

- (CGPoint)guiFromHostPoint:(CGPoint)p
{
    double sx, sy;
    [self guiScaleX:&sx y:&sy];
    return CGPointMake(sx > 0 ? p.x / sx : 0, sy > 0 ? p.y / sy : 0);
}

- (CGPoint)guiForCoordinate:(CLLocationCoordinate2D)c
{
    CGPoint p = [_view convertCoordinate:c toPointToView:gm_host()];
    return [self guiFromHostPoint:p];
}

- (double)heading { return _view.camera.heading; }

- (MapsCamera)camera
{
    MapsCamera c{};
    MKMapCamera* cam = _view.camera;
    CLLocationCoordinate2D center = cam.centerCoordinate;
    c.latitude = center.latitude;
    c.longitude = center.longitude;
    c.zoom = zoom_for_distance(center.latitude, cam.centerCoordinateDistance, _view.bounds.size.height);
    c.bearing = std::fmod(cam.heading + 360.0, 360.0);
    c.tilt = cam.pitch;
    return c;
}

- (void)fillCamera:(MapsEvent&)e
{
    MapsCamera c = [self camera];
    e.latitude = *c.latitude;
    e.longitude = *c.longitude;
    e.zoom = *c.zoom;
    e.bearing = *c.bearing;
    e.tilt = *c.tilt;
}

// ------------------------------------------------------------------------------------------------- markers

- (void)applyMarker:(GMMarker*)m toView:(MKAnnotationView*)v
{
#if TARGET_OS_IPHONE
    v.alpha = clampd(m.alpha, 0, 1);
#else
    v.alphaValue = clampd(m.alpha, 0, 1);
#endif
    v.hidden = !m.shown;
    v.displayPriority = MKFeatureDisplayPriorityRequired;
    if (@available(iOS 14.0, macOS 11.0, *)) v.zPriority = (MKAnnotationViewZPriority)m.zIndex;
    v.canShowCallout = NO;

    if ([v isKindOfClass:[MKMarkerAnnotationView class]])
    {
        MKMarkerAnnotationView* pin = (MKMarkerAnnotationView*)v;
        pin.markerTintColor = gm_color(m.color, 1);
        pin.titleVisibility = MKFeatureVisibilityVisible;
        pin.subtitleVisibility = MKFeatureVisibilityHidden;
        pin.animatesWhenAdded = NO;
        return;
    }
    GMImageMarkerView* iv = (GMImageMarkerView*)v;
    CGImageRef img = (__bridge CGImageRef)m.image;
    // imageScale = image pixels per GUI unit; the view is sized in points (GUI unit * sx)
    double scale = m.imageScale > 0 ? m.imageScale : 1, sx, sy;
    [self guiScaleX:&sx y:&sy];
    CGFloat w = img ? CGImageGetWidth(img) / scale * sx : 0, h = img ? CGImageGetHeight(img) / scale * sx : 0;
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    iv.frame = CGRectMake(iv.frame.origin.x, iv.frame.origin.y, w, h);
    iv.picture.affineTransform = CGAffineTransformIdentity;
    iv.picture.frame = CGRectMake(0, 0, w, h);
    iv.picture.contents = (__bridge id)img;
    double angle = m.flat ? m.rotation - [self heading] : m.rotation;
#if TARGET_OS_IPHONE
    iv.picture.affineTransform = CGAffineTransformMakeRotation(angle * kDeg);
#else
    iv.picture.affineTransform = CGAffineTransformMakeRotation(-angle * kDeg);
#endif
    NSString* title = m.title ?: @"";
    iv.label.string = title;
    iv.label.hidden = title.length == 0;
#if TARGET_OS_IPHONE
    iv.label.contentsScale = UIScreen.mainScreen.scale;
    CGFloat label_y = h + 1;
#else
    iv.label.contentsScale = NSScreen.mainScreen.backingScaleFactor;
    CGFloat label_y = iv.isFlipped ? h + 1 : -17;
#endif
    iv.label.frame = CGRectMake(w / 2 - 100, label_y, 200, 16);
    [CATransaction commit];
    iv.centerOffset = CGPointMake((0.5 - m.anchorX) * w, (0.5 - m.anchorY) * h);
}

- (void)refreshMarker:(GMMarker*)m rebuild:(BOOL)rebuild
{
    if (rebuild)
    {
        [_view removeAnnotation:m];
        [_view addAnnotation:m];
        return;
    }
    MKAnnotationView* v = [_view viewForAnnotation:m];
    if (v) [self applyMarker:m toView:v];
}

// The GUI scale changed: image sizes and line widths are in GUI units
- (void)rescale
{
    for (GMMarker* m in _markers.allValues)
        if (m.image) [self refreshMarker:m rebuild:NO];
    if (_shapes.count) [self restack];
}

- (void)updateFlatMarkers
{
    for (GMMarker* m in _markers.allValues)
        if (m.flat && m.image) [self refreshMarker:m rebuild:NO];
}

// ------------------------------------------------------------------------------------------------- shapes

- (id<MKOverlay>)makeOverlay:(GMShape*)s
{
    switch (s.kind)
    {
    case 0: return [MKPolyline polylineWithCoordinates:s->pts.data() count:s->pts.size()];
    case 1: return [MKPolygon polygonWithCoordinates:s->pts.data() count:s->pts.size()];
    default: return [MKCircle circleWithCenterCoordinate:CLLocationCoordinate2DMake(s.lat, s.lon) radius:s.radius];
    }
}

// Re-adds every visible overlay in z order (MapKit draws overlays in the order they were added).
- (void)restack
{
    NSMutableArray* ours = [NSMutableArray array];
    for (GMShape* s in _shapes.allValues)
        if (s.overlay) [ours addObject:s.overlay];
    [_view removeOverlays:ours];
    NSArray<GMShape*>* sorted = [_shapes.allValues sortedArrayUsingComparator:^NSComparisonResult(GMShape* a, GMShape* b) {
        if (a.zIndex != b.zIndex) return a.zIndex < b.zIndex ? NSOrderedAscending : NSOrderedDescending;
        return a.sid < b.sid ? NSOrderedAscending : NSOrderedDescending;
    }];
    for (GMShape* s in sorted)
    {
        s.overlay = [self makeOverlay:s];
        if (s.shown) [_view addOverlay:s.overlay level:MKOverlayLevelAboveLabels];
    }
}

- (GMShape*)shapeForOverlay:(id<MKOverlay>)o
{
    for (GMShape* s in _shapes.allValues)
        if (s.overlay == o) return s;
    return nil;
}

static double seg_dist(MKMapPoint p, MKMapPoint a, MKMapPoint b)
{
    double dx = b.x - a.x, dy = b.y - a.y;
    double len2 = dx * dx + dy * dy;
    double t = len2 > 0 ? clampd(((p.x - a.x) * dx + (p.y - a.y) * dy) / len2, 0, 1) : 0;
    double cx = a.x + t * dx - p.x, cy = a.y + t * dy - p.y;
    return std::sqrt(cx * cx + cy * cy);
}

- (GMShape*)shapeAtPoint:(CGPoint)p_in_view
{
    CLLocationCoordinate2D c = [_view convertPoint:p_in_view toCoordinateFromView:_view];
    MKMapPoint tp = MKMapPointForCoordinate(c);
    double sx, sy;
    [self guiScaleX:&sx y:&sy];
    double mp_per_pt = _view.bounds.size.width > 0 ? _view.visibleMapRect.size.width / _view.bounds.size.width : 1;
    NSArray<GMShape*>* sorted = [_shapes.allValues sortedArrayUsingComparator:^NSComparisonResult(GMShape* a, GMShape* b) {
        if (a.zIndex != b.zIndex) return a.zIndex > b.zIndex ? NSOrderedAscending : NSOrderedDescending;
        return a.sid > b.sid ? NSOrderedAscending : NSOrderedDescending;
    }];
    for (GMShape* s in sorted)
    {
        if (!s.shown) continue;
        double tol = (s.strokeWidth * sx / 2 + 8) * mp_per_pt;
        if (s.kind == 2)
        {
            MKMapPoint cp = MKMapPointForCoordinate(CLLocationCoordinate2DMake(s.lat, s.lon));
            if (MKMetersBetweenMapPoints(cp, tp) <= s.radius) return s;
            continue;
        }
        std::vector<MKMapPoint> mp;
        for (auto& q : s->pts) mp.push_back(MKMapPointForCoordinate(q));
        size_t n = mp.size();
        if (n < 2) continue;
        size_t segs = s.kind == 1 ? n : n - 1;
        for (size_t i = 0; i < segs; ++i)
            if (seg_dist(tp, mp[i], mp[(i + 1) % n]) <= tol) return s;
        if (s.kind == 1)
        {
            bool inside = false;
            for (size_t i = 0, j = n - 1; i < n; j = i++)
                if (((mp[i].y > tp.y) != (mp[j].y > tp.y)) &&
                    (tp.x < (mp[j].x - mp[i].x) * (tp.y - mp[i].y) / (mp[j].y - mp[i].y) + mp[i].x))
                    inside = !inside;
            if (inside) return s;
        }
    }
    return nil;
}

// ------------------------------------------------------------------------------------------------- gestures

- (BOOL)pointHitsAnnotation:(CGPoint)p
{
#if TARGET_OS_IPHONE
    UIView* v = [_view hitTest:p withEvent:nil];
#else
    NSView* v = [_view hitTest:[_view convertPoint:p toView:_view.superview]];
#endif
    for (; v && v != _view; v = v.superview)
        if ([v isKindOfClass:[MKAnnotationView class]]) return YES;
    return NO;
}

- (void)touchAt:(CGPoint)p longPress:(BOOL)longPress
{
    if (!longPress && [self pointHitsAnnotation:p]) return; // didSelectAnnotationView sends MarkerTap
    CLLocationCoordinate2D c = [_view convertPoint:p toCoordinateFromView:_view];
    CGPoint g = [self guiFromHostPoint:[_view convertPoint:p toView:gm_host()]];
    if (!longPress)
    {
        GMShape* s = [self shapeAtPoint:p];
        if (s)
        {
            MapsEvent e = gmmaps::make_event((int)MapsEventType::ShapeTap, _handle);
            e.shape = s.sid;
            e.latitude = c.latitude;
            e.longitude = c.longitude;
            e.x = g.x;
            e.y = g.y;
            [self send:e];
            return;
        }
    }
    MapsEvent e = gmmaps::make_event((int)(longPress ? MapsEventType::LongPress : MapsEventType::Tap), _handle);
    e.latitude = c.latitude;
    e.longitude = c.longitude;
    e.x = g.x;
    e.y = g.y;
    [self send:e];
}

#if TARGET_OS_IPHONE
- (void)onTap:(UITapGestureRecognizer*)g
{
    if (g.state == UIGestureRecognizerStateEnded) [self touchAt:[g locationInView:_view] longPress:NO];
}
- (void)onLongPress:(UILongPressGestureRecognizer*)g
{
    if (g.state == UIGestureRecognizerStateBegan) [self touchAt:[g locationInView:_view] longPress:YES];
}
- (void)onDoubleTap:(UITapGestureRecognizer*)g {}
- (BOOL)gestureRecognizer:(UIGestureRecognizer*)a shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer*)b
{
    return YES;
}
#else
- (void)onTap:(NSClickGestureRecognizer*)g
{
    if (g.state == NSGestureRecognizerStateEnded) [self touchAt:[g locationInView:_view] longPress:NO];
}
- (void)onLongPress:(NSPressGestureRecognizer*)g
{
    if (g.state == NSGestureRecognizerStateBegan) [self touchAt:[g locationInView:_view] longPress:YES];
}
- (BOOL)gestureRecognizer:(NSGestureRecognizer*)a shouldRecognizeSimultaneouslyWithGestureRecognizer:(NSGestureRecognizer*)b
{
    return YES;
}
#endif

- (void)installGestures
{
#if TARGET_OS_IPHONE
    UITapGestureRecognizer* dbl = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onDoubleTap:)];
    dbl.numberOfTapsRequired = 2;
    dbl.cancelsTouchesInView = NO;
    dbl.delegate = self;
    UITapGestureRecognizer* tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onTap:)];
    tap.cancelsTouchesInView = NO;
    tap.delegate = self;
    [tap requireGestureRecognizerToFail:dbl];
    UILongPressGestureRecognizer* lp = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(onLongPress:)];
    lp.cancelsTouchesInView = NO;
    lp.delegate = self;
    [_view addGestureRecognizer:dbl];
    [_view addGestureRecognizer:tap];
    [_view addGestureRecognizer:lp];
#else
    NSClickGestureRecognizer* tap = [[NSClickGestureRecognizer alloc] initWithTarget:self action:@selector(onTap:)];
    tap.delaysPrimaryMouseButtonEvents = NO;
    tap.delegate = self;
    NSPressGestureRecognizer* lp = [[NSPressGestureRecognizer alloc] initWithTarget:self action:@selector(onLongPress:)];
    lp.minimumPressDuration = 0.5;
    lp.delaysPrimaryMouseButtonEvents = NO;
    lp.delegate = self;
    [_view addGestureRecognizer:tap];
    [_view addGestureRecognizer:lp];
#endif
}

// ------------------------------------------------------------------------------------------------- MKMapViewDelegate

- (void)sendReady
{
    if (_ready) return;
    _ready = YES;
    MapsEvent e = gmmaps::make_event((int)MapsEventType::Ready, _handle);
    [self fillCamera:e];
    [self send:e];
}

- (void)mapViewDidFinishLoadingMap:(MKMapView*)mapView
{
    _failed = NO;
    [self sendReady];
}

- (void)mapViewDidFinishRenderingMap:(MKMapView*)mapView fullyRendered:(BOOL)fullyRendered
{
    [self sendReady];
}

- (void)mapViewDidFailLoadingMap:(MKMapView*)mapView withError:(NSError*)error
{
    if (_failed) return;
    _failed = YES;
    MapsEvent e = gmmaps::make_event((int)MapsEventType::Error, _handle);
    e.error = [error.domain isEqualToString:NSURLErrorDomain] ? gmmaps::Network : gmmaps::Failed;
    e.message = "MapKit could not load the map: " + str(error.localizedDescription);
    [self send:e];
}

- (void)mapView:(MKMapView*)mapView regionWillChangeAnimated:(BOOL)animated
{
    if (_moving) return;
    _moving = YES;
    BOOL gesture = _programmatic == 0;
    if (gesture) _follow = NO;
    MapsEvent e = gmmaps::make_event((int)MapsEventType::CameraStarted, _handle);
    e.gesture = gesture;
    [self fillCamera:e];
    [self send:e];
}

- (void)mapViewDidChangeVisibleRegion:(MKMapView*)mapView
{
    [self updateFlatMarkers];
}

- (void)mapView:(MKMapView*)mapView regionDidChangeAnimated:(BOOL)animated
{
    BOOL gesture = _programmatic == 0;
    _moving = NO;
    _programmatic = 0;
    [self updateFlatMarkers];
    MapsEvent e = gmmaps::make_event((int)MapsEventType::CameraIdle, _handle);
    e.gesture = gesture;
    [self fillCamera:e];
    [self send:e];
}

- (MKAnnotationView*)mapView:(MKMapView*)mapView viewForAnnotation:(id<MKAnnotation>)annotation
{
    if (![annotation isKindOfClass:[GMMarker class]]) return nil; // the user-location dot keeps MapKit's look
    GMMarker* m = (GMMarker*)annotation;
    MKAnnotationView* v;
    if (m.image)
    {
        v = [mapView dequeueReusableAnnotationViewWithIdentifier:@"gmmaps.image"];
        if (!v) v = [[GMImageMarkerView alloc] initWithAnnotation:m reuseIdentifier:@"gmmaps.image"];
    }
    else
    {
        v = [mapView dequeueReusableAnnotationViewWithIdentifier:@"gmmaps.pin"];
        if (!v) v = [[MKMarkerAnnotationView alloc] initWithAnnotation:m reuseIdentifier:@"gmmaps.pin"];
    }
    v.annotation = m;
    [self applyMarker:m toView:v];
    return v;
}

- (void)mapView:(MKMapView*)mapView didSelectAnnotationView:(MKAnnotationView*)view
{
    id<MKAnnotation> a = view.annotation;
    dispatch_async(dispatch_get_main_queue(), ^{ [mapView deselectAnnotation:a animated:NO]; });
    if (![a isKindOfClass:[GMMarker class]]) return;
    GMMarker* m = (GMMarker*)a;
    CGPoint g = [self guiForCoordinate:m.coordinate];
    MapsEvent e = gmmaps::make_event((int)MapsEventType::MarkerTap, _handle);
    e.marker = m.mid;
    e.latitude = m.coordinate.latitude;
    e.longitude = m.coordinate.longitude;
    e.x = g.x;
    e.y = g.y;
    [self send:e];
}

- (MKOverlayRenderer*)mapView:(MKMapView*)mapView rendererForOverlay:(id<MKOverlay>)overlay
{
    GMShape* s = [self shapeForOverlay:overlay];
    MKOverlayPathRenderer* r;
    if ([overlay isKindOfClass:[MKPolyline class]]) r = [[MKPolylineRenderer alloc] initWithPolyline:(MKPolyline*)overlay];
    else if ([overlay isKindOfClass:[MKPolygon class]]) r = [[MKPolygonRenderer alloc] initWithPolygon:(MKPolygon*)overlay];
    else r = [[MKCircleRenderer alloc] initWithCircle:(MKCircle*)overlay];
    if (s)
    {
        r.strokeColor = gm_color(s.strokeColor, s.strokeAlpha);
        double sx, sy;
        [self guiScaleX:&sx y:&sy];
        r.lineWidth = s.strokeWidth * sx; // GUI units -> points
        r.fillColor = s.kind == 0 ? nil : gm_color(s.fillColor, s.fillAlpha);
        r.lineCap = kCGLineCapRound;
        r.lineJoin = kCGLineJoinRound;
    }
    return r;
}

- (void)mapView:(MKMapView*)mapView didUpdateUserLocation:(MKUserLocation*)userLocation
{
    CLLocation* loc = userLocation.location;
    if (!loc) return;
    MapsEvent e = gmmaps::make_event((int)MapsEventType::UserLocation, _handle);
    e.latitude = loc.coordinate.latitude;
    e.longitude = loc.coordinate.longitude;
    e.accuracy = loc.horizontalAccuracy > 0 ? loc.horizontalAccuracy : 0;
    [self send:e];
    if (_follow)
    {
        _programmatic++;
        [_view setCenterCoordinate:loc.coordinate animated:YES];
    }
}

- (void)mapView:(MKMapView*)mapView didFailToLocateUserWithError:(NSError*)error
{
    MapsEvent e = gmmaps::make_event((int)MapsEventType::Error, _handle);
    e.error = (error.domain == kCLErrorDomain && error.code == kCLErrorDenied) ? gmmaps::PermissionDenied : gmmaps::Failed;
    e.message = "User location: " + str(error.localizedDescription);
    [self send:e];
}
@end

// =====================================================================================================================
// Host view: fills the game's root view, lets touches through except on maps, re-lays maps out on resize
// =====================================================================================================================

#if TARGET_OS_IPHONE
@interface GMMapsHost : UIView
@end
@implementation GMMapsHost
- (UIView*)hitTest:(CGPoint)point withEvent:(UIEvent*)event
{
    UIView* v = [super hitTest:point withEvent:event];
    return v == self ? nil : v;
}
- (void)layoutSubviews
{
    [super layoutSubviews];
    gm_relayout_all();
}
@end
#else
@interface GMMapsHost : NSView
@end
@implementation GMMapsHost
- (BOOL)isFlipped { return YES; }
- (NSView*)hitTest:(NSPoint)point
{
    NSView* v = [super hitTest:point];
    return v == self ? nil : v;
}
- (void)setFrameSize:(NSSize)newSize
{
    [super setFrameSize:newSize];
    gm_relayout_all();
}
@end
#endif

// =====================================================================================================================
// Location permission
// =====================================================================================================================

@interface GMMapsLocationAuth : NSObject <CLLocationManagerDelegate>
@property(nonatomic, strong) CLLocationManager* manager;
@end

static std::optional<GMFunction> g_permission_cb;

static int32_t gm_permission_from(CLAuthorizationStatus s)
{
    switch (s)
    {
    case kCLAuthorizationStatusNotDetermined: return (int32_t)MapsLocationPermission::NotDetermined;
    case kCLAuthorizationStatusRestricted: return (int32_t)MapsLocationPermission::Restricted;
    case kCLAuthorizationStatusDenied: return (int32_t)MapsLocationPermission::Denied;
    default: return (int32_t)MapsLocationPermission::Granted;
    }
}

@implementation GMMapsLocationAuth
- (CLAuthorizationStatus)status
{
    if (@available(iOS 14.0, macOS 11.0, *)) return _manager.authorizationStatus;
    return [CLLocationManager authorizationStatus];
}
- (void)changed
{
    CLAuthorizationStatus s = [self status];
    if (s == kCLAuthorizationStatusNotDetermined || !g_permission_cb) return;
    MapsPermissionResult r{};
    r.status = gm_permission_from(s);
    r.error = gmmaps::Ok;
    GMFunction cb = *g_permission_cb;
    g_permission_cb.reset();
    cb.call(r);
}
- (void)locationManagerDidChangeAuthorization:(CLLocationManager*)manager { [self changed]; }
- (void)locationManager:(CLLocationManager*)manager didChangeAuthorizationStatus:(CLAuthorizationStatus)status { [self changed]; }
@end

// =====================================================================================================================
// Global state (main thread only)
// =====================================================================================================================

static NSMutableDictionary<NSNumber*, GMMapEntry*>* g_maps;
static GMView* g_host_view;
static int g_next_map = 1;
static GMMapsLocationAuth* g_auth;
static NSMutableSet* g_jobs; // running CLGeocoders and MKMapSnapshotters
struct GMJob
{
    bool snapshot = false;
    GMFunction callback;
};
static std::map<int32_t, GMJob> g_job_callbacks; // request -> callback not answered yet

static NSMutableDictionary<NSNumber*, GMMapEntry*>* maps_dict()
{
    if (!g_maps) g_maps = [NSMutableDictionary dictionary];
    return g_maps;
}

static GMView* gm_parent_view()
{
#if TARGET_OS_IPHONE
    UIWindow* win = nil;
    if (@available(iOS 13.0, *))
    {
        for (UIScene* scene in UIApplication.sharedApplication.connectedScenes)
        {
            if (![scene isKindOfClass:[UIWindowScene class]]) continue;
            for (UIWindow* w in ((UIWindowScene*)scene).windows)
                if (w.isKeyWindow || !win) win = w;
        }
    }
    if (!win) win = UIApplication.sharedApplication.keyWindow ?: UIApplication.sharedApplication.windows.firstObject;
    if (!win) return nil;
    return win.rootViewController.view ?: win;
#else
    NSWindow* win = NSApp.mainWindow ?: NSApp.keyWindow;
    if (!win)
        for (NSWindow* w in NSApp.windows)
            if (w.isVisible && w.contentView) { win = w; break; }
    return win.contentView;
#endif
}

static GMView* gm_host()
{
    GMView* parent = gm_parent_view();
    if (!parent) return g_host_view;
    if (!g_host_view)
    {
        g_host_view = [[GMMapsHost alloc] initWithFrame:parent.bounds];
#if TARGET_OS_IPHONE
        g_host_view.backgroundColor = UIColor.clearColor;
        g_host_view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
#else
        g_host_view.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
#endif
    }
    if (g_host_view.superview != parent)
    {
        [g_host_view removeFromSuperview];
        g_host_view.frame = parent.bounds;
#if TARGET_OS_IPHONE
        [parent addSubview:g_host_view];
#else
        [parent addSubview:g_host_view positioned:NSWindowAbove relativeTo:nil];
#endif
    }
    return g_host_view;
}

static void gm_relayout_all()
{
    for (GMMapEntry* e in g_maps.allValues) [e layout];
}

static GMMapEntry* find_map(int32_t map, const char* fn)
{
    GMMapEntry* e = g_maps[@(map)];
    if (!e) gmmaps::fail(gmmaps::InvalidHandle, std::string(fn) + ": " + std::to_string(map) + " is not an open map");
    return e;
}

static GMMarker* find_marker(GMMapEntry* e, int32_t marker, const char* fn)
{
    GMMarker* m = e.markers[@(marker)];
    if (!m) gmmaps::fail(gmmaps::InvalidHandle, std::string(fn) + ": map " + std::to_string(e.handle) + " has no marker " + std::to_string(marker));
    return m;
}

static GMShape* find_shape(GMMapEntry* e, int32_t shape, const char* fn)
{
    GMShape* s = e.shapes[@(shape)];
    if (!s) gmmaps::fail(gmmaps::InvalidHandle, std::string(fn) + ": map " + std::to_string(e.handle) + " has no shape " + std::to_string(shape));
    return s;
}

static int32_t apply_type(GMMapEntry* e, int type, const char* fn)
{
    MKMapType mt = MKMapTypeStandard;
    BOOL dark = NO;
    switch (type)
    {
    case (int)MapsType::Standard: break;
    case (int)MapsType::Muted: mt = MKMapTypeMutedStandard; break;
    case (int)MapsType::Dark: dark = YES; break;
    case (int)MapsType::Satellite: mt = MKMapTypeSatellite; break;
    case (int)MapsType::Hybrid: mt = MKMapTypeHybrid; break;
    case (int)MapsType::Custom: return gmmaps::fail(gmmaps::Unsupported, std::string(fn) + ": MapKit has no custom style URLs");
    default: return gmmaps::fail(gmmaps::InvalidArgument, std::string(fn) + ": unknown MapsType " + std::to_string(type));
    }
    e.view.mapType = mt;
#if TARGET_OS_IPHONE
    if (@available(iOS 13.0, *)) e.view.overrideUserInterfaceStyle = dark ? UIUserInterfaceStyleDark : UIUserInterfaceStyleLight;
#else
    e.view.appearance = [NSAppearance appearanceNamed:dark ? NSAppearanceNameDarkAqua : NSAppearanceNameAqua];
#endif
    e.type = type;
    return gmmaps::ok();
}

static void apply_zoom_limits(GMMapEntry* e)
{
    if (@available(iOS 13.0, macOS 10.15, *))
    {
        double lat = e.view.centerCoordinate.latitude, h = e.view.bounds.size.height;
        double near_d = distance_for_zoom(lat, e.maxZoom, h), far_d = distance_for_zoom(lat, e.minZoom, h);
        if (e.minZoom <= 0.0) far_d = DBL_MAX;
        e.view.cameraZoomRange = [[MKMapCameraZoomRange alloc] initWithMinCenterCoordinateDistance:near_d
                                                                  maxCenterCoordinateDistance:far_d];
    }
}

static void animate(double duration_ms, void (^block)(void))
{
    if (duration_ms <= 0)
    {
        block();
        return;
    }
#if TARGET_OS_IPHONE
    [UIView animateWithDuration:duration_ms / 1000.0 animations:block];
#else
    [NSAnimationContext runAnimationGroup:^(NSAnimationContext* ctx) {
        ctx.duration = duration_ms / 1000.0;
        ctx.allowsImplicitAnimation = YES;
        block();
    }];
#endif
}

static int32_t set_camera(GMMapEntry* e, const MapsCamera& c, int32_t duration_ms)
{
    MapsCamera cur = [e camera];
    double lat = c.latitude.value_or(*cur.latitude), lon = c.longitude.value_or(*cur.longitude);
    double zoom = c.zoom.value_or(*cur.zoom), bearing = c.bearing.value_or(*cur.bearing), tilt = c.tilt.value_or(*cur.tilt);
    if (!gmmaps::valid_lat(lat) || !gmmaps::valid_lon(lon))
        return gmmaps::fail(gmmaps::InvalidArgument, "maps_set_camera: latitude must be -90..90 and longitude -180..180");
    if (!gmmaps::finite(zoom) || !gmmaps::finite(bearing) || !gmmaps::finite(tilt))
        return gmmaps::fail(gmmaps::InvalidArgument, "maps_set_camera: zoom, bearing and tilt must be numbers");
    zoom = clampd(zoom, e.minZoom, e.maxZoom);
    tilt = clampd(tilt, 0, 60);
    MKMapCamera* cam = [MKMapCamera cameraLookingAtCenterCoordinate:CLLocationCoordinate2DMake(lat, lon)
                                                       fromDistance:distance_for_zoom(lat, zoom, e.view.bounds.size.height)
                                                              pitch:tilt
                                                            heading:std::fmod(bearing + 360.0, 360.0)];
    e.programmatic++;
    MKMapView* v = e.view;
    animate(duration_ms, ^{ [v setCamera:cam animated:duration_ms > 0]; });
    if (duration_ms <= 0 && !e.moving) e.programmatic = 0;
    return gmmaps::ok();
}

static bool read_style(GMShape* s, const MapsShapeStyle& st)
{
    if (st.stroke_color) s.strokeColor = *st.stroke_color;
    if (st.stroke_alpha) s.strokeAlpha = clampd(*st.stroke_alpha, 0, 1);
    if (st.stroke_width) s.strokeWidth = std::max(0.0, *st.stroke_width);
    if (st.fill_color) s.fillColor = *st.fill_color;
    if (st.fill_alpha) s.fillAlpha = clampd(*st.fill_alpha, 0, 1);
    if (st.z_index) s.zIndex = *st.z_index;
    if (st.visible) s.shown = *st.visible;
    return true;
}

static GMShape* new_shape(GMMapEntry* e, int kind)
{
    GMShape* s = [GMShape new];
    s.sid = e.nextId++;
    s.kind = kind;
    s.strokeColor = 0xFF0000; // c_blue
    s.strokeAlpha = 1;
    s.strokeWidth = 3;
    s.fillColor = 0xFF0000;
    s.fillAlpha = 0.25;
    s.shown = YES;
    return s;
}

static int32_t read_points(const std::vector<double>& p, size_t min_points, std::vector<CLLocationCoordinate2D>& out, const char* fn)
{
    if (p.size() % 2 != 0 || p.size() / 2 < min_points)
        return gmmaps::fail(gmmaps::InvalidArgument, std::string(fn) + ": points must be [lat, lon, lat, lon, ...] with at least " +
                                                         std::to_string(min_points) + " points");
    out.clear();
    for (size_t i = 0; i < p.size(); i += 2)
    {
        if (!gmmaps::valid_lat(p[i]) || !gmmaps::valid_lon(p[i + 1]))
            return gmmaps::fail(gmmaps::InvalidArgument, std::string(fn) + ": point " + std::to_string(i / 2) + " is not a valid latitude / longitude");
        out.push_back(CLLocationCoordinate2DMake(p[i], p[i + 1]));
    }
    return gmmaps::Ok;
}

static int32_t add_shape(GMMapEntry* e, GMShape* s, const std::optional<MapsShapeStyle>& style)
{
    if (style) read_style(s, *style);
    e.shapes[@(s.sid)] = s;
    [e restack];
    gmmaps::ok();
    return s.sid;
}

// true when the request was still waiting (false: maps_shutdown already answered it with Cancelled)
static bool finish_job(id job, int32_t request)
{
    [g_jobs removeObject:job];
    return g_job_callbacks.erase(request) > 0;
}

static void destroy_entry(GMMapEntry* e)
{
    e.view.delegate = nil;
    [e.view removeFromSuperview];
    e->callback = nullptr;
}

// =====================================================================================================================
// API
// =====================================================================================================================

std::string maps_get_version()
{
#if TARGET_OS_IPHONE
    return std::string("GMMaps ") + gmmaps::kVersion + " (MapKit, iOS)";
#else
    return std::string("GMMaps ") + gmmaps::kVersion + " (MapKit, macOS)";
#endif
}

bool maps_is_supported() { return true; }

std::string maps_last_error() { return gmmaps::last_error(); }

std::int32_t maps_set_gui_size(double width, double height)
{
    if (!gmmaps::finite(width) || !gmmaps::finite(height) || width < 0 || height < 0)
        return gmmaps::fail(gmmaps::InvalidArgument, "maps_set_gui_size: width and height must be >= 0");
    gmmaps::set_gui_size(width, height);
    on_main([] {
        gm_relayout_all();
        for (GMMapEntry* e in g_maps.allValues) [e rescale];
    });
    return gmmaps::ok();
}

void maps_shutdown()
{
    on_main([] {
        for (GMMapEntry* e in g_maps.allValues) destroy_entry(e);
        [g_maps removeAllObjects];
        for (id job in [g_jobs copy])
        {
            if ([job isKindOfClass:[CLGeocoder class]]) [(CLGeocoder*)job cancelGeocode];
            else if ([job isKindOfClass:[MKMapSnapshotter class]]) [(MKMapSnapshotter*)job cancel];
        }
        // Answer every running request now (completion handlers that still arrive find nothing to answer).
        auto pending = std::move(g_job_callbacks);
        g_job_callbacks.clear();
        [g_jobs removeAllObjects];
        for (auto& [request, job] : pending)
        {
            if (job.snapshot) job.callback.call(gmmaps::snapshot_failure(request, gmmaps::Cancelled, "maps_shutdown"));
            else job.callback.call(gmmaps::geocode_failure(request, gmmaps::Cancelled, "maps_shutdown"));
        }
        if (g_permission_cb)
        {
            MapsPermissionResult r{};
            r.status = g_auth ? gm_permission_from([g_auth status]) : 0;
            r.error = gmmaps::Cancelled;
            r.message = "maps_shutdown";
            GMFunction cb = *g_permission_cb;
            g_permission_cb.reset();
            cb.call(r);
        }
        [g_host_view removeFromSuperview];
        g_host_view = nil;
    });
    gmmaps::snapshot_clear();
}

std::int32_t maps_create(double x, double y, double width, double height, const std::optional<MapsOptions>& options, const GMFunction& callback)
{
    auto fail_create = [&](std::int32_t code, const std::string& msg) {
        gmmaps::fail(code, msg);
        MapsEvent e = gmmaps::make_event((int)MapsEventType::Error, 0);
        e.error = code;
        e.message = msg;
        callback.call(e);
        return code;
    };
    if (!gmmaps::finite(x) || !gmmaps::finite(y) || !gmmaps::finite(width) || !gmmaps::finite(height) || width <= 0 || height <= 0)
        return fail_create(gmmaps::InvalidArgument, "maps_create: width and height must be > 0");
    MapsOptions o = options.value_or(MapsOptions{});
    double lat = o.latitude.value_or(0), lon = o.longitude.value_or(0);
    if (!gmmaps::valid_lat(lat) || !gmmaps::valid_lon(lon))
        return fail_create(gmmaps::InvalidArgument, "maps_create: latitude must be -90..90 and longitude -180..180");
    if (o.style_url)
        return fail_create(gmmaps::Unsupported, "maps_create: MapKit has no custom style URLs (style_url)");

    return on_main([&]() -> std::int32_t {
        if ((int)maps_dict().count >= gmmaps::kMaxMaps)
            return fail_create(gmmaps::LimitReached, "maps_create: " + std::to_string(gmmaps::kMaxMaps) + " maps are already open");
        GMView* host = gm_host();
        if (!host) return fail_create(gmmaps::NoView, "maps_create: the game has no window / view yet");

        GMMapEntry* e = [GMMapEntry new];
        e.handle = g_next_map++;
        e->callback = callback;
        e.gui = CGRectMake(x, y, width, height);
        e.shown = o.visible.value_or(true);
        e.minZoom = clampd(o.min_zoom.value_or(0), 0, 22);
        e.maxZoom = clampd(o.max_zoom.value_or(22), e.minZoom, 22);
        e.markers = [NSMutableDictionary dictionary];
        e.shapes = [NSMutableDictionary dictionary];
        e.nextId = 1;

        e.view = [[MKMapView alloc] initWithFrame:CGRectMake(0, 0, 1, 1)];
        e.view.delegate = e;
        e.view.hidden = !e.shown;
        [e layout];
        [host addSubview:e.view];

        e.view.scrollEnabled = o.scroll_gestures.value_or(true);
        e.view.zoomEnabled = o.zoom_gestures.value_or(true);
        e.view.rotateEnabled = o.rotate_gestures.value_or(true);
        e.view.pitchEnabled = o.tilt_gestures.value_or(true);
        e.view.showsCompass = o.compass.value_or(true);
        e.view.showsScale = o.scale_bar.value_or(false);
        if (@available(iOS 13.0, macOS 10.15, *)) e.view.pointOfInterestFilter = nil;

        int type = o.type ? (int)*o.type : (int)MapsType::Standard;
        if (apply_type(e, type, "maps_create") != gmmaps::Ok)
        {
            std::string msg = gmmaps::last_error();
            destroy_entry(e);
            return fail_create(type == (int)MapsType::Custom ? gmmaps::Unsupported : gmmaps::InvalidArgument, msg);
        }
        [e installGestures];
        maps_dict()[@(e.handle)] = e;

        MapsCamera cam{};
        cam.latitude = lat;
        cam.longitude = lon;
        cam.zoom = o.zoom.value_or(1);
        cam.bearing = o.bearing.value_or(0);
        cam.tilt = o.tilt.value_or(0);
        set_camera(e, cam, 0);
        e.programmatic = 0;
        apply_zoom_limits(e);

        if (o.user_location.value_or(false))
        {
            CLAuthorizationStatus s = g_auth ? [g_auth status] : [CLLocationManager authorizationStatus];
            if (gm_permission_from(s) == (int)MapsLocationPermission::Granted) e.view.showsUserLocation = YES;
        }
        // MapKit takes markers, shapes and camera moves at once (no style to wait for): Ready goes out on the next
        // main-loop turn. Tiles keep loading after it; a failure to load them sends an Error event.
        dispatch_async(dispatch_get_main_queue(), ^{ [e sendReady]; });
        gmmaps::ok();
        return e.handle;
    });
}

std::int32_t maps_destroy(std::int32_t map)
{
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_destroy");
        if (!e) return gmmaps::InvalidHandle;
        destroy_entry(e);
        [g_maps removeObjectForKey:@(map)];
        return gmmaps::ok();
    });
}

bool maps_is_valid(std::int32_t map)
{
    return on_main([&] { return g_maps[@(map)] != nil; });
}

std::int32_t maps_set_rect(std::int32_t map, double x, double y, double width, double height)
{
    if (!gmmaps::finite(x) || !gmmaps::finite(y) || !gmmaps::finite(width) || !gmmaps::finite(height) || width <= 0 || height <= 0)
        return gmmaps::fail(gmmaps::InvalidArgument, "maps_set_rect: width and height must be > 0");
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_set_rect");
        if (!e) return gmmaps::InvalidHandle;
        e.gui = CGRectMake(x, y, width, height);
        gm_host();
        [e layout];
        return gmmaps::ok();
    });
}

std::int32_t maps_set_visible(std::int32_t map, bool visible)
{
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_set_visible");
        if (!e) return gmmaps::InvalidHandle;
        e.shown = visible;
        e.view.hidden = !visible;
        return gmmaps::ok();
    });
}

bool maps_is_ready(std::int32_t map)
{
    return on_main([&] {
        GMMapEntry* e = g_maps[@(map)];
        return e != nil && e.ready;
    });
}

std::int32_t maps_set_camera(std::int32_t map, const MapsCamera& camera, std::int32_t duration_ms)
{
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_set_camera");
        if (!e) return gmmaps::InvalidHandle;
        return set_camera(e, camera, duration_ms);
    });
}

std::optional<MapsCamera> maps_get_camera(std::int32_t map)
{
    return on_main([&]() -> std::optional<MapsCamera> {
        GMMapEntry* e = find_map(map, "maps_get_camera");
        if (!e) return std::nullopt;
        gmmaps::ok();
        return [e camera];
    });
}

std::int32_t maps_fit_bounds(std::int32_t map, double south, double west, double north, double east, double padding, std::int32_t duration_ms)
{
    if (!gmmaps::valid_lat(south) || !gmmaps::valid_lat(north) || !gmmaps::valid_lon(west) || !gmmaps::valid_lon(east) || south > north ||
        !gmmaps::finite(padding) || padding < 0)
        return gmmaps::fail(gmmaps::InvalidArgument, "maps_fit_bounds: needs south <= north, valid longitudes and padding >= 0");
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_fit_bounds");
        if (!e) return gmmaps::InvalidHandle;
        MKMapPoint nw = MKMapPointForCoordinate(CLLocationCoordinate2DMake(north, west));
        MKMapPoint se = MKMapPointForCoordinate(CLLocationCoordinate2DMake(south, east));
        double x2 = se.x;
        if (east < west) x2 += MKMapSizeWorld.width; // crosses the 180th meridian
        MKMapRect r = MKMapRectMake(nw.x, nw.y, std::max(x2 - nw.x, 1.0), std::max(se.y - nw.y, 1.0));
        double sx, sy;
        [e guiScaleX:&sx y:&sy];
#if TARGET_OS_IPHONE
        UIEdgeInsets pad = UIEdgeInsetsMake(padding * sy, padding * sx, padding * sy, padding * sx);
#else
        NSEdgeInsets pad = NSEdgeInsetsMake(padding * sy, padding * sx, padding * sy, padding * sx);
#endif
        e.programmatic++;
        MKMapView* v = e.view;
        animate(duration_ms, ^{ [v setVisibleMapRect:r edgePadding:pad animated:duration_ms > 0]; });
        if (duration_ms <= 0 && !e.moving) e.programmatic = 0;
        return gmmaps::ok();
    });
}

std::int32_t maps_set_zoom_limits(std::int32_t map, double min_zoom, double max_zoom)
{
    if (!gmmaps::finite(min_zoom) || !gmmaps::finite(max_zoom) || min_zoom < 0 || max_zoom > 22 || min_zoom > max_zoom)
        return gmmaps::fail(gmmaps::InvalidArgument, "maps_set_zoom_limits: needs 0 <= min_zoom <= max_zoom <= 22");
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_set_zoom_limits");
        if (!e) return gmmaps::InvalidHandle;
        e.minZoom = min_zoom;
        e.maxZoom = max_zoom;
        apply_zoom_limits(e);
        return gmmaps::ok();
    });
}

std::int32_t maps_set_type(std::int32_t map, MapsType type)
{
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_set_type");
        if (!e) return gmmaps::InvalidHandle;
        return apply_type(e, (int)type, "maps_set_type");
    });
}

std::int32_t maps_set_style_url(std::int32_t map, std::string_view)
{
    return on_main([&]() -> std::int32_t {
        if (!find_map(map, "maps_set_style_url")) return gmmaps::InvalidHandle;
        return gmmaps::fail(gmmaps::Unsupported, "maps_set_style_url: MapKit has no custom style URLs");
    });
}

std::int32_t maps_set_gestures(std::int32_t map, bool scroll, bool zoom, bool rotate, bool tilt)
{
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_set_gestures");
        if (!e) return gmmaps::InvalidHandle;
        e.view.scrollEnabled = scroll;
        e.view.zoomEnabled = zoom;
        e.view.rotateEnabled = rotate;
        e.view.pitchEnabled = tilt;
        return gmmaps::ok();
    });
}

std::int32_t maps_set_controls(std::int32_t map, bool compass, bool scale_bar)
{
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_set_controls");
        if (!e) return gmmaps::InvalidHandle;
        e.view.showsCompass = compass;
        e.view.showsScale = scale_bar;
        return gmmaps::ok();
    });
}

std::int32_t maps_set_user_location(std::int32_t map, bool show, bool follow)
{
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_set_user_location");
        if (!e) return gmmaps::InvalidHandle;
        if (!show)
        {
            e.view.showsUserLocation = NO;
            e.follow = NO;
            return gmmaps::ok();
        }
        if (!g_auth)
        {
            g_auth = [GMMapsLocationAuth new];
            g_auth.manager = [CLLocationManager new];
            g_auth.manager.delegate = g_auth;
        }
        if (gm_permission_from([g_auth status]) != (int)MapsLocationPermission::Granted)
            return gmmaps::fail(gmmaps::PermissionDenied, "maps_set_user_location: no location permission (maps_location_permission_request)");
        e.view.showsUserLocation = YES;
        e.follow = follow;
        if (follow && e.view.userLocation.location)
        {
            e.programmatic++;
            [e.view setCenterCoordinate:e.view.userLocation.location.coordinate animated:YES];
        }
        return gmmaps::ok();
    });
}

MapsPoint maps_gui_to_world(std::int32_t map, double x, double y)
{
    return on_main([&]() -> MapsPoint {
        GMMapEntry* e = find_map(map, "maps_gui_to_world");
        if (!e) return gmmaps::point_failure(gmmaps::InvalidHandle);
        if (!gmmaps::finite(x) || !gmmaps::finite(y))
            return gmmaps::point_failure(gmmaps::fail(gmmaps::InvalidArgument, "maps_gui_to_world: x and y must be numbers"));
        double sx, sy;
        [e guiScaleX:&sx y:&sy];
        CGPoint hp = CGPointMake(x * sx, y * sy);
        CLLocationCoordinate2D c = [e.view convertPoint:hp toCoordinateFromView:gm_host()];
        CGPoint in_map = [e.view convertPoint:hp fromView:gm_host()];
        MapsPoint p{};
        p.error = gmmaps::Ok;
        p.latitude = c.latitude;
        p.longitude = c.longitude;
        p.x = x;
        p.y = y;
        p.visible = CGRectContainsPoint(e.view.bounds, in_map);
        gmmaps::ok();
        return p;
    });
}

MapsPoint maps_world_to_gui(std::int32_t map, double latitude, double longitude)
{
    return on_main([&]() -> MapsPoint {
        GMMapEntry* e = find_map(map, "maps_world_to_gui");
        if (!e) return gmmaps::point_failure(gmmaps::InvalidHandle);
        if (!gmmaps::valid_lat(latitude) || !gmmaps::valid_lon(longitude))
            return gmmaps::point_failure(gmmaps::fail(gmmaps::InvalidArgument, "maps_world_to_gui: latitude must be -90..90 and longitude -180..180"));
        CLLocationCoordinate2D c = CLLocationCoordinate2DMake(latitude, longitude);
        CGPoint in_map = [e.view convertCoordinate:c toPointToView:e.view];
        CGPoint g = [e guiForCoordinate:c];
        MapsPoint p{};
        p.error = gmmaps::Ok;
        p.latitude = latitude;
        p.longitude = longitude;
        p.x = g.x;
        p.y = g.y;
        p.visible = CGRectContainsPoint(e.view.bounds, in_map);
        gmmaps::ok();
        return p;
    });
}

// ------------------------------------------------------------------------------------------------- markers

static bool apply_marker_fields(GMMarker* m, const MapsMarker& o, bool& rebuild, std::string& err)
{
    if (o.latitude || o.longitude)
    {
        double lat = o.latitude.value_or(m.coordinate.latitude), lon = o.longitude.value_or(m.coordinate.longitude);
        if (!gmmaps::valid_lat(lat) || !gmmaps::valid_lon(lon))
        {
            err = "latitude must be -90..90 and longitude -180..180";
            return false;
        }
        m.coordinate = CLLocationCoordinate2DMake(lat, lon);
    }
    if (o.title) m.title = ns(*o.title);
    if (o.color) m.color = *o.color;
    if (o.alpha) m.alpha = clampd(*o.alpha, 0, 1);
    if (o.rotation) m.rotation = *o.rotation;
    if (o.flat) m.flat = *o.flat;
    if (o.anchor_x) m.anchorX = clampd(*o.anchor_x, 0, 1);
    if (o.anchor_y) m.anchorY = clampd(*o.anchor_y, 0, 1);
    if (o.z_index) m.zIndex = *o.z_index;
    if (o.visible) m.shown = *o.visible;
    (void)rebuild;
    return true;
}

std::int32_t maps_marker_add(std::int32_t map, const MapsMarker& marker)
{
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_marker_add");
        if (!e) return gmmaps::InvalidHandle;
        if (!marker.latitude || !marker.longitude)
            return gmmaps::fail(gmmaps::InvalidArgument, "maps_marker_add: latitude and longitude are required");
        GMMarker* m = [GMMarker new];
        m.mid = e.nextId;
        m.color = 0x0000FF; // c_red
        m.alpha = 1;
        m.anchorX = 0.5;
        m.anchorY = 1.0;
        m.shown = YES;
        m.imageScale = 1;
        bool rebuild = false;
        std::string err;
        if (!apply_marker_fields(m, marker, rebuild, err)) return gmmaps::fail(gmmaps::InvalidArgument, "maps_marker_add: " + err);
        e.nextId++;
        e.markers[@(m.mid)] = m;
        [e.view addAnnotation:m];
        gmmaps::ok();
        return m.mid;
    });
}

std::int32_t maps_marker_update(std::int32_t map, std::int32_t marker, const MapsMarker& changes)
{
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_marker_update");
        if (!e) return gmmaps::InvalidHandle;
        GMMarker* m = find_marker(e, marker, "maps_marker_update");
        if (!m) return gmmaps::InvalidHandle;
        bool rebuild = false;
        std::string err;
        if (!apply_marker_fields(m, changes, rebuild, err)) return gmmaps::fail(gmmaps::InvalidArgument, "maps_marker_update: " + err);
        [e refreshMarker:m rebuild:NO];
        return gmmaps::ok();
    });
}

std::int32_t maps_marker_set_position(std::int32_t map, std::int32_t marker, double latitude, double longitude)
{
    if (!gmmaps::valid_lat(latitude) || !gmmaps::valid_lon(longitude))
        return gmmaps::fail(gmmaps::InvalidArgument, "maps_marker_set_position: latitude must be -90..90 and longitude -180..180");
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_marker_set_position");
        if (!e) return gmmaps::InvalidHandle;
        GMMarker* m = find_marker(e, marker, "maps_marker_set_position");
        if (!m) return gmmaps::InvalidHandle;
        m.coordinate = CLLocationCoordinate2DMake(latitude, longitude);
        return gmmaps::ok();
    });
}

std::int32_t maps_marker_set_image(std::int32_t map, std::int32_t marker, GMBuffer buffer, std::int32_t offset, std::int32_t width, std::int32_t height, double scale)
{
    if (width <= 0 || height <= 0 || width > 1024 || height > 1024 || offset < 0 || !(scale > 0) || !gmmaps::finite(scale))
        return gmmaps::fail(gmmaps::InvalidArgument, "maps_marker_set_image: needs 1..1024 pixels per side, offset >= 0 and scale > 0");
    const std::uint64_t need = (std::uint64_t)width * (std::uint64_t)height * 4;
    if (!buffer.data() || (std::uint64_t)offset + need > buffer.length())
        return gmmaps::fail(gmmaps::InvalidArgument, "maps_marker_set_image: the buffer holds fewer than width * height * 4 bytes after offset");
    // Copy the pixels now: the GameMaker buffer may change after this call returns.
    NSData* pixels = [NSData dataWithBytes:static_cast<const std::uint8_t*>(buffer.data()) + offset length:(NSUInteger)need];
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_marker_set_image");
        if (!e) return gmmaps::InvalidHandle;
        GMMarker* m = find_marker(e, marker, "maps_marker_set_image");
        if (!m) return gmmaps::InvalidHandle;
        CGDataProviderRef provider = CGDataProviderCreateWithCFData((__bridge CFDataRef)pixels);
        CGColorSpaceRef cs = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
        CGImageRef img = CGImageCreate((size_t)width, (size_t)height, 8, 32, (size_t)width * 4, cs,
                                       (CGBitmapInfo)kCGImageAlphaLast | kCGBitmapByteOrderDefault, provider, nullptr, false,
                                       kCGRenderingIntentDefault);
        CGColorSpaceRelease(cs);
        CGDataProviderRelease(provider);
        if (!img) return gmmaps::fail(gmmaps::Failed, "maps_marker_set_image: could not make an image from the pixels");
        bool had_image = m.image != nil;
        m.image = (__bridge_transfer id)img;
        m.imageScale = scale;
        [e refreshMarker:m rebuild:!had_image];
        return gmmaps::ok();
    });
}

std::int32_t maps_marker_clear_image(std::int32_t map, std::int32_t marker)
{
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_marker_clear_image");
        if (!e) return gmmaps::InvalidHandle;
        GMMarker* m = find_marker(e, marker, "maps_marker_clear_image");
        if (!m) return gmmaps::InvalidHandle;
        if (m.image)
        {
            m.image = nil;
            [e refreshMarker:m rebuild:YES];
        }
        return gmmaps::ok();
    });
}

std::int32_t maps_marker_remove(std::int32_t map, std::int32_t marker)
{
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_marker_remove");
        if (!e) return gmmaps::InvalidHandle;
        GMMarker* m = find_marker(e, marker, "maps_marker_remove");
        if (!m) return gmmaps::InvalidHandle;
        [e.view removeAnnotation:m];
        [e.markers removeObjectForKey:@(marker)];
        return gmmaps::ok();
    });
}

// ------------------------------------------------------------------------------------------------- shapes

std::int32_t maps_polyline_add(std::int32_t map, const std::vector<double>& points, const std::optional<MapsShapeStyle>& style)
{
    std::vector<CLLocationCoordinate2D> pts;
    if (read_points(points, 2, pts, "maps_polyline_add") != gmmaps::Ok) return gmmaps::InvalidArgument;
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_polyline_add");
        if (!e) return gmmaps::InvalidHandle;
        GMShape* s = new_shape(e, 0);
        s->pts = pts;
        return add_shape(e, s, style);
    });
}

std::int32_t maps_polygon_add(std::int32_t map, const std::vector<double>& points, const std::optional<MapsShapeStyle>& style)
{
    std::vector<CLLocationCoordinate2D> pts;
    if (read_points(points, 3, pts, "maps_polygon_add") != gmmaps::Ok) return gmmaps::InvalidArgument;
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_polygon_add");
        if (!e) return gmmaps::InvalidHandle;
        GMShape* s = new_shape(e, 1);
        s->pts = pts;
        return add_shape(e, s, style);
    });
}

std::int32_t maps_circle_add(std::int32_t map, double latitude, double longitude, double radius, const std::optional<MapsShapeStyle>& style)
{
    if (!gmmaps::valid_lat(latitude) || !gmmaps::valid_lon(longitude) || !gmmaps::finite(radius) || radius <= 0)
        return gmmaps::fail(gmmaps::InvalidArgument, "maps_circle_add: needs a valid latitude / longitude and radius > 0");
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_circle_add");
        if (!e) return gmmaps::InvalidHandle;
        GMShape* s = new_shape(e, 2);
        s.lat = latitude;
        s.lon = longitude;
        s.radius = radius;
        return add_shape(e, s, style);
    });
}

std::int32_t maps_shape_set_points(std::int32_t map, std::int32_t shape, const std::vector<double>& points)
{
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_shape_set_points");
        if (!e) return gmmaps::InvalidHandle;
        GMShape* s = find_shape(e, shape, "maps_shape_set_points");
        if (!s) return gmmaps::InvalidHandle;
        if (s.kind == 2) return gmmaps::fail(gmmaps::InvalidArgument, "maps_shape_set_points: shape is a circle (use maps_circle_set)");
        std::vector<CLLocationCoordinate2D> pts;
        if (read_points(points, s.kind == 1 ? 3 : 2, pts, "maps_shape_set_points") != gmmaps::Ok) return gmmaps::InvalidArgument;
        s->pts = pts;
        [e restack];
        return gmmaps::ok();
    });
}

std::int32_t maps_circle_set(std::int32_t map, std::int32_t shape, double latitude, double longitude, double radius)
{
    if (!gmmaps::valid_lat(latitude) || !gmmaps::valid_lon(longitude) || !gmmaps::finite(radius) || radius <= 0)
        return gmmaps::fail(gmmaps::InvalidArgument, "maps_circle_set: needs a valid latitude / longitude and radius > 0");
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_circle_set");
        if (!e) return gmmaps::InvalidHandle;
        GMShape* s = find_shape(e, shape, "maps_circle_set");
        if (!s) return gmmaps::InvalidHandle;
        if (s.kind != 2) return gmmaps::fail(gmmaps::InvalidArgument, "maps_circle_set: shape is not a circle");
        s.lat = latitude;
        s.lon = longitude;
        s.radius = radius;
        [e restack];
        return gmmaps::ok();
    });
}

std::int32_t maps_shape_set_style(std::int32_t map, std::int32_t shape, const MapsShapeStyle& style)
{
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_shape_set_style");
        if (!e) return gmmaps::InvalidHandle;
        GMShape* s = find_shape(e, shape, "maps_shape_set_style");
        if (!s) return gmmaps::InvalidHandle;
        read_style(s, style);
        [e restack];
        return gmmaps::ok();
    });
}

std::int32_t maps_shape_remove(std::int32_t map, std::int32_t shape)
{
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_shape_remove");
        if (!e) return gmmaps::InvalidHandle;
        GMShape* s = find_shape(e, shape, "maps_shape_remove");
        if (!s) return gmmaps::InvalidHandle;
        if (s.overlay) [e.view removeOverlay:s.overlay];
        [e.shapes removeObjectForKey:@(shape)];
        return gmmaps::ok();
    });
}

std::int32_t maps_clear(std::int32_t map)
{
    return on_main([&]() -> std::int32_t {
        GMMapEntry* e = find_map(map, "maps_clear");
        if (!e) return gmmaps::InvalidHandle;
        [e.view removeAnnotations:e.markers.allValues];
        for (GMShape* s in e.shapes.allValues)
            if (s.overlay) [e.view removeOverlay:s.overlay];
        [e.markers removeAllObjects];
        [e.shapes removeAllObjects];
        return gmmaps::ok();
    });
}

// ------------------------------------------------------------------------------------------------- permission

static GMMapsLocationAuth* auth()
{
    if (!g_auth)
    {
        g_auth = [GMMapsLocationAuth new];
        g_auth.manager = [CLLocationManager new];
        g_auth.manager.delegate = g_auth;
    }
    return g_auth;
}

std::int32_t maps_location_permission_status()
{
    return on_main([] { return gm_permission_from([auth() status]); });
}

std::int32_t maps_location_permission_request(const GMFunction& callback)
{
    return on_main([&]() -> std::int32_t {
        auto answer = [&](int32_t status, int32_t error, const std::string& msg) {
            MapsPermissionResult r{};
            r.status = status;
            r.error = error;
            r.message = msg;
            callback.call(r);
        };
        if (g_permission_cb)
        {
            int32_t err = gmmaps::fail(gmmaps::Busy, "maps_location_permission_request: a question is already open");
            answer(gm_permission_from([auth() status]), err, gmmaps::last_error());
            return err;
        }
        CLAuthorizationStatus s = [auth() status];
        if (s != kCLAuthorizationStatusNotDetermined)
        {
            answer(gm_permission_from(s), gmmaps::Ok, "");
            return gmmaps::ok();
        }
        NSDictionary* info = NSBundle.mainBundle.infoDictionary;
        if (!info[@"NSLocationWhenInUseUsageDescription"] && !info[@"NSLocationUsageDescription"] &&
            !info[@"NSLocationAlwaysAndWhenInUseUsageDescription"])
        {
            int32_t err = gmmaps::fail(gmmaps::Failed, "maps_location_permission_request: Info.plist has no NSLocationWhenInUseUsageDescription "
                                                       "(set the GMMaps extension option location_usage)");
            answer((int32_t)MapsLocationPermission::NotDetermined, err, gmmaps::last_error());
            return err;
        }
        g_permission_cb = callback;
#if TARGET_OS_IPHONE
        [auth().manager requestWhenInUseAuthorization];
#else
        if (@available(macOS 10.15, *)) [auth().manager requestWhenInUseAuthorization];
        else [auth().manager startUpdatingLocation];
#endif
        return gmmaps::ok();
    });
}

// ------------------------------------------------------------------------------------------------- geocoding

static MapsPlace place_from(CLPlacemark* p)
{
    MapsPlace r{};
    r.latitude = p.location.coordinate.latitude;
    r.longitude = p.location.coordinate.longitude;
    r.name = str(p.name);
    r.street = str(p.thoroughfare);
    r.house_number = str(p.subThoroughfare);
    r.city = str(p.locality);
    r.region = str(p.administrativeArea);
    r.postal_code = str(p.postalCode);
    r.country = str(p.country);
    r.country_code = str(p.ISOcountryCode);
    NSMutableArray* parts = [NSMutableArray array];
    NSString* street = p.thoroughfare ? (p.subThoroughfare ? [NSString stringWithFormat:@"%@ %@", p.subThoroughfare, p.thoroughfare] : p.thoroughfare) : nil;
    if (p.name && (!street || ![p.name isEqualToString:street])) [parts addObject:p.name];
    if (street) [parts addObject:street];
    NSString* city = p.locality ? (p.postalCode ? [NSString stringWithFormat:@"%@ %@", p.postalCode, p.locality] : p.locality) : p.postalCode;
    if (city) [parts addObject:city];
    if (p.administrativeArea && ![p.administrativeArea isEqualToString:p.locality ?: @""]) [parts addObject:p.administrativeArea];
    if (p.country) [parts addObject:p.country];
    r.formatted = str([parts componentsJoinedByString:@", "]);
    return r;
}

static int32_t geocode_error(NSError* error, std::string& msg)
{
    msg = str(error.localizedDescription);
    if ([error.domain isEqualToString:kCLErrorDomain])
    {
        switch (error.code)
        {
        case kCLErrorGeocodeFoundNoResult:
        case kCLErrorGeocodeFoundPartialResult: msg = "no place found"; return gmmaps::NotFound;
        case kCLErrorGeocodeCanceled: msg = "cancelled"; return gmmaps::Cancelled;
        case kCLErrorNetwork: return gmmaps::Network;
        default: break;
        }
    }
    return gmmaps::Failed;
}

static int32_t start_geocode(int max_results, const GMFunction& callback, const char* fn,
                             void (^start)(CLGeocoder*, CLGeocodeCompletionHandler))
{
    return on_main([&]() -> std::int32_t {
        if (!g_jobs) g_jobs = [NSMutableSet set];
        if ((int)g_jobs.count >= gmmaps::kMaxPendingRequests)
        {
            int32_t err = gmmaps::fail(gmmaps::Busy, std::string(fn) + ": too many requests running");
            callback.call(gmmaps::geocode_failure(0, err, gmmaps::last_error()));
            return err;
        }
        int32_t request = gmmaps::next_request_id();
        int limit = max_results <= 0 ? 5 : std::min(max_results, 20);
        CLGeocoder* geocoder = [CLGeocoder new];
        [g_jobs addObject:geocoder];
        g_job_callbacks[request] = GMJob{false, callback};
        GMFunction cb = callback;
        start(geocoder, ^(NSArray<CLPlacemark*>* placemarks, NSError* error) {
            if (!finish_job(geocoder, request)) return;
            MapsGeocodeResult r{};
            r.request = request;
            if (error && placemarks.count == 0)
            {
                r.error = geocode_error(error, r.message);
            }
            else
            {
                for (CLPlacemark* p in placemarks)
                {
                    if ((int)r.places.size() >= limit) break;
                    if (p.location) r.places.push_back(place_from(p));
                }
                r.error = r.places.empty() ? gmmaps::NotFound : gmmaps::Ok;
                if (r.places.empty()) r.message = "no place found";
            }
            cb.call(r);
        });
        gmmaps::ok();
        return request;
    });
}

std::int32_t maps_geocode(std::string_view address, std::int32_t max_results, const GMFunction& callback)
{
    NSString* text = [ns(address) stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (text.length == 0)
    {
        int32_t err = gmmaps::fail(gmmaps::InvalidArgument, "maps_geocode: empty address");
        callback.call(gmmaps::geocode_failure(0, err, gmmaps::last_error()));
        return err;
    }
    return start_geocode(max_results, callback, "maps_geocode", ^(CLGeocoder* g, CLGeocodeCompletionHandler done) {
        [g geocodeAddressString:text completionHandler:done];
    });
}

std::int32_t maps_reverse_geocode(double latitude, double longitude, std::int32_t max_results, const GMFunction& callback)
{
    if (!gmmaps::valid_lat(latitude) || !gmmaps::valid_lon(longitude))
    {
        int32_t err = gmmaps::fail(gmmaps::InvalidArgument, "maps_reverse_geocode: latitude must be -90..90 and longitude -180..180");
        callback.call(gmmaps::geocode_failure(0, err, gmmaps::last_error()));
        return err;
    }
    CLLocation* loc = [[CLLocation alloc] initWithLatitude:latitude longitude:longitude];
    return start_geocode(max_results, callback, "maps_reverse_geocode", ^(CLGeocoder* g, CLGeocodeCompletionHandler done) {
        [g reverseGeocodeLocation:loc completionHandler:done];
    });
}

// ------------------------------------------------------------------------------------------------- snapshots

static bool image_to_rgba(CGImageRef img, int w, int h, std::vector<std::uint8_t>& out)
{
    if (!img) return false;
    out.assign((size_t)w * h * 4, 0);
    CGColorSpaceRef cs = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    CGContextRef ctx = CGBitmapContextCreate(out.data(), (size_t)w, (size_t)h, 8, (size_t)w * 4, cs,
                                             (CGBitmapInfo)kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(cs);
    if (!ctx) return false;
    CGContextSetInterpolationQuality(ctx, kCGInterpolationHigh);
    CGContextDrawImage(ctx, CGRectMake(0, 0, w, h), img);
    CGContextRelease(ctx);
    return true;
}

std::int32_t maps_snapshot(const MapsSnapshotOptions& o, const GMFunction& callback)
{
    auto fail_now = [&](int32_t code, const std::string& msg) {
        gmmaps::fail(code, msg);
        callback.call(gmmaps::snapshot_failure(0, code, msg));
        return code;
    };
    if (!gmmaps::valid_lat(o.latitude) || !gmmaps::valid_lon(o.longitude) || !gmmaps::finite(o.zoom) || o.zoom < 0 || o.zoom > 22)
        return fail_now(gmmaps::InvalidArgument, "maps_snapshot: needs a valid latitude / longitude and zoom 0..22");
    if (o.width < 1 || o.height < 1 || o.width > gmmaps::kMaxImageSide || o.height > gmmaps::kMaxImageSide)
        return fail_now(gmmaps::InvalidArgument, "maps_snapshot: width and height must be 1..2048");
    if (o.style_url) return fail_now(gmmaps::Unsupported, "maps_snapshot: MapKit has no custom style URLs");
    int type = o.type ? (int)*o.type : (int)MapsType::Standard;
    if (type < 0 || type > 4) return fail_now(type == 5 ? gmmaps::Unsupported : gmmaps::InvalidArgument, "maps_snapshot: unsupported MapsType");
    if (gmmaps::snapshot_count() >= gmmaps::kMaxSnapshots)
        return fail_now(gmmaps::LimitReached, "maps_snapshot: 32 snapshots are waiting for maps_snapshot_read / maps_snapshot_free");

    return on_main([&]() -> std::int32_t {
        if (!g_jobs) g_jobs = [NSMutableSet set];
        if ((int)g_jobs.count >= gmmaps::kMaxPendingRequests) return fail_now(gmmaps::Busy, "maps_snapshot: too many requests running");
        int32_t request = gmmaps::next_request_id();
        int w = o.width, h = o.height;
        MKMapSnapshotOptions* opt = [MKMapSnapshotOptions new];
        opt.size = CGSizeMake(w, h);
        opt.camera = [MKMapCamera cameraLookingAtCenterCoordinate:CLLocationCoordinate2DMake(o.latitude, o.longitude)
                                                     fromDistance:distance_for_zoom(o.latitude, o.zoom, h)
                                                            pitch:clampd(o.tilt.value_or(0), 0, 60)
                                                          heading:std::fmod(o.bearing.value_or(0) + 360.0, 360.0)];
        BOOL dark = type == (int)MapsType::Dark;
        opt.mapType = type == (int)MapsType::Muted ? MKMapTypeMutedStandard
                    : type == (int)MapsType::Satellite ? MKMapTypeSatellite
                    : type == (int)MapsType::Hybrid ? MKMapTypeHybrid
                                                    : MKMapTypeStandard;
#if TARGET_OS_IPHONE
        if (@available(iOS 13.0, *))
            opt.traitCollection = [UITraitCollection traitCollectionWithTraitsFromCollections:@[
                [UITraitCollection traitCollectionWithDisplayScale:1],
                [UITraitCollection traitCollectionWithUserInterfaceStyle:dark ? UIUserInterfaceStyleDark : UIUserInterfaceStyleLight]
            ]];
        else
            opt.scale = 1;
#else
        opt.appearance = [NSAppearance appearanceNamed:dark ? NSAppearanceNameDarkAqua : NSAppearanceNameAqua];
#endif
        MKMapSnapshotter* snap = [[MKMapSnapshotter alloc] initWithOptions:opt];
        [g_jobs addObject:snap];
        g_job_callbacks[request] = GMJob{true, callback};
        GMFunction cb = callback;
        [snap startWithQueue:dispatch_get_main_queue()
           completionHandler:^(MKMapSnapshot* snapshot, NSError* error) {
               if (!finish_job(snap, request)) return;
               MapsSnapshotResult r{};
               r.request = request;
               if (!snapshot)
               {
                   r.error = [error.domain isEqualToString:NSURLErrorDomain] ? gmmaps::Network : gmmaps::Failed;
                   r.message = "MapKit snapshot failed: " + str(error.localizedDescription);
                   cb.call(r);
                   return;
               }
#if TARGET_OS_IPHONE
               CGImageRef img = snapshot.image.CGImage;
#else
               NSRect rect = NSMakeRect(0, 0, w, h);
               CGImageRef img = [snapshot.image CGImageForProposedRect:&rect context:nil hints:nil];
#endif
               std::vector<std::uint8_t> rgba;
               if (!image_to_rgba(img, w, h, rgba))
               {
                   r.error = gmmaps::Failed;
                   r.message = "maps_snapshot: could not read the image";
               }
               else if (!gmmaps::snapshot_store(request, w, h, std::move(rgba)))
               {
                   r.error = gmmaps::LimitReached;
                   r.message = "maps_snapshot: 32 snapshots are waiting for maps_snapshot_read / maps_snapshot_free";
               }
               else
               {
                   r.error = gmmaps::Ok;
                   r.width = w;
                   r.height = h;
                   r.size = w * h * 4;
               }
               cb.call(r);
           }];
        gmmaps::ok();
        return request;
    });
}

std::int32_t maps_snapshot_read(std::int32_t request, GMBuffer buffer, std::int32_t offset)
{
    return gmmaps::snapshot_read(request, buffer.data(), buffer.length(), offset);
}

std::int32_t maps_snapshot_free(std::int32_t request) { return gmmaps::snapshot_free(request); }
