#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>

#include "raster_host.h"

#include <memory>
#include <vector>

extern "C" void mooncast_workspace_visible(uint64_t session, int32_t visible);

namespace {
NSString *const kServerPreference = @"MooncastServer";

UIColor *workspaceBackground() {
  return [UIColor colorWithRed:8.0/255 green:10.0/255 blue:14.0/255 alpha:1];
}

NSURL *parseAddress(NSString *text, BOOL invitation) {
  NSURLComponents *address = [NSURLComponents componentsWithString:
      [text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet]];
  NSString *host = address.host.lowercaseString;
  NSString *scheme = address.scheme.lowercaseString;
  if (!host.length || address.user || address.password || address.query || address.fragment ||
      (address.port && (address.port.integerValue < 1 || address.port.integerValue > 65535))) {
    return nil;
  }
  BOOL local = [host isEqualToString:@"localhost"] || [host isEqualToString:@"127.0.0.1"];
  if (![scheme isEqualToString:@"https"] && !(local && [scheme isEqualToString:@"http"])) return nil;
  if (invitation) {
    NSRange token = [address.percentEncodedPath rangeOfString:@"^(?:/apps/mooncast)?/client/[A-Za-z0-9_-]+$"
        options:NSRegularExpressionSearch];
    if (token.location == NSNotFound) return nil;
  } else if (address.path.length && ![address.path isEqualToString:@"/"]) {
    return nil;
  } else {
    address.path = @"";
  }
  return address.URL;
}

NSInteger port(NSURL *url) {
  return url.port ? url.port.integerValue : [url.scheme.lowercaseString isEqualToString:@"https"] ? 443 : 80;
}

BOOL sameOrigin(NSURL *left, NSURL *right) {
  return left.host && right.host && !right.user && !right.password &&
         [left.scheme.lowercaseString isEqualToString:right.scheme.lowercaseString] &&
         [left.host.lowercaseString isEqualToString:right.host.lowercaseString] &&
         port(left) == port(right);
}
}

@interface WorkspaceSurface : UIView
@property(nonatomic, strong) WKWebView *browser;
- (void)showWorkspace:(BOOL)visible;
@end

@implementation WorkspaceSurface {
  std::unique_ptr<loppia::RasterHost> _host;
  std::vector<uint8_t> _pixels;
  BOOL _visible;
}

- (instancetype)initWithFrame:(CGRect)frame {
  if ((self = [super initWithFrame:frame])) {
    NSURL *url = [NSBundle.mainBundle URLForResource:@"NotoSans" withExtension:@"ttf"];
    NSData *font = url ? [NSData dataWithContentsOfURL:url] : nil;
    _host = std::make_unique<loppia::RasterHost>(font.bytes, font.length, [](void *context) {
      WorkspaceSurface *surface = (__bridge WorkspaceSurface *)context;
      [surface setNeedsLayout];
      [surface setNeedsDisplay];
    }, (__bridge void *)self);
    self.backgroundColor = workspaceBackground();
  }
  return self;
}

- (void)setBrowser:(WKWebView *)browser {
  [_browser removeFromSuperview];
  _browser = browser;
  [self insertSubview:browser atIndex:0];
  [self showWorkspace:NO];
}

- (void)showWorkspace:(BOOL)visible {
  _visible = visible;
  self.browser.hidden = !visible;
  if (_host->ready()) mooncast_workspace_visible(_host->session_id(), visible ? 1 : 0);
  [self setNeedsLayout];
  [self setNeedsDisplay];
}

- (void)layoutSubviews {
  [super layoutSubviews];
  CGRect frame = self.bounds;
  if (_host->ready()) {
    auto bounds = _host->hosted_bounds(CGRectGetWidth(frame), CGRectGetHeight(frame));
    if (bounds) frame = CGRectMake(bounds->x, bounds->y, bounds->width, bounds->height);
  }
  self.browser.frame = frame;
}

