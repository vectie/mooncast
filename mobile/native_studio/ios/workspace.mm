#import <UIKit/UIKit.h>
#import <AVKit/AVKit.h>

#include "../common/studio_surface.h"

#include <memory>
#include <vector>

namespace {
NSString *const serverPreference = @"MooncastServer";

UIColor *backgroundColor() {
  return [UIColor colorWithRed:8.0/255 green:10.0/255 blue:14.0/255 alpha:1.0];
}

NSURL *serverAddress(NSString *text) {
  NSURLComponents *address = [NSURLComponents componentsWithString:
      [text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet]];
  NSString *host = address.host.lowercaseString;
  NSString *scheme = address.scheme.lowercaseString;
  if (!host.length || address.user || address.password || address.query || address.fragment ||
      (address.port && (address.port.integerValue < 1 || address.port.integerValue > 65535)) ||
      (address.path.length && ![address.path isEqualToString:@"/"])) return nil;
  BOOL local = [host isEqualToString:@"localhost"] || [host isEqualToString:@"127.0.0.1"];
  if (![scheme isEqualToString:@"https"] && !(local && [scheme isEqualToString:@"http"])) return nil;
  address.path = @"";
  return address.URL;
}
}

@interface StudioCanvas : UIView
@property(nonatomic, copy) void (^receiveEffect)(NSDictionary *);
- (void)send:(NSDictionary *)event;
@end

@implementation StudioCanvas {
  std::unique_ptr<mooncast::StudioSurface> _surface;
  std::vector<uint8_t> _pixels;
  BOOL _pending;
  CGFloat _lastPan;
}

- (instancetype)initWithFrame:(CGRect)frame {
  if ((self = [super initWithFrame:frame])) {
    self.backgroundColor = backgroundColor();
    self.contentMode = UIViewContentModeRedraw;
    NSURL *url = [NSBundle.mainBundle URLForResource:@"NotoSans" withExtension:@"ttf"];
    NSData *font = url ? [NSData dataWithContentsOfURL:url] : nil;
    _surface = std::make_unique<mooncast::StudioSurface>(font.bytes, font.length, [](void *context) {
      [(__bridge StudioCanvas *)context requestFrame];
    }, (__bridge void *)self);
    auto *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tap:)];
    auto *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(pan:)];
    [tap requireGestureRecognizerToFail:pan];
    [self addGestureRecognizer:tap];
    [self addGestureRecognizer:pan];
  }
  return self;
}

- (void)tap:(UITapGestureRecognizer *)tap {
  CGPoint point = [tap locationInView:self];
  _surface->raster.tap(point.x, point.y);
}

- (void)pan:(UIPanGestureRecognizer *)gesture {
  CGFloat y = [gesture translationInView:self].y;
  if (gesture.state == UIGestureRecognizerStateBegan) _lastPan = 0;
  if (gesture.state == UIGestureRecognizerStateBegan || gesture.state == UIGestureRecognizerStateChanged) {
    _surface->raster.scroll(0, _lastPan - y);
    _lastPan = y;
  }
}

- (void)send:(NSDictionary *)event {
  NSData *data = [NSJSONSerialization dataWithJSONObject:event options:0 error:nil];
  if (data.length) _surface->send(std::string_view(static_cast<const char *>(data.bytes), data.length));
}

- (void)requestFrame {
  [self setNeedsDisplay];
  if (_pending) return;
  _pending = YES;
  dispatch_async(dispatch_get_main_queue(), ^{
    self->_pending = NO;
    if (!self->_surface->raster.ready()) return;
    for (auto effect = self->_surface->next(); !effect.empty(); effect = self->_surface->next()) {
      NSData *bytes = [NSData dataWithBytes:effect.data() length:effect.size()];
      NSDictionary *value = [NSJSONSerialization JSONObjectWithData:bytes options:0 error:nil];
      if (self.receiveEffect && [value isKindOfClass:NSDictionary.class]) self.receiveEffect(value);
    }
  });
}

- (void)drawRect:(CGRect)rect {
  [super drawRect:rect];
  CGFloat scale = self.contentScaleFactor;
  int width = static_cast<int>(CGRectGetWidth(self.bounds) * scale);
  int height = static_cast<int>(CGRectGetHeight(self.bounds) * scale);
  if (width <= 0 || height <= 0) return;
  const size_t stride = static_cast<size_t>(width) * 4;
  _pixels.resize(stride * height);
  if (!_surface->raster.paint({_pixels.data(), width, height, stride}, scale)) return;
  CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
  CGContextRef bitmap = CGBitmapContextCreate(_pixels.data(), width, height, 8, stride, space, kCGImageAlphaNoneSkipLast);
  CGColorSpaceRelease(space);
  if (!bitmap) return;
  CGImageRef image = CGBitmapContextCreateImage(bitmap);
  CGContextRelease(bitmap);
  if (!image) return;
  [[UIImage imageWithCGImage:image scale:scale orientation:UIImageOrientationUp] drawInRect:self.bounds];
  CGImageRelease(image);
}
@end

