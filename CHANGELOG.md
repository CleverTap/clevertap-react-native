Change Log
==========

Version 5.0.0 *(December 4 2026)*
-------------------------------------------
**What's new**
* **[Android Platform]**
  * Supports [CleverTap Android SDK v9.0.0](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-900-december-3-2026).
  * Android 17 (API 37) support. The SDK needs compileSdk 35 or higher. The library's own `minSdkVersion` is 23, but React Native 0.76 and later need minSdk 24 in your app, and target Android Gradle Plugin 8.6.0 and Kotlin 1.9.
  * CleverTap Android SDK 9.0.0 brings in kotlin-stdlib 2.0.10, appcompat 1.7.0, recyclerview 1.3.2, lifecycle-process 2.9.4 and work-runtime 2.10.2. Build your app with Kotlin 1.9 or later. See the updated dependency block in [install.md](docs/install.md#steps-for-android).
  * The native SDK is now Kotlin-first and stays fully compatible with Java. The React Native JS API is unchanged.
  * The SDK now also tries to send queued events when the app moves to the background. If the device is offline, they stay queued and are sent later.
  * Fixes client-side In-Apps not being removed when the server sends an empty list.
  * Fixes two SDK instances being created for the same account when it is first used from two threads at the same time.
  * If your app targets Android 17, Portrait-only In-Apps are not shown on tablets (600dp and up) held in landscape, except header, footer and PIP In-Apps. Select both Portrait and Landscape when you create the campaign.
  * `@Variable` fields must not be declared `final`.

* **[iOS Platform]**
  * Supports [CleverTap iOS SDK v7.9.2](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-792-december-1-2026).
  * Xcode 27 and iOS 27 support. Apps built with the iOS 26 SDK or later must adopt the UIScene lifecycle, see Breaking Changes below.
  * Advanced In-App Builder Interstitial (center) now draws its overlay edge to edge, behind the status bar and home indicator, and the Footer sits flush with the bottom edge of the screen.
  * Fixes In-App layouts on foldable iPhones: In-Apps fit the active screen, HTML In-Apps resize on rotation and unfolding, and close buttons are positioned safely.
  * Fixes events raised after `onUserLogin` being queued again on every call and never sent.
  * Fixes a full-screen HTML In-App being pushed up under the status bar.
  * Fixes an Advanced In-App Builder Footer showing at a different height on iOS 26 and iOS 27.

**Breaking Changes**
* **[Android and iOS Platform]**
  * The minimum React Native version is now 0.76 (previously 0.65). React Native 0.76 is the first version whose default minimum iOS is 15.1, and it meets the requirements of CleverTap Android SDK 9.0.0 without overrides. Stay on the previous SDK version if you use an older React Native.

* **[Android Platform]**
  * `@Variable` fields must not be declared `final`. Remove `final` from any field you register as a variable.
  * If your app targets Android 17, Portrait-only In-Apps are not shown on tablets (600dp and up) held in landscape, except header, footer and PIP In-Apps. Select both Portrait and Landscape when you create the campaign.
  * Wrapper versions 4.4.0 to 4.6.0 do not build with CleverTap Android SDK 9.0.0, because 9.0.0 made `JsonTemplatesProducer` internal. If your app forces core 9.0.0 onto an older wrapper (for example with a Gradle `force` or `resolutionStrategy`), upgrade to 5.0.0.
  * ExoPlayer (`com.google.android.exoplayer2`) is no longer supported. **Add AndroidX Media3 before updating**, see [Migrating from Exoplayer to AndroidX Media3](docs/install.md#migrating-from-exoplayer-to-androidx-media3). Without Media3, video and audio In-Apps are not shown, and App Inbox messages with video or audio are removed from the device.

* **[iOS Platform]**
  * The minimum iOS deployment target for your app is now iOS 15.1 (previously iOS 9.0), as required by React Native 0.76. The native CleverTap iOS SDK 7.9.1 and later needs iOS 15.0, and the SDK's podspec stays at 15.0. Raise your app's deployment target to 15.1 before updating. Xcode 27 also rejects any pod target below iOS 15, so add the `post_install` hook from the [iOS 15 minimum and Xcode 27](docs/install.md#ios-15-minimum-and-xcode-27) section to your Podfile.
  * Add the CleverTap `source` lines to your Podfile (see [CocoaPods source](docs/install.md#cocoapods-source-required-to-keep-receiving-updates)). CleverTap iOS SDK 7.9.2 is published to CleverTap's specs repo, not to CocoaPods trunk.
  * Apps built with the iOS 26 SDK or later must use the UIScene lifecycle. An app without it logs a warning on iOS 26 and crashes at launch on iOS 27. Add a scene manifest and a `SceneDelegate`, and move deep link and universal link handling there. See [iOS 15 minimum and Xcode 27](docs/install.md#ios-15-minimum-and-xcode-27).

Version 4.6.0 *(November 20 2026)*
-------------------------------------------
**What's new**
* **[Android Platform]**
  * Supports [CleverTap Android SDK v8.6.0](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-860-november-10-2026).
  * Send Test previews (In-App, App Inbox, Display Unit) are now shown only when the preview push actually reached the SDK. If your app renders push notifications itself, its Android notification code must keep calling the native `CleverTapAPI` method `pushNotificationViewedEvent(extras)` after showing the notification. This is not part of the React Native JS API.
  * A very large queue of waiting In-Apps is now dropped instead of crashing the app with an `OutOfMemoryError`.

* **[iOS Platform]**
  * Adds experimental Swift Package Manager support for React Native 0.87 and later (`npx react-native spm`). CocoaPods keeps working as before. See [iOS with Swift Package Manager](docs/install.md#ios-with-swift-package-manager-experimental).
  * Documents the CocoaPods `source` line to add to your `ios/Podfile` ahead of CocoaPods trunk becoming read-only on December 2, 2026. Existing installs are unaffected. See the [iOS install instructions](docs/install.md#cocoapods-source-required-to-keep-receiving-updates).

**Bug Fixes**
* **[iOS Platform]**
  * Fixes `setOptOut(userOptOut, true)` ignoring `allowSystemEvents` and `discardInAppNotifications(dismissInAppIfVisible)` receiving a wrong value on the New Architecture. Affected versions 3.8.0 to 4.5.0.
  
* **[Android Platform]**  
  * Fixes a crash when showing a full-screen custom HTML In-App with a very large payload, and re-shows a full-screen In-App if the app was killed while it was on screen.
  * Fixes a startup crash in minified release builds made with AGP 9.
  * Fixes SSL pinning (`CLEVERTAP_SSL_PINNING`) silently falling back to normal HTTPS because the bundled certificate could not be loaded. If you use pinning with a custom proxy or handshake domain, make sure its certificate chains to an Amazon Trust Services root. If pinning cannot be set up on a device, the SDK still uses normal HTTPS and logs an error (unless the CleverTap debug level is off).
  * Adds WorkManager 2.9.1 to 2.10.2 compatibility.

Version 4.5.0 *(November 2 2026)*
-------------------------------------------
**What's new**
* **[Android Platform]**
  * Supports [CleverTap Android SDK v8.5.0](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-850-october-15-2026).
  * Supports Live Updates - a single ongoing notification that is refreshed in place over the course of a campaign. These arrive as standard push notifications and are rendered by the native SDK, so there is no JavaScript API to call. Setup and any custom rendering are done on the Android side of your app.
  * The App-Launch In-App can now wait up to 3 seconds for personalized content before showing.
  * Fixes App Inbox video not playing when switching tabs, App-Launch In-Apps with recommendations showing twice, and In-App / Native Display day and week frequency caps resetting one period late.

* **[iOS Platform]**
  * Supports [CleverTap iOS SDK v7.9.0](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-790-october-15-2026).
  * Adds support for In-App campaigns personalized with recommendations, so only one In-App is shown on app launch. Native Display units from a recommendations response are now merged by unit ID instead of replacing the existing set.
  * Fixes event name and property validation warnings being replayed on later calls.

* **[Android and iOS Platform]**
  * Adds Native Display frequency caps. Call pushDisplayUnitViewedEventForID once per real impression, as it now counts toward the caps.
  * Native Display split-click and view attribution - per-element and per-slide (carousel) clicks and views are attributed.

**API changes**
* **[Android and iOS Platform]**
  * Adds `pushDisplayUnitElementViewedEventForID(unitID, additionalProperties)` - records a view of a single slide or element of a Native Display unit.
  * Adds `fetchNativeDisplayMeta()` - requests fresh Native Display frequency-cap rules mid-session.

**Bug Fixes**
* **[iOS Platform]**
  * Fixed a crash on the New Architecture when reporting a Display Unit element click. The native method for `pushDisplayUnitElementClickedEventForID` used the selector label `withAdditionalProperties:`, which did not match the TurboModule spec parameter name `additionalProperties`. On the New Architecture the mismatch raised an `unrecognized selector` exception.
  * Fixed a crash on the New Architecture when registering a push token through `pushRegistrationToken`. The native method used the selector label `withPushType:`, which did not match the TurboModule spec parameter name `pushType`.

Version 4.4.0 *(October 9 2026)*
-------------------------------------------
**What's new**
* **[iOS Platform]**
  * Supports [CleverTap iOS SDK v7.8.2](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-782-september-4-2026).

* **[Android and iOS Platform]**
  * Multi-instance support — one app can now talk to several CleverTap accounts. `CleverTap.createInstance(config)` creates an additional account from JavaScript and `CleverTap.getInstance(accountId)` returns the handle of an existing one. A handle has the same methods as `CleverTap`, but every call and listener on it goes to that one account. The top-level `CleverTap` object keeps addressing the default (manifest / plist) account exactly as before. See the [Multiple CleverTap Accounts guide](docs/multiinstance.md).
  * Launch configs — list additional accounts in your `Application` / `AppDelegate` so they are created at process start like the default account and receive push notifications and launch-time content from the first screen. Android: pass them to `CleverTapRnAPI.initReactNativeIntegration(context, launchConfigs)` or override `CleverTapApplication.launchConfigs()`. iOS: call `applicationDidLaunchWithOptions:launchConfigs:`.
  * The `High` encryption level (all stored data, not only PII) is documented and reachable from JavaScript through the `encryptionLevel` key of `createInstance`. The default account sets it with value `2` in the existing `CLEVERTAP_ENCRYPTION_LEVEL` / `CleverTapEncryptionLevel` keys.

**API changes**
* **[Android Platform]**
  * Adds `CleverTapRnAPI.initReactNativeIntegration(context, launchConfigs)`, the `CleverTapLaunchConfig` class and the `CleverTapApplication.launchConfigs()` override hook. Existing one-argument calls keep working.
* **[iOS Platform]**
  * Adds `-[CleverTapReactManager applicationDidLaunchWithOptions:launchConfigs:]` and the `CleverTapReactLaunchConfig` class.
  * **Behavior change:** callback methods now report an error (`CleverTap is not initialized`) when the addressed account does not exist. Previously most of them never called back. Android already behaved this way; its error text is `CleverTap not initialized`.

* **[Android and iOS Platform]**
  * Adds `createInstance(config)` and `getInstance(accountId)`, the account handle (`CleverTapInstance`) and the `CleverTapInstanceConfig` and `CleverTapEventSubscription` TypeScript types.
  * `addListener` now returns a subscription object; call `subscription.remove()` to detach that one handler.
  * `createInstance` validates its config: a missing or empty `accountId` / `accountToken`, a value of the wrong type, or `cleverTapId` without `useCustomCleverTapId: true` rejects the promise with code `EINVALID`; a native creation failure rejects with `ECREATE`.
  * **Behavior change:** `CleverTap.removeListener(eventName)` now removes only the listeners added through `CleverTap.addListener`. Previously it removed every listener for that event name app-wide, including ones other libraries added on the raw event emitter.
  * **Behavior change:** after `setInstanceWithAccountId('B')`, top-level listeners receive only account B's events. Previously they received the old and the new account's events merged.
  * **Behavior change:** calling `NativeModules.CleverTapReact.*` directly is not supported and now breaks: every bridge method gained a trailing account argument, and old-architecture Android throws `got N arguments, expected N+1`. Always call through the `CleverTap` object.

**Bug Fixes**
* **[iOS Platform]**
  * Fixes a bug where In-App campaigns triggered by custom events could not match device and app properties.
  * Fixes a bug where discarded event names were stored in preferences and sent back to the server on every request.
  * Fixes a bug where stored Client-Side and Server-Side In-Apps were cleared when the delivery mode was missing.

Version 4.3.1 *(September 3 2026)*
-------------------------------------------
**Bug Fixes**
* **[Android Platform]**
  * Fixes a rare crash at app startup that could occur when a listener is registered at the same moment the SDK is delivering buffered events, by locking the event buffer on writes as well as drains.
  * Fixes a crash and occasional loss of remote-config variables when they are defined while updated values arrive from the server, by holding them in a thread-safe map.

Version 4.3.0 *(August 20 2026)*
-------------------------------------------
**What's new**
* **[Android Platform]**
  * Supports [CleverTap Android SDK v8.4.1](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-841-august-2026).
  * Accessibility improvements across in-apps and App Inbox — dynamic text scaling, screen-reader announcements, content descriptions for close buttons/images/media controls, a larger 48dp dismiss tap target, and corrected carousel navigation for TalkBack.
  * Custom-HTML header and footer in-apps now render when the host Activity is not a `FragmentActivity` (for example Unity or Unreal game engines). Opt in with the `CLEVERTAP_INAPP_FRAGMENTLESS_BANNERS` manifest flag; it is off by default, so existing apps are unaffected.

* **[iOS Platform]**
  * Supports [CleverTap iOS SDK v7.8.1](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-781-august-07-2026).
  * Accessibility improvements across in-apps and App Inbox — VoiceOver labels, a larger dismiss-button tap area, and better handling of image content descriptions.
  
* **[Android and iOS Platform]**
  * Spin-the-Wheel and Scratch Card gamified in-app templates — available to campaigns built with the Advanced InApp Builder, no app-side wiring needed.
  * Per-element click attribution for in-apps — the `Notification Clicked` event now records which element of the in-app was tapped, across all templates. Tap-outside(iOS) and swipe-to-dismiss(Android and iOS) gestures are now configurable per campaign and are tracked as `Notification Clicked` events too.

**API changes**
* **[Android and iOS Platform]**
  * Adds `dismissPipInApp()` — dismisses the Picture-in-Picture in-app notification currently on screen. It does nothing when no PiP in-app is visible, and never affects other in-app types.

**Bug Fixes**
* **[Android Platform]**
  * Fixes App Inbox messages never being saved on Android 6.0 through Android 10 (API 23–29), which left the inbox permanently empty on those devices. Affects every app using App Inbox on RN SDK v4.1.0 and v4.2.0; messages reappear on the next inbox fetch after updating, with no code change on your side.
  * Fixes the built-in App Inbox not repainting the message list after a pull-to-refresh — newly fetched messages previously appeared only after closing and reopening the inbox.
  * Fixes a crash when a Picture-in-Picture in-app played video on Android 6.0. Only affects apps whose `minSdkVersion` is below 24; the same fix also covers in-app and App Inbox video playback on that OS version.
  * Fixes a rare NPE that occurs when the push permission prompt is triggered from a background thread by ensuring it is launched on the main thread.

* **[iOS Platform]**
  * Fixes the built-in App Inbox not repainting the message list after a pull-to-refresh — newly fetched messages previously appeared only after closing and reopening the inbox.
  * Fixes in-apps that were missed while the app was in the background not being shown when the app returned to the foreground.
  * Fixes the `Notification Clicked` event not carrying deeplink properties for custom-HTML in-apps.
  * Fixes client-side in-apps not being persisted when an empty campaign list was received.
  * Fixes full-screen cover in-apps built with the Advanced InApp Builder not respecting the device safe area.
  * Fixes two potential crashes — one while saving variable diffs, and one during simultaneous variable updates.

Version 4.2.0 *(June 5 2026)*
-------------------------------------------
**What's new**
* **[Android Platform]**
  * Supports [CleverTap Android SDK v8.3.0](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-830-june-2026).
  * App Inbox Cross-Device Sync — inbox state (read, deleted) syncs across a user's devices automatically. Includes a pull-to-refresh gesture in the built-in `showInbox()` view, throttled to once every 5 minutes.

* **[iOS Platform]**
  * Supports [CleverTap iOS SDK v7.7.1](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-771-june-04-2026).
  * App Inbox Cross-Device Sync — inbox state (read, deleted) syncs across a user's devices automatically. Includes a pull-to-refresh gesture in the built-in App Inbox view, throttled to once every 5 minutes.
  * Silent-in-foreground push notifications via the `wzrk_sif:true` payload key — server-controlled, no app-side wiring needed when using `autoIntegrate`.

**API changes**
* **[Android and iOS Platform]**
  * Adds a new API `fetchInbox(callback?)` to trigger an on-demand inbox refresh. The callback is optional and receives `(error, success)` once the fetch completes. Throttled to once every 5 minutes between consecutive calls.
    * `fetchInbox()` — fire-and-forget
    * `fetchInbox((err, success) => { ... })` — with completion callback
  * Adds a new API `pushDisplayUnitElementClickedEventForID(unitID, additionalProperties)` to record a `Notification Clicked` event for a specific element within a Native Display Unit. `additionalProperties` is merged with cached `wzrk_*` attribution fields for finer-grained click analytics.
  
**Bug Fixes**
* **[iOS Platform]**
  * Fixes a bug where server-side InApps evaluation IDs were being duplicated in UserDefaults.
  * Fixes a bug where apps were freezing when InApps were being shown in low network conditions.

Version 4.1.0 *(April 30 2026)*
-------------------------------------------
**What's new**
* **[Android Platform]**
  * Supports [CleverTap Android SDK v8.1.0](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-810-april-17-2026).
  * Adds Picture-in-Picture In-App Notifications support.
  * Adds GIF and video media support in InApp templates.

* **[iOS Platform]**
  * Supports [CleverTap iOS SDK v7.6.0](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-760-april-17-2026).
  * Adds Picture-in-Picture In-App Notifications support.
  * Adds GIF and video media support in InApp templates.

**API changes**
* **[Android and iOS Platform]**
  * Adds a new API `unmute()` to clear a backend-imposed mute state, resuming network operations immediately.
    * `unmute()`

**Breaking Changes**
* **[Android Platform]**
  * Raises the minimum supported Android API level to 23.
  * Deprecates ExoPlayer integration. Migrate to Media3 before upgrading to v5.0.0.

Version 4.0.0 *(March 17 2026)*
-------------------------------------------
**What's new**
* **[Android Platform]**
  * Supports [CleverTap Android SDK v8.0.0](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-800-february-20-2026).

* **[iOS Platform]**
  * Supports [CleverTap iOS SDK v7.5.1](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-751-march-4-2026).

**Bug Fixes**
* **[iOS Platform]**
  * Fixes a bug where `CleverTapInAppNotificationShowed` was not called.
  * Fixes a bug where onUserLogin was creating additional guids only for encryption level high.
  
Version 3.9.0 *(February 17 2026)*
-------------------------------------------
**What's new**
* **[Android Platform]**
  * Supports [CleverTap Android SDK v7.8.0](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-780-january-22-2026).

* **[iOS Platform]**
  * Supports [CleverTap iOS SDK v7.5.0](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-750-february-9-2026).

* **[Android and iOS Platform]**
  * Adds support for inaction in-app notifications. This server-side feature allows triggering in-app notifications when users do not perform specific actions within a defined timeframe.
  * Adds support for nested objects ingestion in event and profile properties, enabling more complex data structures for richer user profiling and event tracking.

Version 3.8.1 *(January 14 2026)*
-------------------------------------------
**What's new**
* **[iOS Platform]**
  * Supports [CleverTap iOS SDK v7.4.2](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-742-january-14-2026).

**Bug Fixes**
* **[iOS Platform]**
  * Fixes a bug where DOB value is passed incorrectly when performing profile events.
  * Optimizes app initialization sequence by loading variable and variant caches earlier in the startup process.

Version 3.8.0 *(December 22 2025)*
-------------------------------------------
**What's new**
* **[Android Platform]**
  * Supports [CleverTap Android SDK v7.7.1](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-771-december-02-2025).

* **[iOS Platform]**
  * Supports [CleverTap iOS SDK v7.4.1](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-741-december-02-2025).

**API changes**
* **[Android and iOS Platform]**
  * Adds a new API `variants` to fetch A/B experiment variants for the user, enabling easier access to experiment data for custom implementations.
    * `variants()`
  * Adds a new overloaded API for `discardInAppNotifications()` method. Calling this with `true` immediately dismisses any currently visible In-App notification in addition to clearing the queue of pending messages.
    * `discardInAppNotifications(dismissInAppIfVisible: Boolean)`

Version 3.7.0 *(October 3 2025)*
-------------------------------------------
**What's new**
* **[Android Platform]**
  * Supports [CleverTap Android SDK v7.5.2](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-752-september-11-2025).

* **[iOS Platform]**
  * Supports [CleverTap iOS SDK v7.3.3](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-733-september-11-2025).

**Bug Fixes**
* **[Android and iOS Platform]**
  * Fixes [#480](https://github.com/CleverTap/clevertap-react-native/issues/480) – an issue where dates were incorrectly parsed for the case-sensitive `DOB` key.

Version 3.6.0 *(July 17 2025)*
-------------------------------------------
**What's new**
* **[Android Platform]**
  * Supports [CleverTap Android SDK v7.5.0](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-750-july-11-2025).

* **[iOS Platform]**
  * Supports [CleverTap iOS SDK v7.3.1](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-731-july-15-2025).

**API changes**
* **[Android and iOS Platform]**
  * Updates the `setOptOut(userOptOut)` API. This upgraded API improves GDPR opt-out functionality by allowing you to control whether critical system events (such as app installs, uninstalls, and push notification registration) are still sent to CleverTap, even when a user has opted out of tracking. This helps you respect user privacy choices while still maintaining essential app functionality and compliance with regulations. This is non-breaking change.
    * `setOptOut(userOptOut, allowSystemEvents)`
    
**Bug Fixes**
* **[iOS Platform]**
   * Fixes a `No new templates are synced` error while syncing new custom templates.
   * Fixes a Local Push Primer crash when asking for push permission using promptForPushPermission.

Version 3.5.0 *(June 27 2025)*
-------------------------------------------
**What's new**
* **[Android Platform]**
  * Supports [CleverTap Android SDK v7.4.1](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-741-june-27-2025).

* **[iOS Platform]**
  * Supports [CleverTap iOS SDK v7.2.1](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-721-june-27-2025).

Version 3.4.0 *(28 March 2025)*
-------------------------------------------
> ⚠️ **NOTE**  
> Please refer to [this guide](https://developer.clevertap.com/docs/clevertap-huawei-push-integration) for changed integration steps for Huawei PushProvider for android.

**What's new**
* **[Android Platform]**
  * Supports [CleverTap Android SDK v7.3.1](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-731-march-27-2025).

* **[iOS Platform]**
  * Supports [CleverTap iOS SDK v7.1.1](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-711-march-17-2024).

**API changes**
* **[Android and iOS Platform]**
  * Adds new API to register push tokens
    * `pushRegistrationToken(your_token, pushType)`: Register the token for providers other than `FCM`. Refer [here](docs/usage.md#registering-hpsbaidu-token) for example usage.
    * `setFCMPushToken(your_token)`: Register the token for `FCM` only. Refer [here](docs/usage.md#registering-fcm-token) for example usage.
  * **Removes:** The legacy token registration APIs have been removed to make push providers injectable. The above mentioned APIs should be used in it's place. The removed APIs include:
    - `setPushToken(value, type)`

Version 3.3.0 *(17 March 2025)*
-------------------------------------------
Refer to the [troubleshoot guide](docs/install.md#troubleshooting) if you encounter any errors while upgrading to this version.

**What's new**

* **[Android Platform]**
  * Supports [CleverTap Android SDK v7.2.2](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-722-january-21-2025).
  * Adds support for Android 15, making it compliant with Android 15 requirements. Details [here](https://developer.android.com/about/versions/15/summary).
  * Upgrades the algorithm used for encryption of PII data, making it compliant with [OWASP](https://mas.owasp.org/MASTG/0x04g-Testing-Cryptography/). Uses `AndroidKeyStore` for securely backing up encryption key on API levels 23+.
  * Updates `minSdkVersion` to API 21 (Android 5.0).

Version 3.2.0 *(5 February 2025)*
-------------------------------------------
**What's new**

* **[Android Platform]**
  * Supports [CleverTap Android SDK v7.1.2](https://github.com/CleverTap/clevertap-android-sdk/blob/develop/docs/CTCORECHANGELOG.md#version-712-january-29-2025).
  * Adds support to hide large icon in android notifications by sending `wzrk_hide_large_icon` key in notification payload.
  
* **[iOS Platform]**
  * Supports [CleverTap iOS SDK v7.1.0](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-710-january-21-2024).

* **[Android and iOS Platform]**
- Adds support for triggering InApps based on first-time event filtering in multiple triggers. Now you can create campaign triggers that combine recurring and first-time events. For example: Trigger a campaign when "Charged" occurs (every time) OR "App Launched" occurs (first time only).
- Adds new user-level event log tracking system to store and manage user event history. New APIs include:
  - `getUserEventLog(<eventName>)`: Get details about a specific event
  - `getUserEventLogCount(<eventName>)`: Get count of times an event occurred
  - `getUserLastVisitTs()`: Get timestamp of user's last app visit
  - `getUserAppLaunchCount()`: Get total number of times user has launched the app
  - `getUserEventLogHistory()`: Get full event history for current user

#### API Changes

- **Deprecates:**  The old event tracking APIs tracked events at the device level rather than the user level, making it difficult to maintain accurate user-specific event histories, especially in multi-user scenarios. The following methods have been deprecated in favor of new user-specific event tracking APIs that provide more accurate, user-level analytics. These deprecated methods will be removed in future versions with prior notice:
  - `eventGetDetail()`: Use `getUserEventLog()` instead for user-specific event details
  - `eventGetOccurrences()`: Use `getUserEventLogCount()` instead for user-specific event counts
  - `eventGetFirstTime()`: Use `getUserEventLog()` instead for user-specific first occurrence timestamp
  - `eventGetLastTime()`: Use `getUserEventLog()` instead for user-specific last occurrence timestamp
  - `sessionGetPreviousVisitTime()`: Use `getUserLastVisitTs()` instead for user-specific last visit timestamp
  - `sessionGetTotalVisits()`: Use `getUserAppLaunchCount()` instead for user-specific app launch count
  - `getEventHistory()`: Use `getUserEventLogHistory()` instead for user-specific event history

Version 3.1.1 *(6 November 2024)*
-------------------------------------------
**Bug Fixes**

* **[iOS Platform]**
  * Fixes a bug where the push notification callback was getting triggered twice in killed state.

Version 3.1.0 *(25 October 2024)*
-------------------------------------------
**What's new**

* **[Android Platform]**
  * Supports [CleverTap Android SDK v7.0.2](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-702-october-10-2024).
  * Adds support for custom handshake domain configuration in android manifest

* **[iOS Platform]**
  * Supports [CleverTap iOS SDK v7.0.2](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-702-october-10-2024).
  * Adds support for custom handshake domains.

* **[Android and iOS Platform]**
  * Adds support for File Type Variables in Remote Config. Please refer to the [Remote Config Variables](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/docs/Variables.md) doc to read more on how to integrate this in your app.
  * Adds support for Custom Code Templates. Please refer to the [CustomCodeTemplates.md](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CustomCodeTemplates.md) doc to read more on how to integrate this in your app.
  * Adds support for custom code in-app templates definitions through a json scheme.

**Bug Fixes**
* **[Android and iOS Platform]**
  * Fixes a missing import statement in the index.js file https://github.com/CleverTap/clevertap-react-native/issues/431
  * Fixes https://github.com/CleverTap/clevertap-react-native/issues/426

Version 3.0.0 *(8 October 2024)*
-------------------------------------------
**What's new**

* **[Android Platform]**
  * Supports [CleverTap Android SDK v7.0.1](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-701-september-2-2024).
  * Removes character limit of maximum 3 lines from `AppInbox` messages.
  * Deprecates `CleverTapModule.setInitialUri()` in favour of `CleverTapRnAPI.setInitialUri()`. Refer to [step 4](docs/integration.md#step4)

* **[iOS Platform]**
  * Supports [CleverTap iOS SDK v7.0.1](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-701-august-22-2024).

* **[Android and iOS Platform]**
  * Adds support for triggering InApps based on user attribute changes.
  * Migrates the bridge to a backwards-compatible [New Architecture Turbo Module](docs/integration.md).
    * The CleverTap ReactNative SDK continues to be compatible with both the Old and the New Architecture.

**Breaking Changes**
* **[Android Platform]**
  * Ensure that your custom `Application` class, extends the `CleverTapApplication` or calls `CleverTapRnAPI.initReactNativeIntegration(this);` to enable the functionality of `ClevertapPushNotificationClicked` and few other callbacks linked to killed state. Refer to [step 3](docs/integration.md#step3a)

**Bug Fixes**
* **[Android Platform]**
  * Fixes an ANR caused by extremely old InApp campaigns.
  * Fixes an issue where incorrect callbacks were sent for InApps when the phone was rotated.
  * Fixes an issue where an InApp was displayed even after all the campaigns were stopped.
  * Fixes an issue where the InApp image was not shown when the phone was rotated to landscape.
  * Fixes an issue where certain URLs loaded incorrectly in custom HTML InApp templates.

Version 2.2.1 *(12 April 2024)*
-------------------------------------------
**What's new**

* **[Android Platform]**
  * Supports [CleverTap Android SDK v6.2.1](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-621-april-11-2024).

* **[iOS Platform]**
  * Supports [CleverTap iOS SDK v6.2.1](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-621-april-12-2024).

**Bug Fixes**
* **[Android Platform]**
  * Fixes a crash due to `IllegalArgumentException` caused by allowedPushType `XPS` enum.

* **[iOS Platform]**
  * Fixes a build error related to privacy manifests when statically linking the SDK using Cocoapods.


Version 2.2.0 *(5 April 2024)*
-------------------------------------------
> ⚠️ **NOTE**
2.2.0 produces a crash, please update to 2.2.1 and above. 

**What's new**

* **[Android Platform]**
  * Supports [CleverTap Android SDK v6.2.0](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-620-april-3-2024).

* **[iOS Platform]**
  * Supports [CleverTap iOS SDK v6.2.0](https://github.com/CleverTap/clevertap-ios-sdk/releases/tag/6.2.0).
  * Updates privacy manifests.

**API Changes**
  * Removes all Xiaomi related public methods as the Xiaomi SDK has been discontinued. Details [here](https://developer.clevertap.com/docs/discontinuation-of-xiaomi-push-service).
  * Changes the function definition of `setPushToken` to `setPushToken: function (token, type)` i.e it no more accepts `region` as a parameter.

**Bug Fixes**
* **[Android Platform]**
  * Extends the push primer callback to notify permission denial when cancel button is clicked on `PromptForSettings` alert dialog.
  * Fixes a crash due to `NullPointerException` related to `deviceInfo.deviceId`.
  * Fixes an ANR related to `isMainProcess` check.
  * Fixes an ANR due to eager initialisation of `CtApi` triggered by DeviceId generation.
  * Fixes an android build issue related to `package name not found` for apps with `ReactNative` version _0.70 or lower_.

* **[iOS Platform]**
  * Fixes a bug where client side in-apps were not discarded when rendering status is set to "discard".


Version 2.1.0 *(7 March 2024)*
-------------------------------------------
**What's new**

* **[Android Platform]**
  * Supports [CleverTap Android SDK v6.1.1](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-611-january-15-2024).
  * Supports Android 14, made it compliant with Android 14 requirements. Details [here](https://developer.android.com/about/versions/14/summary)
  * Upgrades AGP to 8.2.2 for building the SDK and adds related consumer proguard rules
  * Deprecates Xiaomi public methods as we are sunsetting SDK. Details [here](https://dev.mi.com/distribute/doc/details?pId=1555).
  * Adds Accessibility ids for UI components of SDK
  * Migrates JobScheduler to WorkManager for Pull Notifications.

* **[iOS Platform]**
  * Supports [CleverTap iOS SDK v6.1.0](https://github.com/CleverTap/clevertap-ios-sdk/releases/tag/6.1.0).
  * Adds privacy manifests for CleverTap-iOS-SDK & CleverTapLocation.

**Bug Fixes**
* **[Android Platform]**
  * Fixes InApps crash in a rare activity destroyed race condition
  * Fixes Potential ANR in a race condition of SDK initialisation in multithreaded setup

* **[iOS Platform]**
  * Fixed a crash due to out of bounds in NSLocale implementation.

Version 2.0.0 *(15 February 2024)*
-------------------------------------------
**What's new**
* **[Android Platform]**
  * Supports [CleverTap Android SDK v6.0.0](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-600-january-15-2024).

* **[iOS Platform]**
  * Supports [CleverTap iOS SDK v6.0.0](https://github.com/CleverTap/clevertap-ios-sdk/releases/tag/6.0.0).
  
* **[Android and iOS Platform]**
  * Adds support for client-side in-apps.
  * Adds new API `clearInAppResources(boolean)` to delete images and gifs which are preloaded for inapps in cs mode
  * Adds new API `fetchInApps()` to explicitly fetch InApps from the server

**Bug Fixes**
* **[Android Platform]**
  * Fixes a bug where JavaScript was not working for custom-html InApp header/footer templates.
  * Fixes an NPE related to AppInbox APIs.
  * Fixes a ClassCastException in defineVariable API of Product Experiences.
  * Fixes a resource name conflict with the firebase library in fcm_fallback_notification_channel_label
  * Fixes a StrictMode Violation spawning from ctVariables.init().
  * Removes use of lossy conversions leading to an issue in PushTemplates.
  * Handles an edge case related to migration of encryption level when local db is out of memory

* **[iOS Platform]**
  * Fixes a bug where some in-apps were not being dismissed.

Version 1.2.1 *(25 October 2023)*
-------------------------------------------
**What's new**
* **[Android Platform]**
  * Supports [CleverTap Android SDK v5.2.1](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-521-october-12-2023).
  * Adds Custom Proxy Domain functionality for Push Impressions and Events raised from CleverTap Android SDK. Please refer to [Usage.md](docs/usage.md#integrate-custom-proxy-domain) file to read more on how to configure custom proxy domains in Android.

* **[iOS Platform]**
  * Supports [CleverTap iOS SDK v5.2.1](https://github.com/CleverTap/clevertap-ios-sdk/releases/tag/5.2.1).
  * Adds support to enable `NSFileProtectionComplete` to secure App’s document directory.
  
* **[Android and iOS Platform]**
  * Adds in-built support to send the default locale(i.e.language and country) data to the dashboard and exposed public API `CleverTapPlugin.setLocale(Locale locale)` to set the custom locale, for LP Parity.
  * Adds support for Integration Debugger to view errors and events on the dashboard when the debugLevel is set to 3 using `CleverTapPlugin.setDebugLevel(3)`.
  * Adds support to configure first tab title in App Inbox.

**Changes**
* **[iOS Platform]**
  * Updated logic to retrieve country code using NSLocale above iOS 16 as `CTCarrier` is deprecated above iOS 16 with no replacements, see [Apple Doc](https://developer.apple.com/documentation/coretelephony/ctcarrier).
  * Updated logic to not send carrier name above iOS 16 in CTCarrier field.

**Bug Fixes**
* **[iOS Platform]**
  * Fixes a crash in iOS 17/Xcode 15 related to alert inapps.

Version 1.2.0 *(18th August 2023)*
-------------------------------------------

**What's new**

* **[Android Platform]**
  * Supports [CleverTap Android SDK v5.2.0](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-520-august-10-2023).
  * ***Note: RenderMax Push SDK functionality is now supported directly within the CleverTap Core SDK***. Please remove the [integrated RenderMax SDK](https://developer.clevertap.com/docs/react-native-push-notification#integrate-rendermax-push-sdk-with-react-native) before you upgrade to CleverTap React Native SDK for this version.
  * Adds support for developer defined default notification channel. Please refer to the [Usage.md](https://github.com/CleverTap/clevertap-react-native/blob/master/docs/usage.md#default-notification-channel) file to read more on how to setup default channel in your app. Also please note that this is only supported for CleverTap core notifications. Support for push templates will be released soon.

* **[iOS Platform]**
  * Supports [CleverTap iOS SDK v5.2.0](https://github.com/CleverTap/clevertap-ios-sdk/releases/tag/5.2.0).

* **[Android and iOS Platform]**
  * Adds support for encryption of PII data wiz. Email, Identity, Name and Phone. Please refer to [Usage.md](https://github.com/CleverTap/clevertap-react-native/blob/master/docs/usage.md#encryption-of-pii-data) file to read more on how to enable/disable encryption of PII data.
  * Adds support for custom KV pairs common to all inbox messages in App Inbox.

**API Changes**
* **[Android Platform]**
  * Adds `SCCampaignOptOut` Event to Restricted Events Name List for **internal use**.
  * Adds custom sdk versions to `af` field for **internal use**.

**Breaking API Changes**
* **[Android Platform]**
  * **CTFlushPushImpressionsWork breaks custom WorkerFactory implementation of an App**:
    * If you are using custom `WorkFactory` implementation of `WorkManager` for Android platform then make sure that you correctly handle workers defined by CleverTap SDK and other third party dependencies.
    * You must return `null` from `createWorker()` for any unknown workerClassName. Please check implementation provided in the blog [here](https://medium.com/androiddevelopers/customizing-workmanager-fundamentals-fdaa17c46dd2).

**Bug Fixes**
* **[Android Platform]**
  * Fixes [#393](https://github.com/CleverTap/clevertap-android-sdk/issues/393) - push permission flow crash when context in CoreMetadata is null.
  * Fixes [#428](https://github.com/CleverTap/clevertap-android-sdk/issues/428) - Race-condition when detecting if an in-app message should show.
  * Fixes Push primer alert dialog freeze behavior, which became unresponsive when clicked outside the window.
  * Fixes a bug where addMultiValueForKey and addMultiValuesForKey were overwriting the current values of the user properties instead of appending it.

Version 1.1.2 *(31st July 2023)*
-------------------------------------------
**New Updates**
- Supports [CleverTap iOS SDK v5.1.2](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-512-july-28-2023).

**Bug Fixes**
- [iOS platform]Fixed a bug where the App Inbox would appear empty.

Version 1.1.1 *(2nd May 2023)*
-------------------------------------------
- Bug fixes and performance improvements.

Version 1.1.0 *(29th May 2023)*
-------------------------------------------
**New Updates**
- Supports [CleverTap Android SDK v5.0.0](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-500-may-5-2023).
- Supports [CleverTap iOS SDK v5.0.1](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-501-may-17-2023).
- Adds support for **Remote Config Variables**. Please refer to the [Remote Config Variables doc](https://github.com/CleverTap/clevertap-react-native/blob/da2c3188fb5db6248f136e52f4b9e3372c26e78a/docs/Variables.md) to read more on how to integrate this to your app.
- Adds new API `dismissInbox()` to dismiss the App Inbox screen.
- Adds new APIs, `markReadInboxMessagesForIDs(Array)` and `deleteInboxMessagesForIDs(Array)` to mark read and delete an array of Inbox Messages respectively.

**API Changes**

***Deprecated:*** The following methods and classes related to Product Config and Feature Flags have been marked as deprecated in this release, instead use new Remote Config Variables feature. These methods and classes will be removed in the future versions with prior notice.
    
  - Product config
    - Methods
      - `setDefaultsMap`
      - `fetch`
      - `activate`
      - `fetchAndActivate`
      - `setMinimumFetchIntervalInSeconds`
      - `resetProductConfig`
      - `getProductConfigString`
      - `getProductConfigBoolean`
      - `getNumber`
      - `getLastFetchTimeStampInMillis`

    - Callbacks
      - `CleverTap.CleverTapProductConfigDidInitialize`
      - `CleverTap.CleverTapProductConfigDidFetch`
      - `CleverTap.CleverTapProductConfigDidActivate`

  - Feature flags
    - `getFeatureFlag`
    - `CleverTap.CleverTapFeatureFlagsDidUpdate` callback

**Breaking Change**
- Streamlines the payload for various callbacks across Android and iOS platform. Refer [doc](https://github.com/CleverTap/clevertap-react-native/blob/master/docs/callbackPayloadFormat.md) for detailed changes.

**Changes**
- ***[Android and iOS platforms]: Adds `contentPageIndex` and `buttonIndex` arguments to the payload sent via `CleverTap.CleverTapInboxMessageTapped` listener:*** The `contentPageIndex` indicates the page index of the content, which ranges from 0 to the total number of pages for carousel templates. For non-carousel templates, the value is always 0, as they only have one page of content. The `buttonIndex` represents the index of the App Inbox button clicked (0, 1, or 2). A value of -1 in `buttonIndex` indicates the App Inbox item is clicked.
- ***[Android Platform] Behavioral change of CleverTap.CleverTapInboxMessageTapped listener:*** Previously, the callback was raised when the App Inbox item is clicked. Now, it is also raised when the App Inbox button is clicked. It matches the behavior in iOS platform.

**Bug Fixes**
- Fixes a bug where App Inbox was not respecting the App Inbox background color when no tabs are provided.
- Fixes the non-EU retry mechanism bug.

Version 1.0.3 *(3rd May 2023)*
-------------------------------------------
- Fixes a bug where notification clicked callbacks were not working for killed state in iOS.

Version 1.0.2 *(3rd April 2023)*
-------------------------------------------
- Supports [CleverTap iOS SDK v4.2.2](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-422-april-03-2023)

Version 1.0.1 *(8th March 2023)*
-------------------------------------------
- Supports [CleverTap Android SDK v4.7.5](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-475-march-6-2023)
- Supports [CleverTap Android RenderMax SDK v1.0.3](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTRENDERMAXCHANGELOG.md#version-103-march-6-2023)
- Supports [CleverTap Android Push Templates SDK v1.0.8](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTPUSHTEMPLATESCHANGELOG.md#version-108-march-8-2023)
- Make sure you update all three above versions for compatibility and smooth working.

Version 1.0.0 *(20 January 2023)*
-------------------------------------------
- Adds below new public APIs to support [CleverTap Android SDK v4.7.2](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-472-december-16-2022) and [CleverTap iOS SDK v4.2.0](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-420-december-13-2022)
  - `isPushPermissionGranted()`, `promptPushPrimer(object)`, `promptForPushPermission(boolean)` 
- Adds push permission callback method which returns true/false after user allow/deny the notification permission.
- Refer [Push Primer doc](./docs/pushprimer.md) for more details.

Version 0.9.7 *(3rd May 2023)*
-------------------------------------------
- Fixes a bug where notification clicked callbacks were not working for killed state in iOS. 
- [Android] Make sure the maximum deployment version is Android 12.

Version 0.9.6 *(3 April 2023)*
-------------------------------------------
- Supports [CleverTap Android SDK v4.6.9](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-468-march-22-2023)
- Supports [CleverTap iOS SDK v4.2.2](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-422-april-03-2023)
- **[Breaking Change]**: Renames the `itemIndex` field with the `contentPageIndex` field in the payload of the `CleverTap.CleverTapInboxMessageTapped` callback.
- **[Parity with iOS platform]**:
  The `CleverTap.CleverTapInboxMessageTapped` callback now provides a different value for `contentPageIndex`(ex-`itemIndex`) compared to before. Previously, it used to indicate the position of the clicked item within the list container of the App Inbox. However, now it indicates the page index of the content, which ranges from 0 to the total number of pages for carousel templates. For non-carousel templates, the value is always 0, as they only have one page of content.
- **[Type Definitions support in typescript]**: Supports type definitions for the event names that are available for Javascript.

Version 0.9.5 *(27 March 2023)*
-------------------------------------------
- Supports [CleverTap Android SDK v4.6.8](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md#version-468-march-22-2023)
- Supports [CleverTap iOS SDK v4.2.1](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-421-march-22-2023)
- Supports [CleverTap Android RenderMax SDK v1.0.3](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTRENDERMAXCHANGELOG.md#version-103-march-6-2023)
- Supports [CleverTap Push Templates SDK v1.0.5.1](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTPUSHTEMPLATESCHANGELOG.md#version-1051-march-15-2023).
- Make sure you update all four above versions for compatibility and smooth working.
- **Note:** This release is being done for Android 12 targeted users.
- **[Android and iOS platforms]**:
Adds `itemIndex` and `buttonIndex` arguments to the payload sent via App Inbox Message tapped listener: `CleverTap.CleverTapInboxMessageTapped`. The `itemIndex` corresponds the index of the item clicked in the list whereas the `buttonIndex` for the App Inbox button clicked (0, 1, or 2). A value of -1 in `buttonIndex` indicates the App Inbox item is clicked.
- **[Android Platform] Behavioral change of `CleverTap.CleverTapInboxMessageTapped` listener**:
Previously, the callback was raised when the App Inbox item is clicked. Now, it is also raised when the App Inbox button is clicked. It matches the behavior in iOS platform. 

Version 0.9.4 *(28 November 2022)*
-------------------------------------------
- Supports [CleverTap iOS SDK v4.1.5](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-415-november-15-2022)
- Supports `setInstanceWithAccountId` method
- Supports using specific CleverTap instance


Version 0.9.3 *(1 November 2022)*
-------------------------------------------
- Supports CleverTap Android Core SDK [v4.6.6](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md) and associated enhancements


Version 0.9.2 *(7 October 2022)*
-------------------------------------------
- Supports [CleverTap iOS SDK v4.1.2](https://github.com/CleverTap/clevertap-ios-sdk/blob/master/CHANGELOG.md#version-412-september-16-2022) and associated enhancements
- Supports App Inbox Message tapped listener: `CleverTap.CleverTapInboxMessageTapped`

Version 0.9.1 *(21 September 2022)*
-------------------------------------------
- Supports CleverTap Android Core SDK [v4.6.3](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md) and associated enhancements
- Supports CleverTap Android Push Templates SDK [v1.0.5](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTPUSHTEMPLATESCHANGELOG.md) and associated enhancements
- Supports CleverTap Android HMS SDK [v1.3.1](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTHUAWEIPUSHCHANGELOG.md) and associated enhancements
- Supports CleverTap Android XPS SDK [v1.5.0](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTXIAOMIPUSHCHANGELOG.md) and associated Android 12, Region Changes and other enhancements

Version 0.9.0 *(23rd August 2022)*
-------------------------------------------
- Supports [CleverTap Android SDK v4.6.0](https://github.com/CleverTap/clevertap-android-sdk/releases/tag/corev4.6.0_ptv1.0.4)

Version 0.8.1 *(7th March 2022)*
-------------------------------------------
- Supports CleverTap iOS SDK `v4.0.0`
- Abstract out notification click callback logic for killed state in Android.

Version 0.8.0 *(17th January 2022)*
-------------------------------------------
- Supports [CleverTap Android SDK v4.4.0](https://github.com/CleverTap/clevertap-android-sdk/releases/tag/core-v4.4.0)

Version 0.7.0 *(30th November 2021)*
-------------------------------------------
- Supports CleverTap Android SDK `v4.3.1` backing Android 12

Version 0.6.0 *(3rd September 2021)*
-------------------------------------------
- Adds public methods for suspending/discarding & resuming InApp Notifications
- Adds public methods to increment/decrement values set via User properties
- Deprecates `profileGetCleverTapID()` and `profileGetCleverTapAttributionIdentifier()`
- Adds a new public method `getCleverTapID()` as an alternative to above deprecated methods
- Supports CleverTap iOS SDK `v3.10.0`

Version 0.5.2 *(20th July 2021)*
-------------------------------------------
- Supports CleverTap Android SDK `v4.2.0`
- Android SDK `v4.2.0` fixes NPE for `recordScreenView()` in Android

Version 0.5.1 *(5th May 2021)*
-------------------------------------------
- Update and Freeze [CleverTap React Native Podspec](/clevertap-react-native.podspec) to a specific version of a CleverTap iOS SDK
- Supports CleverTap iOS SDK v3.9.3
- Supports CleverTap Android SDK v4.1.1
- Removes Product Experiences (Dynamic Variables) related code
- Removed `pushGooglePlusPerson` and `profileSetGraphUser` API

Version 0.5.0 *(15th October 2020)*
-------------------------------------------
- Supports [CleverTap iOS SDK v3.9.1](https://github.com/CleverTap/clevertap-ios-sdk/releases/tag/3.9.1)
- Supports **Major release** of [CleverTap Android SDK v4.0.0](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTCORECHANGELOG.md), which will break your existing integration. Please go through [Migration guide](https://github.com/CleverTap/clevertap-android-sdk/blob/master/docs/CTV4CHANGES.md) for smooth integration. 
- Adds `removeListener` method to remove single listener at a time.
- Deprecated `removeListeners()` method because it was removing all listeners including listeners defined in an Application [issue/104](https://github.com/CleverTap/clevertap-react-native/issues/104).
- Allow choosing text(with colour) when no messages to display in App Inbox

Version 0.4.5 *(19th August 2020)*
-------------------------------------------
- Adds a callback to provide Push Notifications custom key-value pairs
- Supports CleverTap [Android](https://github.com/CleverTap/clevertap-android-sdk/releases/tag/3.8.2) and [iOS](https://github.com/CleverTap/clevertap-ios-sdk/releases/tag/3.8.2) SDK v3.8.2

Version 0.4.4 *(12th June 2020)*
-------------------------------------------
- Use v0.4.5
- Performance improvements and fixes

Version 0.4.3 *(20 May 2020)*
-------------------------------------------
- Use v0.4.5
- Added support for Product Config and Feature Flags methods
- Added fix for TypeError: EventEmitter.removeListeners is not a function

Version 0.4.2 *(15 April 2020)*
-------------------------------------------
- Use v0.4.5
- Added support for Xiaomi/Baidu Push methods

Version 0.4.1 *(30 March 2020)*
-------------------------------------------
- Use v0.4.5
- Update to CleverTap Android SDK v3.7.2

Version 0.4.0 *(17 March 2020)*
-------------------------------------------
- Use v0.4.5
- Adds support for Custom App Inbox & Native Display
- Supports CleverTap Android SDK v3.7.0
- Supports CleverTap iOS SDK v3.7.3

Version 0.3.9 *(26 February 2020)*
-------------------------------------------
- Update to CleverTap Android SDK v3.6.4

Version 0.3.8 *(15 January 2020)*
-------------------------------------------
- Update to CleverTap Android SDK v3.6.3

Version 0.3.7 *(28 December 2019)*
-------------------------------------------
- Added method to custom handle Push Notifications in Android

Version 0.3.6 *(12 December 2019)*
-------------------------------------------
- Update to CleverTap iOS SDK v 3.7.2

Version 0.3.5 *(3 October 2019)*
-------------------------------------------
- Update to CleverTap Android SDK v 3.6.0
- Update to CleverTap iOS SDK v 3.7.0

Version 0.3.4 *(10 June 2019)*
-------------------------------------------
- Added fixes for Typescript

Version 0.3.3 *(29 May 2019)*
-------------------------------------------
- Update to CleverTap Android SDK v 3.5.1
- Update to CleverTap iOS SDK v 3.5.0

Version 0.3.2 *(24 April 2019)*
-------------------------------------------
- Add support for Typescript

Version 0.3.1 *(18 April 2019)*
-------------------------------------------
- Update to CleverTap iOS SDK v 3.4.2
- Added the local clevertap-react-native Podspec for integrating the React Native iOS bridge via Cocoapods.

Version 0.3.0 *(14 February 2019)*
-------------------------------------------
- Update to CleverTap Android SDK v 3.4.2
- Update to CleverTap iOS SDK v 3.4.1

Version 0.2.6 *(13 November 2018)*
-------------------------------------------
- Update to CleverTap Android SDK v 3.3.2

Version 0.2.5 *(31 October 2018)*
-------------------------------------------
- Update to CleverTap iOS SDK v 3.3.0
- Update to CleverTap Android SDK v 3.3.1

Version 0.2.4 *(26 September 2018)*
-------------------------------------------
- Update to CleverTap iOS SDK v 3.2.2

Version 0.2.3 *(11 September 2018)*
-------------------------------------------
- Update to CleverTap Android SDK v 3.2.0
- Update to CleverTap iOS SDK v 3.2.0

Version 0.2.2 *(22 July 2018)*
-------------------------------------------
- Fix Node 10 install.js issue

Version 0.2.1 *(21 May 2018)*
-------------------------------------------
- Update to CleverTap Android SDK v 3.1.10

Version 0.2.0 *(15 May 2018)*
-------------------------------------------
- Update to CleverTap Android SDK v 3.1.9
- Update to CleverTap iOS SDK v 3.1.7
- Support for Android O Notification Channels with custom sound
- New APIs for GDPR compliance
- Adds Android support for recordScreenView API

Version 0.1.9 *(05 January 2018)*
-------------------------------------------
- Update to CleverTap Android SDK v 3.1.8
- Support for Android O Notification Channels


Version 0.1.8 *(26 October 2017)*
-------------------------------------------
- fix react-native dependency 

Version 0.1.7 *(19 October 2017)*
-------------------------------------------
- fix for breaking change in RN v0.47 Android
- update iOS for RN v0.49

Version 0.1.6 *(13 October 2017)*
-------------------------------------------
Update to CleverTap iOS SDK v 3.1.6

Version 0.1.5 *(10 October 2017)*
-------------------------------------------
Update to CleverTapAndroidSDK v 3.1.7

Version 0.1.4 *(21 September 2017)*
-------------------------------------------
*(Supports CleverTap 3.1.5/3.1.6 and React Native v0.41.2)*

Version 0.1.3 *(30 June 2017)*
-------------------------------------------
*(Supports CleverTap 3.1.4 and React Native v0.41.2)*

Adds recordScreenView api for iOS

Version 0.1.2 *(16 February, 2017)*
-------------------------------------------
*(Supports CleverTap 3.1.2 and React Native v0.41.2)*

Add CleverTapSDK framework as zip + postinstall unzip, as npm doesn't like iOS framework symlinks.

Version 0.1.1 *(15 February, 2017)*
-------------------------------------------
*(Supports CleverTap 3.1.2 and React Native v0.41.2)*

Add missing header search path.

Version 0.1.0 *(15 February, 2017)*
-------------------------------------------
*(Supports CleverTap 3.1.2 and React Native v0.41.2)*

Initial release.