- (void)drawRect:(CGRect)rect {
  [super drawRect:rect];
  if (_visible || !_host->ready()) return;
  CGFloat scale = self.contentScaleFactor;
  int width = static_cast<int>(CGRectGetWidth(self.bounds) * scale);
  int height = static_cast<int>(CGRectGetHeight(self.bounds) * scale);
  if (width <= 0 || height <= 0) return;
  std::size_t stride = static_cast<std::size_t>(width) * 4;
  _pixels.resize(stride * height);
  if (!_host->paint({_pixels.data(), width, height, stride}, scale)) return;
  CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceRGB();
  CGContextRef bitmap = CGBitmapContextCreate(_pixels.data(), width, height, 8, stride,
      colorSpace, kCGImageAlphaNoneSkipLast);
  CGColorSpaceRelease(colorSpace);
  if (!bitmap) return;
  CGImageRef image = CGBitmapContextCreateImage(bitmap);
  CGContextRelease(bitmap);
  if (!image) return;
  [[UIImage imageWithCGImage:image scale:scale orientation:UIImageOrientationUp] drawInRect:self.bounds];
  CGImageRelease(image);
}
@end

@interface WorkspaceController : UIViewController <WKNavigationDelegate, WKUIDelegate, WKDownloadDelegate>
@end

@implementation WorkspaceController {
  WorkspaceSurface *_surface;
  UIStackView *_status;
  UILabel *_message;
  UIButton *_retry;
  NSURL *_entry;
  NSMapTable<WKDownload *, NSURL *> *_downloads;
}

- (void)viewDidLoad {
  [super viewDidLoad];
  self.view.backgroundColor = workspaceBackground();
  _downloads = [NSMapTable strongToStrongObjectsMapTable];

  _surface = [[WorkspaceSurface alloc] initWithFrame:CGRectZero];
  _surface.translatesAutoresizingMaskIntoConstraints = NO;
  [self.view addSubview:_surface];
  UIButton *back = [UIButton buttonWithType:UIButtonTypeSystem];
  [back setImage:[UIImage systemImageNamed:@"chevron.left"] forState:UIControlStateNormal];
  back.accessibilityLabel = @"Back";
  [back addTarget:self action:@selector(goBack) forControlEvents:UIControlEventTouchUpInside];
  UIButton *menu = [UIButton buttonWithType:UIButtonTypeSystem];
  [menu setImage:[UIImage systemImageNamed:@"ellipsis.circle"] forState:UIControlStateNormal];
  menu.accessibilityLabel = @"Mooncast settings";
  __weak WorkspaceController *controller = self;
  menu.menu = [UIMenu menuWithChildren:@[
    [UIAction actionWithTitle:@"Change server" image:nil identifier:nil handler:^(__kindof UIAction *action) {
      [controller askAddress:NO];
    }],
    [UIAction actionWithTitle:@"Open Client Review link" image:nil identifier:nil handler:^(__kindof UIAction *action) {
      [controller askAddress:YES];
    }],
    [UIAction actionWithTitle:@"Reload" image:nil identifier:nil handler:^(__kindof UIAction *action) {
      [controller reload];
    }],
  ]];
  menu.showsMenuAsPrimaryAction = YES;
  UIView *space = [[UIView alloc] init];
  UIStackView *bar = [[UIStackView alloc] initWithArrangedSubviews:@[back, space, menu]];
  bar.translatesAutoresizingMaskIntoConstraints = NO;
  [self.view addSubview:bar];

  _message = [[UILabel alloc] init];
  _message.textColor = UIColor.labelColor;
  _message.numberOfLines = 0;
  _message.textAlignment = NSTextAlignmentCenter;
  _message.adjustsFontForContentSizeCategory = YES;
  _message.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
  UIButton *connect = [UIButton buttonWithType:UIButtonTypeSystem];
  [connect setTitle:@"Connect" forState:UIControlStateNormal];
  [connect addTarget:self action:@selector(askServer) forControlEvents:UIControlEventTouchUpInside];
  UIButton *review = [UIButton buttonWithType:UIButtonTypeSystem];
  [review setTitle:@"Open Client Review link" forState:UIControlStateNormal];
  [review addTarget:self action:@selector(askReview) forControlEvents:UIControlEventTouchUpInside];
  _retry = [UIButton buttonWithType:UIButtonTypeSystem];
  [_retry setTitle:@"Retry" forState:UIControlStateNormal];
  [_retry addTarget:self action:@selector(reload) forControlEvents:UIControlEventTouchUpInside];
  _status = [[UIStackView alloc] initWithArrangedSubviews:@[_message, connect, review, _retry]];
  _status.axis = UILayoutConstraintAxisVertical;
  _status.spacing = 8;
  _status.translatesAutoresizingMaskIntoConstraints = NO;
  [_surface addSubview:_status];

  UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
  [NSLayoutConstraint activateConstraints:@[
    [bar.topAnchor constraintEqualToAnchor:safe.topAnchor],
    [bar.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor],
    [bar.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor],
    [bar.heightAnchor constraintEqualToConstant:44],
    [back.widthAnchor constraintEqualToConstant:44],
    [menu.widthAnchor constraintEqualToConstant:44],
    [_surface.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor],
    [_surface.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor],
    [_surface.topAnchor constraintEqualToAnchor:bar.bottomAnchor],
    [_surface.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor],
    [_status.centerYAnchor constraintEqualToAnchor:_surface.centerYAnchor],
    [_status.leadingAnchor constraintEqualToAnchor:_surface.leadingAnchor constant:24],
    [_status.trailingAnchor constraintEqualToAnchor:_surface.trailingAnchor constant:-24],
    [connect.heightAnchor constraintGreaterThanOrEqualToConstant:44],
    [review.heightAnchor constraintGreaterThanOrEqualToConstant:44],
    [_retry.heightAnchor constraintGreaterThanOrEqualToConstant:44],
  ]];

  NSString *saved = [NSUserDefaults.standardUserDefaults stringForKey:kServerPreference];
  NSURL *origin = saved ? parseAddress(saved, NO) : nil;
  if (origin) [self open:[origin URLByAppendingPathComponent:@"apps/mooncast/studio"]];
  else [self status:@"Connect to your Mooncast server" retry:NO];
}

