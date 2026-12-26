#import "ViewController.h"
#import <WebKit/WebKit.h>

static NSString * const kStreamURLKey = @"StreamURL";

@interface ViewController () <WKNavigationDelegate, UITextFieldDelegate>
@property (nonatomic, strong) WKWebView *webView;
@property (nonatomic, strong) UITextField *urlField;
@property (nonatomic, strong) UIButton *settingsButton;
@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor blackColor];
    NSString *saved = [[NSUserDefaults standardUserDefaults] stringForKey:kStreamURLKey];
    if (saved.length > 0) {
        [self showWebViewWithURL:saved];
    } else {
        [self showSetup];
    }
}

- (BOOL)prefersStatusBarHidden {
    return YES;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}

- (BOOL)shouldAutorotate {
    return YES;
}

- (void)showSetup {
    [self.webView removeFromSuperview];
    self.webView = nil;
    [self.settingsButton removeFromSuperview];
    self.settingsButton = nil;

    CGFloat w = self.view.bounds.size.width;
    CGFloat h = self.view.bounds.size.height;

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(24, h * 0.25, w - 48, 40)];
    title.text = @"江湖如梦 · 云串流";
    title.textColor = [UIColor whiteColor];
    title.font = [UIFont boldSystemFontOfSize:24];
    title.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:title];

    UILabel *hint = [[UILabel alloc] initWithFrame:CGRectMake(24, h * 0.25 + 50, w - 48, 60)];
    hint.text = @"输入运行安卓破解版的游戏串流地址（由服务端提供）";
    hint.textColor = [UIColor lightGrayColor];
    hint.font = [UIFont systemFontOfSize:14];
    hint.numberOfLines = 0;
    hint.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:hint];

    UITextField *field = [[UITextField alloc] initWithFrame:CGRectMake(24, h * 0.25 + 130, w - 48, 48)];
    field.borderStyle = UITextBorderStyleRoundedRect;
    field.backgroundColor = [UIColor colorWithWhite:0.15 alpha:1.0];
    field.textColor = [UIColor whiteColor];
    field.placeholder = @"http://192.168.1.100:8080";
    field.keyboardType = UIKeyboardTypeURL;
    field.autocapitalizationType = UITextAutocapitalizationTypeNone;
    field.autocorrectionType = UITextAutocorrectionTypeNo;
    field.returnKeyType = UIReturnKeyGo;
    field.delegate = self;
    field.text = [[NSUserDefaults standardUserDefaults] stringForKey:kStreamURLKey] ?: @"";
    [self.view addSubview:field];
    self.urlField = field;

    UIButton *connect = [UIButton buttonWithType:UIButtonTypeSystem];
    connect.frame = CGRectMake(24, h * 0.25 + 196, w - 48, 50);
    connect.backgroundColor = [UIColor colorWithRed:0.85 green:0.35 blue:0.2 alpha:1.0];
    [connect setTitle:@"连接并进入游戏" forState:UIControlStateNormal];
    [connect setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    connect.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    connect.layer.cornerRadius = 8;
    [connect addTarget:self action:@selector(connectTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:connect];
}

- (void)connectTapped {
    [self.urlField resignFirstResponder];
    NSString *url = [self.urlField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (url.length == 0) {
        return;
    }
    if (![url hasPrefix:@"http://"] && ![url hasPrefix:@"https://"]) {
        url = [@"http://" stringByAppendingString:url];
    }
    [[NSUserDefaults standardUserDefaults] setObject:url forKey:kStreamURLKey];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [self showWebViewWithURL:url];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [self connectTapped];
    return YES;
}

- (void)showWebViewWithURL:(NSString *)urlString {
    [self.urlField removeFromSuperview];
    self.urlField = nil;
    for (UIView *v in self.view.subviews) {
        if ([v isKindOfClass:[UILabel class]] || [v isKindOfClass:[UIButton class]]) {
            [v removeFromSuperview];
        }
    }

    WKWebViewConfiguration *cfg = [[WKWebViewConfiguration alloc] init];
    cfg.allowsInlineMediaPlayback = YES;
    cfg.mediaTypesRequiringUserActionForPlayback = WKAudiovisualMediaTypeNone;
    cfg.preferences.javaScriptEnabled = YES;
    cfg.preferences.javaScriptCanOpenWindowsAutomatically = YES;

    WKWebView *web = [[WKWebView alloc] initWithFrame:self.view.bounds configuration:cfg];
    web.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    web.navigationDelegate = self;
    web.scrollView.bounces = NO;
    web.scrollView.scrollEnabled = NO;
    web.scrollView.pinchGestureRecognizer.enabled = NO;
    web.allowsBackForwardNavigationGestures = NO;
    web.opaque = NO;
    web.backgroundColor = [UIColor blackColor];
    if (@available(iOS 13.0, *)) {
        web.scrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    }
    [self.view addSubview:web];
    self.webView = web;

    NSURLRequest *req = [NSURLRequest requestWithURL:[NSURL URLWithString:urlString]];
    [web loadRequest:req];

    UIButton *settings = [UIButton buttonWithType:UIButtonTypeSystem];
    CGFloat top = 8.0;
    if (@available(iOS 11.0, *)) {
        top = self.view.safeAreaInsets.top + 6.0;
    }
    settings.frame = CGRectMake(self.view.bounds.size.width - 78, top, 68, 32);
    settings.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleBottomMargin;
    settings.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.55];
    [settings setTitle:@"设置" forState:UIControlStateNormal];
    [settings setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    settings.titleLabel.font = [UIFont systemFontOfSize:13];
    settings.layer.cornerRadius = 6;
    [settings addTarget:self action:@selector(showSetup) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:settings];
    self.settingsButton = settings;
}

- (void)webView:(WKWebView *)webView didFailNavigation:(WKNavigation *)navigation withError:(NSError *)error {
    NSLog(@"Stream load failed: %@", error.localizedDescription);
}

@end
