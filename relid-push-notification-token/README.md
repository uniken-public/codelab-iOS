# REL-ID iOS Codelab: Push Notification Integration

[![Swift](https://img.shields.io/badge/Swift-5.0-orange.svg)](https://swift.org/)
[![iOS](https://img.shields.io/badge/iOS-13.0+-blue.svg)](https://developer.apple.com/)
[![REL-ID SDK](https://img.shields.io/badge/REL--ID%20SDK-v25.06.03-green.svg)](https://developer.uniken.com/)
[![Push Notifications](https://img.shields.io/badge/Push%20Notifications-APNS%20%2B%20FCM-orange.svg)]()
[![Firebase](https://img.shields.io/badge/Firebase-11.15.0-yellow.svg)]()

> **Codelab Advanced:** Master Push Notification Integration with REL-ID SDK token management for iOS

This folder contains the source code for the solution demonstrating [REL-ID Push Notification Integration](https://codelab.uniken.com/codelabs/ios-push-notification-integration/index.html?index=..%2F..index#0) with secure token registration for iOS applications.

## 🔔 What You'll Learn

In this advanced push notification codelab, you'll master production-ready APNS and FCM integration patterns for iOS:

- ✅ **APNS Token Capture**: Direct capture of Apple Push Notification Service tokens from iOS
- ✅ **FCM Token Management**: Firebase Cloud Messaging integration for cross-platform support
- ✅ **REL-ID SDK Integration**: Token registration via `getDeviceToken()` callback pattern
- ✅ **Service Architecture**: Singleton pattern with PushNotificationManager
- ✅ **Token Segregation**: Separate storage and management of APNS and FCM tokens
- ✅ **Permission Handling**: iOS notification authorization with UNUserNotificationCenter
- ✅ **Token Refresh**: Automatic token refresh handling via MessagingDelegate

## 🎯 Learning Objectives

By completing this Push Notification Integration codelab, you'll be able to:

1. **Capture APNS tokens directly** from iOS via AppDelegate callbacks
2. **Integrate Firebase Messaging** for cross-platform FCM token generation
3. **Implement getDeviceToken() callback** for REL-ID SDK token requests
4. **Build PushNotificationManager** with singleton pattern and token segregation
5. **Handle iOS permissions** with UNUserNotificationCenter authorization
6. **Manage token lifecycle** with automatic refresh and dual-token storage
7. **Debug push notification flows** on both simulator and real devices

## 🏗️ Prerequisites

Before starting this codelab, ensure you have:

- **Xcode 14.0+** - Latest stable version of Xcode
- **iOS 13.0+** - Target deployment version
- **CocoaPods** - Dependency manager installed and configured
- **Firebase Project** - Google Firebase project with FCM and iOS app configured
- **REL-ID SDK Integration** - Basic understanding of REL-ID SDK architecture
- **Swift Knowledge** - Familiarity with Swift 5.0+ and iOS development
- **iOS Notifications** - Understanding of APNS and notification permissions

## 📁 Push Notification Project Structure

```
relid-push-notification-token/
├── 📱 iOS Push Notification App
│   ├── relidcodelab.xcodeproj      # Xcode project
│   ├── relidcodelab.xcworkspace    # CocoaPods workspace (use this!)
│   ├── Podfile                      # 🆕 Firebase/Messaging dependency
│   ├── Pods/                        # CocoaPods dependencies
│   └── RELID.xcframework            # REL-ID native SDK
│
├── 📦 Push Notification Source Architecture
│   └── relidcodelab/
│       ├── AppDelegate.swift        # 🆕 APNS token capture callbacks
│       ├── SceneDelegate.swift      # Scene lifecycle management
│       ├── Info.plist               # App configuration and permissions
│       │
│       ├── Sources/
│       │   ├── Tutorial/            # Tutorial screens and navigation
│       │   │   ├── Navigation/      # App navigation structure
│       │   │   │   └── AppCoordinator.swift        # Simple navigation coordinator
│       │   │   ├── Screens/         # ViewControllers
│       │   │   │   ├── MFA/         # MFA integration screens
│       │   │   │   │   ├── CheckUserViewController.swift
│       │   │   │   │   ├── SetPasswordViewController.swift
│       │   │   │   │   ├── DashboardViewController.swift
│       │   │   │   │   └── ...
│       │   │   │   ├── Notification/ # 🔔 Push Notification Demo
│       │   │   │   │   ├── GetNotificationsViewController.swift  # Notification display
│       │   │   │   │   └── NotificationActionModalViewController.swift
│       │   │   │   └── Tutorial/     # Base tutorial screens
│       │   │   │       ├── TutorialHomeViewController.swift
│       │   │   │       ├── TutorialSuccessViewController.swift
│       │   │   │       └── TutorialErrorViewController.swift
│       │   │   └── Utils/           # UI utilities and extensions
│       │   │
│       │   └── Uniken/              # 🛡️ REL-ID SDK Integration
│       │       ├── Services/        # 🆕 Push Notification Services
│       │       │   ├── RDNAService.swift             # SDK method wrapper
│       │       │   ├── RDNADelegateManager.swift     # 🆕 getDeviceToken() callback
│       │       │   └── PushNotificationManager.swift # 🆕 APNS + FCM token management
│       │       ├── MTD/             # Threat detection integration
│       │       ├── Session/         # Session management
│       │       ├── CP/              # Connection profile
│       │       │   └── agent_info.json
│       │       └── Utils/           # Helper utilities
│       │           ├── ConnectionProfileParser.swift
│       │           ├── ProgressHelper.swift
│       │           └── UIColor+Extensions.swift
│       │
│       ├── Base.lproj/
│       │   ├── Main.storyboard      # UI layout with all screens
│       │   └── LaunchScreen.storyboard
│       └── Assets.xcassets/         # App assets and icons
│
└── 📚 Production Configuration
    ├── Podfile                      # 🆕 Firebase/Messaging pod
    ├── Podfile.lock                 # Locked dependency versions
    └── GoogleService-Info.plist     # ⚠️ Add from Firebase Console!
```

## 🚀 Quick Start

### Installation & Setup

```bash
# Navigate to the codelab folder
cd relid-push-notification-token

# Ensure RELID.xcframework is present in project root
ls RELID.xcframework

# ⚠️ IMPORTANT: Add GoogleService-Info.plist
# 1. Download from Firebase Console (iOS app settings)
# 2. Place in relidcodelab/ directory (same level as Info.plist)

# Install CocoaPods dependencies (includes Firebase)
pod install

# Open the workspace (NOT .xcodeproj!)
open relidcodelab.xcworkspace

# In Xcode:
# 1. Select your development team in Signing & Capabilities
# 2. Build and run on device/simulator (Cmd+R)
```

### Verify Push Notification Features

Once the app launches, verify these push notification capabilities:

1. ✅ APNS token capture on real devices (AppDelegate callback)
2. ✅ FCM token generation via Firebase Messaging
3. ✅ Automatic permission requests via UNUserNotificationCenter
4. ✅ Token segregation (separate APNS and FCM storage)
5. ✅ REL-ID SDK token delivery via `getDeviceToken()` callback
6. ✅ Token refresh handling with automatic updates

### Expected Console Output

```
PushNotificationManager - Starting FCM initialization for iOS
PushNotificationManager - Permission granted: true
PushNotificationManager - Registering for remote notifications

📱 AppDelegate - APNS token received from iOS
   Length: 64 chars
   Token: 1a2b3c4d5e6f7890abcdef...

📱 PushNotificationManager - APNS token stored directly from iOS

☁️ PushNotificationManager - FCM token received
   Length: 142 chars
   Token: c182el8_tE4ShVOJ77J6oT:APA91b...

✅ PushNotificationManager - Tokens status:
   APNS: Available (from AppDelegate)
   FCM:  Available

RDNADelegateManager - SDK requested device token
   Type: FCM
   Length: 142 chars
```

## 🎓 Learning Checkpoints

### Checkpoint 1: REL-ID getDeviceToken Callback Pattern
- [ ] I understand why iOS uses `getDeviceToken()` callback instead of direct `setDeviceToken()` API
- [ ] I can implement RDNADelegateManager's `getDeviceToken()` method correctly
- [ ] I know how to store and return tokens when REL-ID SDK requests them
- [ ] I can debug token delivery issues and callback invocation
- [ ] I understand the difference between push registration methods (iOS vs Android)

### Checkpoint 2: APNS vs FCM Token Management
- [ ] I can capture APNS tokens directly via AppDelegate callbacks
- [ ] I understand when to use APNS tokens vs FCM tokens
- [ ] I can implement token segregation with separate storage
- [ ] I know how to forward APNS tokens to Firebase for FCM generation
- [ ] I can handle both token types and return the appropriate one to REL-ID SDK

### Checkpoint 3: Service Architecture & Singleton Pattern
- [ ] I can implement PushNotificationManager singleton with dual-token support
- [ ] I understand Firebase Messaging delegate methods for FCM tokens
- [ ] I can manage service lifecycle with proper initialization and cleanup
- [ ] I know how to integrate with AppDelegate for APNS token forwarding
- [ ] I can implement token refresh handling via MessagingDelegate

## 🔄 Push Notification User Flow

### Token Registration Flow (Real Device)
1. **App launches** → PushNotificationManager.initialize() called
2. **Firebase configures** → Firebase SDK initializes
3. **Permissions requested** → UNUserNotificationCenter.requestAuthorization
4. **APNS registration** → UIApplication.registerForRemoteNotifications()
5. **APNS token delivered** → AppDelegate.didRegisterForRemoteNotificationsWithDeviceToken
6. **Token stored** → PushNotificationManager.setAPNSToken() stores APNS token
7. **FCM token generated** → MessagingDelegate.didReceiveRegistrationToken
8. **Both tokens ready** → Available for REL-ID SDK via getDeviceToken()

### SDK Token Request Flow
1. **REL-ID SDK needs token** → Calls RDNADelegateManager.getDeviceToken()
2. **Fetch from manager** → PushNotificationManager.getDeviceToken(type: .fcm)
3. **Return token** → FCM token (or APNS if specified) returned to SDK
4. **SDK registers** → REL-ID backend receives token for push delivery

### Token Refresh Flow
1. **Token refresh** → Firebase automatically refreshes FCM token
2. **Delegate called** → MessagingDelegate.didReceiveRegistrationToken with new token
3. **Token updated** → PushNotificationManager updates stored FCM token
4. **Notification posted** → DeviceTokenUpdated notification broadcast
5. **SDK re-requests** → Next getDeviceToken() call returns updated token

## 📚 Advanced Resources

- **REL-ID iOS Documentation**: [iOS SDK Integration Guide](https://developer.uniken.com/docs/ios-sdk)
- **Apple Push Notifications**: [APNS Documentation](https://developer.apple.com/documentation/usernotifications)
- **Firebase Cloud Messaging iOS**: [FCM iOS Setup](https://firebase.google.com/docs/cloud-messaging/ios/client)
- **UNUserNotificationCenter**: [Notification Authorization](https://developer.apple.com/documentation/usernotifications/asking-permission-to-use-notifications)

## 💡 Pro Tips

1. **Test on real device** - APNS tokens don't work on iOS simulator, always test on physical device
2. **Use workspace** - Always open `.xcworkspace` (not `.xcodeproj`) when using CocoaPods
3. **Handle both tokens** - Store APNS and FCM separately, let backend decide which to use
4. **Clean builds** - After major changes, clean build folder and restart Xcode
5. **Check GoogleService-Info.plist** - Ensure Firebase config file is added to project
6. **Monitor logs** - Use comprehensive logging to track token flow and debugging
7. **Token timing** - APNS token may arrive before or after FCM token, handle both cases

## 🔗 Key Implementation Files

### Core Push Notification Manager
```swift
// PushNotificationManager.swift - Dual Token Management
class PushNotificationManager: NSObject {
    static let shared = PushNotificationManager()

    private var apnsToken: String?  // APNS token (64 chars)
    private var fcmToken: String?   // FCM token (140+ chars)

    enum TokenType {
        case apns  // Apple native
        case fcm   // Firebase cross-platform
    }

    func initialize() {
        // Configure Firebase
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }

        // Set messaging delegate
        Messaging.messaging().delegate = self

        // Request permissions
        requestPermissions()
    }

    func getDeviceToken(type: TokenType = .fcm) -> String {
        switch type {
        case .apns:
            return apnsToken ?? ""
        case .fcm:
            return fcmToken ?? ""
        }
    }
}
```

### AppDelegate APNS Capture
```swift
// AppDelegate.swift - Direct APNS Token Capture
func application(_ application: UIApplication,
                 didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
    // Convert APNS token to hex string
    let apnsToken = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()

    print("📱 APNS token: \(apnsToken)")

    // Store in manager
    PushNotificationManager.shared.setAPNSToken(apnsToken)

    // Pass to Firebase for FCM generation
    Messaging.messaging().apnsToken = deviceToken
}
```

### REL-ID SDK Callback
```swift
// RDNADelegateManager.swift - getDeviceToken() Callback
func getDeviceToken() -> String {
    // Return FCM token (recommended for cross-platform)
    let token = PushNotificationManager.shared.getDeviceToken(type: .fcm)

    print("RDNADelegateManager - Returning \(token.count > 100 ? "FCM" : "APNS") token")
    return token
}
```

### Firebase Messaging Delegate
```swift
// PushNotificationManager.swift - MessagingDelegate
extension PushNotificationManager: MessagingDelegate {
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        guard let fcmToken = fcmToken else {
            print("❌ FCM token is nil")
            return
        }

        // Store FCM token
        self.fcmToken = fcmToken
        print("☁️ FCM token received: \(fcmToken)")

        // Notify observers
        NotificationCenter.default.post(
            name: NSNotification.Name("DeviceTokenReady"),
            object: nil,
            userInfo: ["fcm": fcmToken, "apns": apnsToken ?? ""]
        )
    }
}
```

### Info.plist Configuration
```xml
<!-- Info.plist - Remote Notification Background Mode -->
<key>UIBackgroundModes</key>
<array>
    <string>remote-notification</string>
</array>
```

## 🐛 Troubleshooting

### APNS Token Not Available
- ✅ Running on **real device** (not simulator)?
- ✅ AppDelegate callback methods implemented correctly?
- ✅ Clean build folder and restart Xcode?
- ✅ App has notification permissions granted?
- ✅ Messaging.messaging().apnsToken being set in AppDelegate?

### FCM Token Not Generated
- ✅ GoogleService-Info.plist added to project?
- ✅ Firebase configuration in AppDelegate?
- ✅ Internet connection available?
- ✅ Bundle ID matches Firebase console configuration?

### getDeviceToken() Returns Empty
- ✅ PushNotificationManager initialized before SDK calls callback?
- ✅ Sufficient time for token generation (check logs)?
- ✅ Using `.xcworkspace` (not `.xcodeproj`)?

## 📊 Token Comparison

| Feature | APNS Token | FCM Token |
|---------|-----------|-----------|
| **Length** | 64 chars (hex) | 140+ chars (base64-like) |
| **Platform** | iOS only | Cross-platform (iOS + Android) |
| **Capture** | AppDelegate callback | MessagingDelegate |
| **Simulator** | ❌ Not available | ✅ Works |
| **Use Case** | Apple native push | Firebase unified push |
| **Recommended** | Backend flexibility | Cross-platform apps |

---

**🔔 Congratulations! You've mastered Push Notification Integration for iOS with REL-ID SDK!**

*You're now equipped to implement secure, efficient push notification systems that capture both APNS and FCM tokens, manage token lifecycle, and integrate seamlessly with REL-ID's callback-based architecture. Use this knowledge to create robust notification systems for iOS that maintain the highest security standards while supporting cross-platform push delivery.*