@interface NativeStudioTransportDelegate : NSObject <NSURLSessionTaskDelegate>
@end

@implementation NativeStudioTransportDelegate
- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task
    willPerformHTTPRedirection:(NSHTTPURLResponse *)response newRequest:(NSURLRequest *)request
    completionHandler:(void (^)(NSURLRequest *))completion {
  completion(nil);
}
@end

@interface NativeStudioController : UIViewController
@end

@implementation NativeStudioController {
  StudioCanvas *_canvas;
  NSURL *_origin;
  NSURLSession *_transport;
  NSString *_clientID;
}

- (void)viewDidLoad {
  [super viewDidLoad];
  self.view.backgroundColor = backgroundColor();
  _clientID = NSUUID.UUID.UUIDString;
  NSURLSessionConfiguration *config = NSURLSessionConfiguration.ephemeralSessionConfiguration;
  config.timeoutIntervalForRequest = 24;
  _transport = [NSURLSession sessionWithConfiguration:config
      delegate:[[NativeStudioTransportDelegate alloc] init] delegateQueue:nil];
  _canvas = [[StudioCanvas alloc] initWithFrame:CGRectZero];
  _canvas.translatesAutoresizingMaskIntoConstraints = NO;
  [self.view addSubview:_canvas];
  UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
  [NSLayoutConstraint activateConstraints:@[
    [_canvas.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor],
    [_canvas.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor],
    [_canvas.topAnchor constraintEqualToAnchor:safe.topAnchor],
    [_canvas.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor],
  ]];
  __weak NativeStudioController *owner = self;
  _canvas.receiveEffect = ^(NSDictionary *effect) { [owner apply:effect]; };
  NSURL *saved = serverAddress([NSUserDefaults.standardUserDefaults stringForKey:serverPreference]);
  if (saved) [self connect:saved];
}

- (void)dealloc {
  [_transport invalidateAndCancel];
}

- (void)connect:(NSURL *)server {
  _origin = server;
  [NSUserDefaults.standardUserDefaults setObject:server.absoluteString forKey:serverPreference];
  [_canvas send:@{@"event": @"connect", @"client": _clientID}];
}

- (NSURL *)resource:(NSString *)path {
  if (!_origin || ![path hasPrefix:@"/api/"]) return nil;
  return [NSURL URLWithString:[_origin.absoluteString stringByAppendingString:path]];
}

- (void)apply:(NSDictionary *)effect {
  NSString *kind = effect[@"effect"];
  if ([kind isEqualToString:@"http"]) {
    [self request:effect];
  } else if ([kind isEqualToString:@"edit"]) {
    [self edit:effect];
  } else if ([kind isEqualToString:@"media"]) {
    NSURL *url = [self resource:effect[@"path"]];
    if (!url) return;
    AVPlayerViewController *player = [[AVPlayerViewController alloc] init];
    player.player = [AVPlayer playerWithURL:url];
    [self presentViewController:player animated:YES completion:^{ [player.player play]; }];
  }
}

- (void)request:(NSDictionary *)effect {
  NSNumber *identifier = effect[@"id"];
  NSURL *url = [self resource:effect[@"path"]];
  NSString *verb = effect[@"method"];
  if (!url || !([verb isEqualToString:@"GET"] || [verb isEqualToString:@"POST"])) {
    [_canvas send:@{@"event": @"reply", @"id": identifier, @"status": @0}];
    return;
  }
  NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
  request.HTTPMethod = verb;
  request.timeoutInterval = [effect[@"timeout_seconds"] doubleValue];
  [request setValue:@"application/json" forHTTPHeaderField:@"Accept"];
  if ([verb isEqualToString:@"POST"]) {
    [request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    request.HTTPBody = [NSJSONSerialization dataWithJSONObject:effect[@"body"] options:0 error:nil];
  }
  __weak StudioCanvas *canvas = _canvas;
  [[_transport dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
    NSInteger status = error || ![response isKindOfClass:NSHTTPURLResponse.class]
        ? 0 : ((NSHTTPURLResponse *)response).statusCode;
    id body = !error && data.length && data.length < 24 * 1024 * 1024
        ? [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingFragmentsAllowed error:nil] : nil;
    dispatch_async(dispatch_get_main_queue(), ^{
      [canvas send:@{@"event": @"reply", @"id": identifier, @"status": @(status),
        @"body": body ?: NSNull.null}];
    });
  }] resume];
}