- (void)status:(NSString *)text retry:(BOOL)retry {
  [_surface showWorkspace:NO];
  _message.text = text;
  _retry.hidden = !retry;
  _status.hidden = NO;
}

- (void)open:(NSURL *)url {
  if (!_surface.browser || !sameOrigin(_entry, url)) {
    [_surface.browser stopLoading];
    _surface.browser.navigationDelegate = nil;
    _surface.browser.UIDelegate = nil;
    WKWebViewConfiguration *config = [[WKWebViewConfiguration alloc] init];
    config.allowsInlineMediaPlayback = YES;
    WKWebView *web = [[WKWebView alloc] initWithFrame:CGRectZero configuration:config];
    web.navigationDelegate = self;
    web.UIDelegate = self;
    web.opaque = NO;
    web.backgroundColor = workspaceBackground();
    _surface.browser = web;
  }
  _entry = url;
  [self status:@"Opening Mooncast…" retry:NO];
  [_surface.browser loadRequest:[NSURLRequest requestWithURL:url]];
}

- (void)askServer { [self askAddress:NO]; }
- (void)askReview { [self askAddress:YES]; }
- (void)askAddress:(BOOL)review {
  UIAlertController *prompt = [UIAlertController
      alertControllerWithTitle:review ? @"Open Client Review link" : @"Mooncast server"
      message:nil preferredStyle:UIAlertControllerStyleAlert];
  [prompt addTextFieldWithConfigurationHandler:^(UITextField *input) {
    input.keyboardType = UIKeyboardTypeURL;
    input.autocorrectionType = UITextAutocorrectionTypeNo;
    input.autocapitalizationType = UITextAutocapitalizationTypeNone;
    input.placeholder = review ? @"https://mooncast.example.com/client/…" : @"https://mooncast.example.com";
    if (!review) input.text = [NSUserDefaults.standardUserDefaults stringForKey:kServerPreference];
  }];
  [prompt addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
  __weak UIAlertController *addressPrompt = prompt;
  [prompt addAction:[UIAlertAction actionWithTitle:review ? @"Open link" : @"Connect"
      style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
    NSURL *url = parseAddress(addressPrompt.textFields.firstObject.text, review);
    if (!url) {
      [self status:review ? @"Enter the complete Mooncast Client Review link." : @"Enter an HTTPS server address." retry:NO];
      return;
    }
    if (!review) {
      [NSUserDefaults.standardUserDefaults setObject:url.absoluteString forKey:kServerPreference];
      url = [url URLByAppendingPathComponent:@"apps/mooncast/studio"];
    }
    [self open:url];
  }]];
  [self presentViewController:prompt animated:YES completion:nil];
}

