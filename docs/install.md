## Installing CleverTap React Native

1. `npm install --save clevertap-react-native`

     Link CleverTap for React Native 0.59 or below & Not Using Cocoapods

2. `react-native link clevertap-react-native` **or** [follow the manual linking instructions below](install.md#manual-linking).

    **Note:**
    
    1. For React Native 0.60 or above linking is not required. Read more [here](https://github.com/react-native-community/cli/blob/master/docs/autolinking.md).
    
    2. To disable auto-linking in Android, Add a react-native.config.js to the project root (where the package.json is) to exempt CleverTap package from auto linking:
    
    ```
    module.exports = {
	dependencies: {
   	 	'clevertap-react-native': {
   	  	 platforms: {
     	  	 ios: null,
      	  	 android: null,
     	       },
   	     },
  	   },
	};
    ```
    
  
  ## Steps for iOS ##
  

### CocoaPods source (required to keep receiving updates)

CleverTap's iOS SDK is delivered through CocoaPods. CocoaPods trunk becomes read-only on December 2, 2026. After that date new CleverTap versions are published to CleverTap's own CocoaPods specs repo instead of trunk. Add both `source` lines to the top of your app's `ios/Podfile` so CocoaPods can keep resolving CleverTap:

```ruby
source 'https://github.com/CleverTap/podspecs.git'
source 'https://cdn.cocoapods.org/'
```

Keep the `cdn.cocoapods.org` line. It is still needed so other pods (for example SDWebImage) resolve. Both lines are required: once a Podfile declares any `source`, CocoaPods stops using the default CDN automatically. Existing installs keep working with no change. After editing the Podfile, run `pod install` from your `ios` directory.

### iOS 15 minimum and Xcode 27

Your app needs **iOS 15.1 or higher**. React Native 0.76 requires it, and an app at 15.0 cannot satisfy React-Core's pod requirements. The native CleverTap iOS SDK 7.9.1 and later has its own, lower minimum of iOS 15.0, but that does not apply to a React Native app. Xcode 27 does not build any target below iOS 15. Two changes are needed in your app.

**1. Raise your app's deployment target to iOS 15.1 or higher.**

- Set `platform :ios, min_ios_version_supported` in your `ios/Podfile`. This is a requirement, not a suggestion: it resolves to iOS 15.1 on React Native 0.76 and tracks the minimum of whatever React Native version you have installed. If you hardcode a version instead, it must be at least what your React Native version requires (15.1 for 0.76). With `platform :ios, '15.0'`, CocoaPods fails to resolve `React-Core` during `pod install`, and the `post_install` hook below cannot help because it runs after resolution.
- Make sure your app target's deployment target in Xcode is also 15.1 or higher.
- Pods keep their own minimums, and some (for example SDWebImage) declare lower ones, so also raise any pod below iOS 15 in a `post_install` hook. React Native's own pods are already at 15.1 and are left alone. If you already have a `post_install` block, add the loop inside it. Do not declare a second one.

```ruby
post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      if config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'].to_f < 15.0
        config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
      end
    end
  end
end
```

Run `pod install` again after editing the Podfile.

**React Native 0.76 and Xcode 27:** the `fmt` pod that React Native 0.76 ships fails to compile as C++20 with the Xcode 27 compiler (`call to consteval function ... is not a constant expression`). If you hit it, build only that pod as C++17 by adding this inside the same `post_install` loop:

```ruby
if target.name == 'fmt'
  config.build_settings['CLANG_CXX_LANGUAGE_STANDARD'] = 'c++17'
end
```

**2. Adopt the UIScene lifecycle.** Apps built with the iOS 26 SDK or later must use UIScene. On iOS 26 an app without it logs a warning. On iOS 27 it crashes at launch (`EXC_BREAKPOINT` in UIKit, before any CleverTap code runs). Push notifications are not affected. Deep links and universal links move from the AppDelegate to the SceneDelegate, so forward them there. See the CleverTap iOS SDK [iOS 27 support guide](https://github.com/CleverTap/clevertap-ios-sdk/blob/7.9.2/docs/iOS27Support.md) for the native steps.

For a React Native 0.76 app that uses `RCTAppDelegate`, which creates the window in `didFinishLaunching`, add this to `Info.plist`:

```xml
<key>UIApplicationSceneManifest</key>
<dict>
    <key>UIApplicationSupportsMultipleScenes</key>
    <false/>
    <key>UISceneConfigurations</key>
    <dict>
        <key>UIWindowSceneSessionRoleApplication</key>
        <array>
            <dict>
                <key>UISceneConfigurationName</key>
                <string>Default Configuration</string>
                <key>UISceneDelegateClassName</key>
                <string>SceneDelegate</string>
            </dict>
        </array>
    </dict>
</dict>
```

then start React Native from a `SceneDelegate` instead of the `AppDelegate`. UIKit gives a link that launches the app to the scene's `connectionOptions`, not to the `AppDelegate` launch options, and `Linking.getInitialURL()` reads the launch options React Native starts with. So the scene rebuilds those launch options and starts React Native with them. Do not forward the launch link with `RCTLinkingManager` from `scene:willConnectToSession:options:` instead: that only posts a notification, which React Native listens for once JavaScript subscribes to `url` events, so a link that arrives earlier is lost. The same applies to a notification tap that launches the app: its payload is in `connectionOptions.notificationResponse`, and the scene passes it to `CleverTapReactManager` so `CleverTap.getInitialUrl()` returns the push deep link (`wzrk_dl`). Warm links are forwarded to React Native as before.

The scene also passes each URL to `[CleverTap handleOpenURL:]`. CleverTap records link attribution from the AppDelegate `openURL` callback, and apps using scenes no longer receive that callback, so without this call attribution is lost.

In `AppDelegate.h`, declare the start method:

```objc
- (void)startReactNativeWithLaunchOptions:(NSDictionary *)launchOptions;
```

In `AppDelegate.mm`, return `YES` at the end of `application:didFinishLaunchingWithOptions:` instead of calling `super`, and start React Native from the new method:

```objc
// at the end of application:didFinishLaunchingWithOptions:
return YES;  // was: return [super application:application didFinishLaunchingWithOptions:launchOptions];

- (void)startReactNativeWithLaunchOptions:(NSDictionary *)launchOptions {
  [super application:UIApplication.sharedApplication didFinishLaunchingWithOptions:launchOptions];
}
```

Then add the `SceneDelegate` to `AppDelegate.mm`. A standard React Native 0.76 `AppDelegate.mm` does not import `RCTLinkingManager`, so add these imports at the top of the file or the code below will not compile:

```objc
#import <React/RCTLinkingManager.h>
#import <CleverTapSDK/CleverTap.h>
#if __has_include(<CleverTapReact/CleverTapReactManager.h>)
#import <CleverTapReact/CleverTapReactManager.h>
#else
#import "CleverTapReactManager.h"
#endif
```

```objc
@interface SceneDelegate : UIResponder <UIWindowSceneDelegate>
@property (nonatomic, strong) UIWindow *window;
@end

@implementation SceneDelegate

- (void)scene:(UIScene *)scene
    willConnectToSession:(UISceneSession *)session
                 options:(UISceneConnectionOptions *)connectionOptions {
  if (![scene isKindOfClass:[UIWindowScene class]]) { return; }
  AppDelegate *appDelegate = (AppDelegate *)UIApplication.sharedApplication.delegate;

  // Start React Native with the launch options a non-scene app would have received.
  NSDictionary *launchOptions = [self launchOptionsFromConnectionOptions:connectionOptions];

  // A notification tap that launches the app reaches the scene, not the AppDelegate launch
  // options. Give CleverTap that payload before JavaScript calls CleverTap.getInitialUrl().
  if (launchOptions[UIApplicationLaunchOptionsRemoteNotificationKey]) {
    [[CleverTapReactManager sharedInstance] applicationDidLaunchWithOptions:launchOptions];
  }

  [appDelegate startReactNativeWithLaunchOptions:launchOptions];

  appDelegate.window.windowScene = (UIWindowScene *)scene;
  self.window = appDelegate.window;
  [self.window makeKeyAndVisible];

  // React Native already has this link as its initial URL, so only CleverTap needs it here.
  for (UIOpenURLContext *context in connectionOptions.URLContexts) {
    [CleverTap handleOpenURL:context.URL];
  }
}

- (NSDictionary *)launchOptionsFromConnectionOptions:(UISceneConnectionOptions *)connectionOptions {
  NSMutableDictionary *launchOptions = [NSMutableDictionary new];
  NSDictionary *notificationUserInfo = connectionOptions.notificationResponse.notification.request.content.userInfo;
  if (notificationUserInfo) {
    launchOptions[UIApplicationLaunchOptionsRemoteNotificationKey] = notificationUserInfo;
  }
  UIOpenURLContext *urlContext = connectionOptions.URLContexts.anyObject;
  if (urlContext) {
    launchOptions[UIApplicationLaunchOptionsURLKey] = urlContext.URL;
    if (urlContext.options.sourceApplication) {
      launchOptions[UIApplicationLaunchOptionsSourceApplicationKey] = urlContext.options.sourceApplication;
    }
    if (urlContext.options.annotation) {
      launchOptions[UIApplicationLaunchOptionsAnnotationKey] = urlContext.options.annotation;
    }
  }
  for (NSUserActivity *activity in connectionOptions.userActivities) {
    if ([activity.activityType isEqualToString:NSUserActivityTypeBrowsingWeb]) {
      launchOptions[UIApplicationLaunchOptionsUserActivityDictionaryKey] = @{
        UIApplicationLaunchOptionsUserActivityTypeKey : activity.activityType,
        @"UIApplicationLaunchOptionsUserActivityKey" : activity,
      };
      break;
    }
  }
  return launchOptions;
}

- (void)scene:(UIScene *)scene openURLContexts:(NSSet<UIOpenURLContext *> *)URLContexts {
  for (UIOpenURLContext *context in URLContexts) { [self openURLContext:context]; }
}

- (void)scene:(UIScene *)scene continueUserActivity:(NSUserActivity *)userActivity {
  [self continueUserActivity:userActivity];
}

// React Native's Dimensions listens for this callback, which the AppDelegate used to receive.
- (void)windowScene:(UIWindowScene *)windowScene
    didUpdateCoordinateSpace:(id<UICoordinateSpace>)previousCoordinateSpace
        interfaceOrientation:(UIInterfaceOrientation)previousInterfaceOrientation
             traitCollection:(UITraitCollection *)previousTraitCollection {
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
```

### iOS with podspec
- Add `pod 'clevertap-react-native', :path => '../node_modules/clevertap-react-native'` as a dependency in your ios/Podfile.

For your iOS, add the following to your Podfile:

```
target 'YOUR_TARGET_NAME' do  
    use_frameworks!
    pod 'clevertap-react-native', :path => '../node_modules/clevertap-react-native'
end
```

- Run `pod install` from your ios directory.

### iOS without podspec
- Add `pod 'CleverTap-iOS-SDK'` as a dependency in your ios/Podfile.
- `cd ios; pod install --repo-update`
- Note that after pod install, open your project using **[MyProject].xcworkspace** instead of the original .xcodeproj.

### Troubleshooting  

If you're on RN 0.60 or your project configuration doesn't allow to add `use_frameworks!` in the podfile, alternatively, you can add `use_modular_headers!` to enable the stricter search paths and module map generation for all of your pods, or you can add `:modular_headers => true` to a single pod declaration to enable for only that pod.

### iOS with Swift Package Manager (experimental)

Requires React Native 0.87+ and iOS 15+. The package ships a `Package.swift`, so React Native's SPM autolinking picks it up. CocoaPods keeps working as before.

1. `npm install --save clevertap-react-native`
2. Run `npx react-native spm add --deintegrate` to move a CocoaPods app to SPM, or `npx react-native spm` for a new one.
3. On React Native CLI 20.x (shipped with RN 0.87 and 0.88), keep an `ios/Podfile`, even with an empty target. Without it the "Sync SPM Autolinking" phase fails with `CLI config did not provide project.ios.sourceDir`.
4. After `--deintegrate`, delete any leftover React Native lines from the Podfile.
5. Open `YourApp.xcodeproj`, not the `.xcworkspace`.

To stop `run-ios` from running `pod install`, add to `react-native.config.js`:
```js
module.exports = { project: { ios: { automaticPodsInstallation: false } } };
```

In a Swift `AppDelegate`:
```swift
import CleverTapSDK
import CleverTapReact

// in application(_:didFinishLaunchingWithOptions:)
CleverTap.autoIntegrate()
CleverTapReactManager.sharedInstance().applicationDidLaunch(options: launchOptions)
```

In an Objective-C `AppDelegate.mm`, use `#import`. `@import CleverTapReact;` does not work in `.mm` files.
```objc
#import <CleverTapSDK/CleverTap.h>
#if __has_include(<CleverTapReact/CleverTapReactManager.h>)
#import <CleverTapReact/CleverTapReactManager.h>
#else
#import "CleverTapReactManager.h"
#endif

// in application:didFinishLaunchingWithOptions:
[CleverTap autoIntegrate];
[[CleverTapReactManager sharedInstance] applicationDidLaunchWithOptions:launchOptions];
```

For push extensions, see [iOS push templates with Swift Package Manager](iospushtemplates.md#swift-package-manager).

If the build fails with `does not contain a binary artifact`, run `npx react-native spm update`.


## Steps for Android ##


- Add the clevertap-android-sdk and firebase-messaging (if you wish to support push notifications) packages in your `android/app/build.gradle`file.
```gradle
dependencies {
	...
	//androidx
    implementation 'androidx.core:core:1.13.0'
    implementation 'androidx.appcompat:appcompat:1.7.0'       //Mandatory for App Inbox
    implementation 'androidx.fragment:fragment:1.3.6'         //Mandatory for InApp
    implementation 'androidx.recyclerview:recyclerview:1.3.2' //Mandatory for App Inbox
    implementation 'androidx.viewpager:viewpager:1.0.0'       //Mandatory for App Inbox
    implementation "androidx.swiperefreshlayout:swiperefreshlayout:1.1.0"

    //com.android
    implementation 'com.android.installreferrer:installreferrer:2.2' //Mandatory for React Native SDK v0.3.9+
    implementation 'com.android.support:multidex:1.0.3'

    //react-native  libs
    implementation "com.facebook.react:react-native:+"

    //com.google
    implementation 'com.google.android.gms:play-services-base:17.6.0'
    implementation 'com.google.firebase:firebase-messaging:23.0.6'
    implementation 'com.google.android.material:material:1.4.0'          //Mandatory for App Inbox
    implementation 'androidx.media3:media3-exoplayer:1.4.0'      //Optional for Audio/Video
    implementation 'androidx.media3:media3-exoplayer-hls:1.4.0'  //Optional for Audio/Video
    implementation 'androidx.media3:media3-ui:1.4.0'             //Optional for Audio/Video
    //implementation 'com.google.android.gms:play-services-ads:19.0.1'


    //clevertap
    implementation 'com.clevertap.android:clevertap-android-sdk:9.0.0'


    // other libs
	implementation 'com.github.bumptech.glide:glide:4.12.0' //Mandatory for App Inbox
	
    //Note - AndroidX Media3 dependencies are optional but all 3 are required for Audio/Video Inbox and InApp Messages (ExoPlayer is no longer supported from CleverTap Android SDK 9.0.0)
}
```

### Migrating from `Exoplayer` to `AndroidX Media3`

CleverTap Android SDK 9.0.0 no longer supports ExoPlayer (`com.google.android.exoplayer2`). If you show audio or video In-Apps or App Inbox messages, replace the ExoPlayer dependencies with AndroidX Media3 **before updating**. The CleverTap React Native SDK supports `AndroidX Media3` from `v3.0.0+`.

If you skip this, audio and video In-Apps are not shown, and App Inbox messages with audio or video are **removed from the device**. Apps that never use audio or video can skip it.

|         Old Dependency | New Dependency      |
|-----------------------:|:--------------------|
|     `com.google.android.exoplayer:exoplayer:2.19.1` | `androidx.media3:media3-exoplayer:1.4.0`     |
| `com.google.android.exoplayer:exoplayer-hls:2.19.1` | `androidx.media3:media3-exoplayer-hls:1.4.0` |
|  `com.google.android.exoplayer:exoplayer-ui:2.19.1` | `androidx.media3:media3-ui:1.4.0`  |


## Manual Linking

#### iOS:
- Drag and Drop node_modules/clevertap-react-native/ios/CleverTapReact.xcodeproj into the Libraries folder of your project in XCode ([see Step 1 here](http://facebook.github.io/react-native/docs/linking-libraries-ios.html#manual-linking)).

- Drag and Drop the libCleverTapReact.a product in CleverTapReact.xcodeproj into your project's target's "Link Binary With Libraries" section ([see Step 2 here](http://facebook.github.io/react-native/docs/linking-libraries-ios.html#manual-linking)).

- Add a Header Search Path pointing to `$(SRCROOT)/../node_modules/clevertap-react-native/ios` ([see Step 3 here](http://facebook.github.io/react-native/docs/linking-libraries-ios.html#manual-linking)).

#### Android:
android/settings.gradle

```gradle
include ':clevertap-react-native'
project(':clevertap-react-native').projectDir = new File(settingsDir, '../node_modules/clevertap-react-native/android')
```
android/app/build.gradle
```gradle
dependencies {
    ...
    implementation project(':clevertap-react-native')
}
```

Now move on to [integrating the SDK](./integration.md).
