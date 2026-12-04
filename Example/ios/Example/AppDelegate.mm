#import "AppDelegate.h"
#import <UserNotifications/UserNotifications.h>

#import <React/RCTBridge.h>
#import <React/RCTBundleURLProvider.h>
#import <React/RCTRootView.h>
#import <React/RCTLinkingManager.h>

#import "CleverTap.h"
#import "CleverTapReactManager.h"
#import "CleverTapReactCustomTemplates.h"

@implementation AppDelegate

# pragma mark - App Launch
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
  self.moduleName = @"Example";
  // You can add your custom initial props in the dictionary below.
  // They will be passed down to the ViewController used by React Native.
  self.initialProps = @{};
  
  // Add CleverTap Account ID and Account Token in your .plist file
  // Initialize CleverTap
#ifdef DEBUG
  [CleverTap setDebugLevel:CleverTapLogDebug];
#endif
  
  [CleverTapReactCustomTemplates registerCustomTemplates:@"templates", nil];
  [CleverTap autoIntegrate];
  [self addNotificationCategories];

  // Launch configs: accounts listed here are created at launch, so they receive
  // cold-start events (e.g. the push tap that launched the app). On the JS side
  // use CleverTap.getInstance(accountId) for them — no config again from JS.
  // Commented out because the JS createInstance demos must keep exercising the
  // fresh-config path; uncomment (with real credentials) to try it:
  // CleverTapInstanceConfig *configB = [[CleverTapInstanceConfig alloc]
  //     initWithAccountId:@"B-ACCOUNT-ID" accountToken:@"B-TOKEN" accountRegion:@"in1"];
  // [[CleverTapReactManager sharedInstance]
  //     applicationDidLaunchWithOptions:launchOptions
  //                       launchConfigs:@[[[CleverTapReactLaunchConfig alloc] initWithConfig:configB]]];
  [[CleverTapReactManager sharedInstance] applicationDidLaunchWithOptions:launchOptions];

  return [super application:application didFinishLaunchingWithOptions:launchOptions];
}

# pragma mark - Notification Categories
- (void)addNotificationCategories {
    UNUserNotificationCenter *center = [UNUserNotificationCenter currentNotificationCenter];
    UNNotificationAction *action1 = [UNNotificationAction actionWithIdentifier:@"action_1" title:@"Back" options:UNNotificationActionOptionNone];
    UNNotificationAction *action2 = [UNNotificationAction actionWithIdentifier:@"action_2" title:@"Next" options:UNNotificationActionOptionNone];
    UNNotificationAction *action3 = [UNNotificationAction actionWithIdentifier:@"action_3" title:@"View In App" options:UNNotificationActionOptionNone];
    UNNotificationCategory *cat = [UNNotificationCategory categoryWithIdentifier:@"CTNotification" actions:@[action1, action2, action3] intentIdentifiers:@[] options:UNNotificationCategoryOptionNone];
    [center setNotificationCategories:[NSSet setWithObjects:cat, nil]];
}

# pragma mark - Deep links
- (BOOL)application:(UIApplication *)app
            openURL:(NSURL *)url
            options:(NSDictionary *)options {
  
  return [RCTLinkingManager application:app openURL:url sourceApplication:options[UIApplicationOpenURLOptionsSourceApplicationKey] annotation:options[UIApplicationOpenURLOptionsAnnotationKey]];
  
}

- (void)openURL:(NSURL*)url options:(NSDictionary<NSString *, id> *)options completionHandler:(void (^ __nullable)(BOOL success))completion {
  
  completion([RCTLinkingManager application:[UIApplication sharedApplication] openURL:url sourceApplication:options[UIApplicationOpenURLOptionsSourceApplicationKey] annotation:options[UIApplicationOpenURLOptionsAnnotationKey]]);
  
}

# pragma mark - Universal links
- (BOOL)application:(UIApplication *)application continueUserActivity:(NSUserActivity *)userActivity restorationHandler:(void (^)(NSArray<id<UIUserActivityRestoring>> * _Nullable))restorationHandler {
  return [RCTLinkingManager application:application continueUserActivity:userActivity restorationHandler:restorationHandler];
}

- (NSURL *)sourceURLForBridge:(RCTBridge *)bridge {
  return [self bundleURL];
}

- (NSURL *)bundleURL {
#if DEBUG
  return [[RCTBundleURLProvider sharedSettings] jsBundleURLForBundleRoot:@"index"];
#else
  return [[NSBundle mainBundle] URLForResource:@"main" withExtension:@"jsbundle"];
#endif
}

@end

#pragma mark - Scene lifecycle (required on iOS 27)

// RCTAppDelegate builds the window in didFinishLaunching. This scene
// delegate attaches it to the scene and forwards the callbacks that moved off the
// app delegate. Keep it in this file so the Xcode project does not need new files.
@interface SceneDelegate : UIResponder <UIWindowSceneDelegate>
@property (nonatomic, strong) UIWindow *window;
@end

@implementation SceneDelegate

- (void)scene:(UIScene *)scene
    willConnectToSession:(UISceneSession *)session
                 options:(UISceneConnectionOptions *)connectionOptions {
  if (![scene isKindOfClass:[UIWindowScene class]]) { return; }
  AppDelegate *appDelegate = (AppDelegate *)UIApplication.sharedApplication.delegate;
  appDelegate.window.windowScene = (UIWindowScene *)scene;
  self.window = appDelegate.window;
  [self.window makeKeyAndVisible];

  for (UIOpenURLContext *context in connectionOptions.URLContexts) {
    [self openURLContext:context];
  }
  for (NSUserActivity *activity in connectionOptions.userActivities) {
    [self continueUserActivity:activity];
  }
}

- (void)scene:(UIScene *)scene openURLContexts:(NSSet<UIOpenURLContext *> *)URLContexts {
  for (UIOpenURLContext *context in URLContexts) {
    [self openURLContext:context];
  }
}

- (void)scene:(UIScene *)scene continueUserActivity:(NSUserActivity *)userActivity {
  [self continueUserActivity:userActivity];
}

- (void)windowScene:(UIWindowScene *)windowScene
    didUpdateCoordinateSpace:(id<UICoordinateSpace>)previousCoordinateSpace
        interfaceOrientation:(UIInterfaceOrientation)previousInterfaceOrientation
             traitCollection:(UITraitCollection *)previousTraitCollection {
  // RN's Dimensions update listens for this callback, which the app delegate used to get.
  id<UIWindowSceneDelegate> appDelegate = (id<UIWindowSceneDelegate>)UIApplication.sharedApplication.delegate;
  [appDelegate windowScene:windowScene
      didUpdateCoordinateSpace:previousCoordinateSpace
          interfaceOrientation:previousInterfaceOrientation
               traitCollection:previousTraitCollection];
}

- (void)openURLContext:(UIOpenURLContext *)context {
  // CleverTap tracks link attribution (UTM, referrer) from the AppDelegate openURL
  // callback, which scenes no longer call. Pass the URL here instead.
  [CleverTap handleOpenURL:context.URL];
  [RCTLinkingManager application:UIApplication.sharedApplication
                         openURL:context.URL
               sourceApplication:context.options.sourceApplication
                      annotation:context.options.annotation];
}

- (void)continueUserActivity:(NSUserActivity *)activity {
  [RCTLinkingManager application:UIApplication.sharedApplication
            continueUserActivity:activity
              restorationHandler:^(NSArray<id<UIUserActivityRestoring>> * _Nullable restorableObjects) {}];
}

@end