- (void)goBack {
  if (_surface.browser.canGoBack) [_surface.browser goBack];
}

- (void)reload {
  if (!_entry) [self askServer];
  else if (_status.hidden) [_surface.browser reload];
  else [self open:_entry];
}

- (void)webView:(WKWebView *)view decidePolicyForNavigationAction:(WKNavigationAction *)action
    decisionHandler:(void (^)(WKNavigationActionPolicy))decision {
  NSURL *url = action.request.URL;
  if (sameOrigin(_entry, url)) {
    if (action.shouldPerformDownload) decision(WKNavigationActionPolicyDownload);
    else decision(WKNavigationActionPolicyAllow);
  } else {
    if ((!action.targetFrame || action.targetFrame.isMainFrame) &&
        action.navigationType == WKNavigationTypeLinkActivated &&
        [url.scheme.lowercaseString isEqualToString:@"https"]) {
      [UIApplication.sharedApplication openURL:url options:@{} completionHandler:nil];
    }
    decision(WKNavigationActionPolicyCancel);
  }
}

- (WKWebView *)webView:(WKWebView *)view createWebViewWithConfiguration:(WKWebViewConfiguration *)configuration
    forNavigationAction:(WKNavigationAction *)action windowFeatures:(WKWindowFeatures *)features {
  if (!action.targetFrame && sameOrigin(_entry, action.request.URL)) [view loadRequest:action.request];
  return nil;
}

- (void)webView:(WKWebView *)view decidePolicyForNavigationResponse:(WKNavigationResponse *)response
    decisionHandler:(void (^)(WKNavigationResponsePolicy))decision {
  NSURLResponse *value = response.response;
  if (!response.isForMainFrame) {
    decision(WKNavigationResponsePolicyAllow);
    return;
  }
  if (!sameOrigin(_entry, value.URL)) {
    decision(WKNavigationResponsePolicyCancel);
    return;
  }
  NSHTTPURLResponse *http = [value isKindOfClass:NSHTTPURLResponse.class] ? (NSHTTPURLResponse *)value : nil;
  if (http.statusCode >= 500) {
    decision(WKNavigationResponsePolicyCancel);
    [self status:@"Could not open Mooncast. Check the server and connection." retry:YES];
    return;
  }
  NSString *disposition = [http valueForHTTPHeaderField:@"Content-Disposition"].lowercaseString;
  decision(!response.canShowMIMEType || [disposition hasPrefix:@"attachment"]
      ? WKNavigationResponsePolicyDownload : WKNavigationResponsePolicyAllow);
}

- (void)webView:(WKWebView *)view didCommitNavigation:(WKNavigation *)navigation {
  if (sameOrigin(_entry, view.URL)) {
    _status.hidden = YES;
    [_surface showWorkspace:YES];
  }
}