- (void)sendEdit:(NSString *)field value:(NSString *)value {
  [_canvas send:@{@"event": @"edit", @"field": field, @"value": value}];
}

- (void)editMultiline:(NSDictionary *)effect {
  UIViewController *editor = [[UIViewController alloc] init];
  editor.title = effect[@"label"];
  editor.view.backgroundColor = UIColor.systemBackgroundColor;
  UITextView *input = [[UITextView alloc] init];
  input.translatesAutoresizingMaskIntoConstraints = NO;
  input.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
  input.text = effect[@"value"];
  input.accessibilityLabel = editor.title;
  if ([effect[@"field"] isEqualToString:@"artifact-content"]) {
    input.autocorrectionType = UITextAutocorrectionTypeNo;
    input.autocapitalizationType = UITextAutocapitalizationTypeNone;
    input.smartQuotesType = UITextSmartQuotesTypeNo;
    input.smartDashesType = UITextSmartDashesTypeNo;
  }
  [editor.view addSubview:input];
  UILayoutGuide *safe = editor.view.safeAreaLayoutGuide;
  [NSLayoutConstraint activateConstraints:@[
    [input.topAnchor constraintEqualToAnchor:safe.topAnchor],
    [input.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:14],
    [input.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-14],
    [input.bottomAnchor constraintEqualToAnchor:editor.view.keyboardLayoutGuide.topAnchor],
  ]];
  __weak NativeStudioController *owner = self;
  __weak UITextView *fieldView = input;
  UIAction *cancel = [UIAction actionWithTitle:@"Cancel" image:nil identifier:nil
      handler:^(__kindof UIAction *action) {
        [owner dismissViewControllerAnimated:YES completion:nil];
      }];
  UIAction *done = [UIAction actionWithTitle:@"Done" image:nil identifier:nil
      handler:^(__kindof UIAction *action) {
        NSString *value = fieldView.text ?: @"";
        [owner dismissViewControllerAnimated:YES completion:^{
          [owner sendEdit:effect[@"field"] value:value];
        }];
      }];
  editor.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithPrimaryAction:cancel menu:nil];
  editor.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithPrimaryAction:done menu:nil];
  [self presentViewController:[[UINavigationController alloc] initWithRootViewController:editor]
      animated:YES completion:^{ [fieldView becomeFirstResponder]; }];
}

- (void)edit:(NSDictionary *)effect {
  NSString *field = effect[@"field"];
  if ([@[@"annotation", @"objective", @"artifact-content", @"artifact-note", @"decision-note"] containsObject:field]) {
    [self editMultiline:effect];
    return;
  }
  BOOL server = [field isEqualToString:@"server"];
  UIAlertController *alert = [UIAlertController alertControllerWithTitle:effect[@"label"]
      message:nil preferredStyle:UIAlertControllerStyleAlert];
  [alert addTextFieldWithConfigurationHandler:^(UITextField *input) {
    input.text = server && self->_origin ? self->_origin.absoluteString : effect[@"value"];
    if (server) {
      input.keyboardType = UIKeyboardTypeURL;
      input.autocorrectionType = UITextAutocorrectionTypeNo;
      input.autocapitalizationType = UITextAutocapitalizationTypeNone;
    }
  }];
  __weak UIAlertController *prompt = alert;
  [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
  [alert addAction:[UIAlertAction actionWithTitle:server ? @"Connect" : @"Done"
      style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
    NSString *value = prompt.textFields.firstObject.text ?: @"";
    if (server) {
      NSURL *url = serverAddress(value);
      if (url) [self connect:url];
      else dispatch_async(dispatch_get_main_queue(), ^{
        UIAlertController *problem = [UIAlertController alertControllerWithTitle:@"Enter an HTTPS server address."
            message:nil preferredStyle:UIAlertControllerStyleAlert];
        [problem addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleCancel handler:nil]];
        [self presentViewController:problem animated:YES completion:nil];
      });
    } else {
      [self sendEdit:field value:value];
    }
  }]];
  [self presentViewController:alert animated:YES completion:nil];
}
@end

@interface NativeStudioScene : UIResponder <UIWindowSceneDelegate>
@property(nonatomic, strong) UIWindow *window;
@end
@implementation NativeStudioScene
- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)options {
  if (![scene isKindOfClass:UIWindowScene.class]) return;
  self.window = [[UIWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
  self.window.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
  self.window.rootViewController = [[NativeStudioController alloc] init];
  [self.window makeKeyAndVisible];
}
@end

@interface NativeStudioApp : UIResponder <UIApplicationDelegate>
@end
@implementation NativeStudioApp
@end

int main(int argc, char **argv) {
  @autoreleasepool {
    return UIApplicationMain(argc, argv, nil, NSStringFromClass(NativeStudioApp.class));
  }
}