- (void)webView:(WKWebView *)view didFailProvisionalNavigation:(WKNavigation *)navigation withError:(NSError *)error {
  if (error.code != NSURLErrorCancelled && error.code != 102) {
    [self status:@"Could not open Mooncast. Check the server and connection." retry:YES];
  }
}

- (void)webViewWebContentProcessDidTerminate:(WKWebView *)view {
  [self status:@"Mooncast stopped responding." retry:YES];
}

- (void)webView:(WKWebView *)view navigationAction:(WKNavigationAction *)action didBecomeDownload:(WKDownload *)download {
  download.delegate = self;
}

- (void)webView:(WKWebView *)view navigationResponse:(WKNavigationResponse *)response didBecomeDownload:(WKDownload *)download {
  download.delegate = self;
}

- (void)download:(WKDownload *)download decideDestinationUsingResponse:(NSURLResponse *)response
    suggestedFilename:(NSString *)suggested completionHandler:(void (^)(NSURL *))completion {
  if (!sameOrigin(_entry, response.URL)) {
    completion(nil);
    return;
  }
  NSURL *directory = [NSFileManager.defaultManager.temporaryDirectory
      URLByAppendingPathComponent:NSUUID.UUID.UUIDString isDirectory:YES];
  if (![NSFileManager.defaultManager createDirectoryAtURL:directory
      withIntermediateDirectories:NO attributes:nil error:nil]) {
    completion(nil);
    return;
  }
  NSString *name = suggested.lastPathComponent;
  if (!name.length || [name isEqualToString:@"."] || [name isEqualToString:@".."]) name = @"Mooncast export";
  NSURL *file = [directory URLByAppendingPathComponent:name];
  [_downloads setObject:file forKey:download];
  completion(file);
}

- (void)downloadDidFinish:(WKDownload *)download {
  NSURL *file = [_downloads objectForKey:download];
  [_downloads removeObjectForKey:download];
  if (!file) return;
  UIActivityViewController *save = [[UIActivityViewController alloc] initWithActivityItems:@[file]
      applicationActivities:nil];
  save.popoverPresentationController.sourceView = self.view;
  save.popoverPresentationController.sourceRect = CGRectMake(CGRectGetMidX(self.view.bounds),
      CGRectGetMidY(self.view.bounds), 1, 1);
  save.completionWithItemsHandler = ^(UIActivityType activity, BOOL done, NSArray *items, NSError *error) {
    [NSFileManager.defaultManager removeItemAtURL:file.URLByDeletingLastPathComponent error:nil];
  };
  [self presentViewController:save animated:YES completion:nil];
}

- (void)download:(WKDownload *)download didFailWithError:(NSError *)error resumeData:(NSData *)resumeData {
  NSURL *file = [_downloads objectForKey:download];
  [_downloads removeObjectForKey:download];
  if (file) [NSFileManager.defaultManager removeItemAtURL:file.URLByDeletingLastPathComponent error:nil];
  UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Could not save this export."
      message:nil preferredStyle:UIAlertControllerStyleAlert];
  [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleCancel handler:nil]];
  [self presentViewController:alert animated:YES completion:nil];
}
@end

@interface MooncastSceneDelegate : UIResponder <UIWindowSceneDelegate>
@property(nonatomic, strong) UIWindow *window;
@end
@implementation MooncastSceneDelegate
- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session
      options:(UISceneConnectionOptions *)options {
  if (![scene isKindOfClass:UIWindowScene.class]) return;
  self.window = [[UIWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
  self.window.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
  self.window.rootViewController = [[WorkspaceController alloc] init];
  [self.window makeKeyAndVisible];
}
@end

@interface MooncastAppDelegate : UIResponder <UIApplicationDelegate>
@end
@implementation MooncastAppDelegate
@end

int main(int argc, char **argv) {
  @autoreleasepool {
    return UIApplicationMain(argc, argv, nil, NSStringFromClass(MooncastAppDelegate.class));
  }
}
