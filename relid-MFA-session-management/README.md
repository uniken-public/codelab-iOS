# REL-ID Swift/iOS Codelab: Multi-Factor Authentication & Session Management

[![Swift](https://img.shields.io/badge/Swift-5.0-orange.svg)](https://swift.org/)
[![iOS](https://img.shields.io/badge/iOS-13.0%2B-blue.svg)](https://developer.apple.com/ios/)
[![REL-ID SDK](https://img.shields.io/badge/REL--ID%20SDK-v25.06.03-green.svg)](https://developer.uniken.com/)
[![UIKit](https://img.shields.io/badge/UIKit-Storyboards-blue.svg)]()
[![MFA](https://img.shields.io/badge/MFA-Enabled-orange.svg)]()
[![Session Management](https://img.shields.io/badge/Session-Management-blue.svg)]()

> **Codelab Step 3:** Master Multi-Factor Authentication and Session Management with REL-ID SDK

This folder contains the Swift/iOS source code demonstrating [REL-ID MFA and Session Management](https://codelab.uniken.com/codelabs/ios-session-management-flow/index.html?index=..%2F..index#0)

## 🔐 What You'll Learn

In this comprehensive codelab, you'll master production-ready authentication and session management patterns for native iOS:

### Multi-Factor Authentication (MFA)
- ✅ **User Enrollment Flow**: Complete user registration with cyclical validation
- ✅ **Password Management**: Policy-based password creation and verification
- ✅ **Activation Codes**: Handle activation code generation and validation
- ✅ **Local Device Authentication (LDA)**: Biometric (Touch ID/Face ID) consent management

### Session Management
- ✅ **Session Timeout Handling**: Hard timeouts and idle timeout warnings with modal UI
- ✅ **Session Extension**: User-initiated session extension capabilities with API integration
- ✅ **Background/Foreground Tracking**: Accurate timer management across app states with NotificationCenter
- ✅ **Modal UI Components**: Session timeout alerts with countdown timers and user controls
- ✅ **Session State Management**: Global session management with singleton pattern
- ✅ **Automatic Navigation**: Seamless navigation to home screen on session expiration

### Architecture Patterns
- ✅ **Simple Closure-Based Callbacks**: Easy-to-understand event handling (no Combine complexity)
- ✅ **Singleton State Management**: Global session manager for app-wide session handling
- ✅ **UIKit + Storyboards**: Visual, copy-paste friendly UI implementation
- ✅ **Direct SDK Integration**: Straightforward SDK calls without abstraction layers

## 🎯 Learning Objectives

By completing this comprehensive authentication and session management codelab, you'll be able to:

### Multi-Factor Authentication
1. **Implement cyclical user validation** with RDNACallbacks protocol patterns
2. **Build password management systems** with dynamic policy validation
3. **Handle activation code workflows** with retry logic and verification
4. **Create LDA consent flows** with iOS biometric APIs (Touch ID/Face ID)

### Session Management
5. **Implement session timeout systems** with hard and idle timeout handling
6. **Build session extension capabilities** with user-friendly modal interfaces and API integration
7. **Handle background/foreground transitions** with accurate timer management using NotificationCenter
8. **Create session timeout alerts** with countdown timers and extension controls in Storyboard
9. **Manage session state globally** using singleton SessionManager pattern
10. **Implement automatic navigation** on session expiration with proper cleanup

### Architecture & Best Practices
11. **Design closure-based callback architectures** with RDNADelegateManager
12. **Create singleton state management** for global session features
13. **Build with UIKit + Storyboards** for visual, educational iOS development
14. **Integrate SDK APIs directly** with simple, straightforward patterns

## 🏗️ Prerequisites

Before starting this codelab, ensure you've completed:

- **[REL-ID MFA Integration Codelab (iOS)](https://codelab.uniken.com/codelabs/ios-mfa-codelab/index.html?index=..%2F..index#0)** - Foundation concepts required
- Understanding of iOS navigation patterns (UINavigationController)
- Experience with UIKit and Storyboard-based development
- Knowledge of authentication and session management principles
- Familiarity with closure-based callback patterns in Swift
- Understanding of singleton design patterns
- Experience with UIViewController lifecycle methods

## 📁 MFA & Session Management Application Structure

```
relid-MFA-session-management/
├── 📱 Complete Swift/iOS MFA & Session App
│   ├── relidcodelab.xcodeproj  # Xcode project
│   ├── relidcodelab.xcworkspace # Workspace (CocoaPods)
│   ├── Podfile                  # CocoaPods dependencies
│   └── RELID.xcframework        # REL-ID Native SDK
│
├── 📦 MFA & Session Architecture
│   └── relidcodelab/
│       ├── Sources/
│       │   ├── Tutorial/        # Complete tutorial flow
│       │   │   ├── Navigation/  # Simple navigation coordinator
│       │   │   │   └── AppCoordinator.swift  # Closure-based coordinator
│       │   │   ├── Screens/     # All ViewControllers
│       │   │   │   ├── Components/
│       │   │   │   │   └── PaddedLabel.swift
│       │   │   │   ├── MFA/     # 🔐 MFA-specific ViewControllers
│       │   │   │   │   ├── CheckUserViewController.swift
│       │   │   │   │   ├── SetPasswordViewController.swift
│       │   │   │   │   └── UserLDAConsentViewController.swift
│       │   │   │   └── Tutorial/ # Base tutorial screens
│       │   │   └── Utils/
│       │   │       └── UIExtensions.swift
│       │   │
│       │   └── Uniken/          # 🛡️ REL-ID Integration
│       │       ├── Session/     # ⏱️ Session Management (KEY FEATURE)
│       │       │   ├── SessionManager.swift
│       │       │   │                # - Hard timeout management
│       │       │   │                # - Idle timeout warnings
│       │       │   │                # - Session extension API calls
│       │       │   │                # - Background/foreground tracking
│       │       │   ├── SessionAlertViewController.swift
│       │       │   │                # - Countdown timer display
│       │       │   │                # - Session extension controls
│       │       │   │                # - Auto-navigation on expiry
│       │       │   └── SessionAlert.storyboard
│       │       │                    # - Complete UI in Storyboard
│       │       │                    # - Overlay, container, countdown
│       │       │                    # - All IBOutlet connections
│       │       ├── MTD/         # Threat detection (from previous codelab)
│       │       │   └── MTDThreatManager.swift
│       │       ├── Services/    # 🔧 Core SDK services
│       │       │   ├── RDNAService.swift
│       │       │   │                # - extendSessionIdleTimeout() API
│       │       │   │                # - All MFA APIs
│       │       │   └── RDNADelegateManager.swift
│       │       │                    # - 49 @required protocol methods
│       │       │                    # - Session callback closures:
│       │       │                    #   * onSessionTimeout
│       │       │                    #   * onSessionTimeOutNotification
│       │       │                    #   * onSessionExtensionResponse
│       │       ├── CP/
│       │       │   └── agent_info.json
│       │       └── Utils/
│       │           ├── ConnectionProfileParser.swift
│       │           └── PasswordPolicyHelper.swift
│       │
│       ├── Base.lproj/
│       │   ├── Main.storyboard        # Main app storyboard (10+ scenes)
│       │   └── LaunchScreen.storyboard
│       ├── AppDelegate.swift
│       ├── SceneDelegate.swift        # SessionManager initialization
│       └── Info.plist

```

## 🚀 Quick Start

### Installation & Setup

```bash
# Navigate to the codelab folder
cd relid-codelab-ios/relid-MFA-session-management

# Ensure RELID.xcframework is present in project root
ls RELID.xcframework

# Install CocoaPods dependencies
pod install

# Open the workspace (not .xcodeproj!)
open relidcodelab.xcworkspace

# In Xcode:
# 1. Select relidcodelab scheme
# 2. Choose iOS Simulator (iPhone 14 or later recommended)
# 3. Press Cmd+R to build and run
```

### Running the Application

1. **Build the project**: Product → Build (Cmd+B)
2. **Run on simulator**: Product → Run (Cmd+R)
3. **Follow the tutorial flow**: Start from TutorialHomeScreen
4. **Test session management**: After logging in, wait for idle timeout or trigger manually

## 🎓 Learning Checkpoints

### Checkpoint 1: Multi-Factor Authentication Mastery
- [ ] I understand cyclical user validation with RDNACallbacks protocol
- [ ] I can implement password creation with dynamic policy parsing and validation
- [ ] I can handle activation code workflows with retry logic
- [ ] I can create LDA consent flows with iOS biometrics (Touch ID/Face ID)
- [ ] I understand closure-based callback patterns for SDK integration

### Checkpoint 2: Session Management Implementation (KEY FOCUS)
- [ ] I can implement hard session timeout handling with mandatory navigation to home
- [ ] I can create idle session timeout warnings with extension capabilities
- [ ] I can build SessionManager singleton for global session state management
- [ ] I can implement SessionAlertViewController with countdown timers in Storyboard
- [ ] I understand background/foreground timer accuracy with NotificationCenter observers
- [ ] I can integrate `extendSessionIdleTimeout()` API with proper error handling
- [ ] I can handle session extension responses with success/failure feedback using closures
- [ ] I can implement automatic navigation cleanup on session expiration
- [ ] I can create dedicated storyboards for reusable components (SessionAlert.storyboard)

### Checkpoint 3: Closure-Based Architecture
- [ ] I can design centralized callback management with RDNADelegateManager
- [ ] I can implement closure properties for session events
- [ ] I can handle session-specific callbacks: onSessionTimeout, onSessionTimeOutNotification, onSessionExtensionResponse
- [ ] I can create singleton state management for session features
- [ ] I can dispatch callbacks to main thread for UI safety

### Checkpoint 4: Production MFA & Session Applications
- [ ] I can integrate MFA and Session Management features cohesively
- [ ] I can create storyboard-based UI for session components
- [ ] I can build reusable session patterns and components
- [ ] I can implement Swift patterns for production-ready session handling

## Closure-Based Architecture with Session Management Focus

This application demonstrates advanced REL-ID SDK integration with emphasis on Session Management using simple Swift patterns:

### Core Architecture Components

#### 🛠️ Service Layer
- **`RDNAService.swift`**: Singleton service managing REL-ID SDK APIs
  - MFA APIs: `setUser()`, `setPassword()`, `setUserConsentForLDA()`, `resetAuthState()`
  - **Session APIs**: `extendSessionIdleTimeout()` for session extension (returns RDNAError synchronously)

- **`RDNADelegateManager.swift`**: Implements RDNACallbacks protocol (49 methods)
  - Handles all SDK callbacks with closure-based dispatch
  - **Session Callback Closures**:
    ```swift
    var onSessionTimeout: ((String) -> Void)?
    var onSessionTimeOutNotification: ((String, String, Int, Int, RDNAGeneralInfo) -> Void)?
    var onSessionExtensionResponse: ((String, RDNAGeneralInfo, RDNARequestStatus, RDNAError) -> Void)?
    ```
  - Main thread dispatch for UI safety
  - Comprehensive logging for debugging

#### 🗺️ Singleton-Based Session Management
- **`SessionManager`**: Global session timeout management (KEY COMPONENT)
  - **Hard session timeouts** with mandatory navigation to home screen
  - **Idle timeout warnings** with user-friendly modal presentation
  - **Session extension capabilities** with API integration and success/failure handling
  - **Background/foreground timer accuracy** using NotificationCenter observers
  - **Modal state management** with countdown timers and user controls
  - **Automatic cleanup** on session expiration with navigation coordination

#### 🔄 Key Session Management Patterns

**Session Extension API Integration**
```swift
// Session extension with proper error handling
func handleExtendSession() {
    isProcessingExtension = true
    currentOperation = .extending

    let error = RDNAService.shared.extendSessionIdleTimeout()

    if error.longErrorCode != 0 {
        // Immediate error
        showErrorAlert(title: "Extension Failed", message: error.errorString)
    }
    // else: Wait for onSessionExtensionResponse callback
}
```

**Session Event Management**
```swift
// Setup session callbacks in SessionManager
func setupSessionHandlers() {
    let delegateManager = RDNADelegateManager.shared

    // Hard timeout
    delegateManager.onSessionTimeout = { [weak self] message in
        self?.handleHardTimeout(message: message)
    }

    // Idle timeout warning
    delegateManager.onSessionTimeOutNotification = { [weak self] userID, message, timeLeft, canExtend, info in
        self?.handleIdleTimeoutNotification(
            userID: userID,
            message: message,
            timeLeftInSeconds: timeLeft,
            sessionCanBeExtended: canExtend,
            info: info
        )
    }

    // Extension response
    delegateManager.onSessionExtensionResponse = { [weak self] userID, info, status, error in
        let isSuccess = error.longErrorCode == 0 && status.statusCode == 100
        if isSuccess {
            self?.dismissAlert()
        } else {
            self?.showErrorAlert(title: "Extension Failed", message: error.errorString)
        }
    }
}
```

## 📚 Advanced Resources

- **REL-ID MFA Documentation**: [Multi-Factor Authentication Guide](https://developer.uniken.com/docs/challenges)
- **REL-ID Session Management**: [Session Timeout Implementation Guide](https://developer.uniken.com/docs/creating-a-new-session)
- **UIKit Navigation**: [UINavigationController Patterns](https://developer.apple.com/documentation/uikit/uinavigationcontroller)
- **Storyboard Development**: [Interface Builder Guide](https://developer.apple.com/library/archive/documentation/ToolsLanguages/Conceptual/Xcode_Overview/DesigningwithStoryboards.html)
- **NotificationCenter**: [Background/Foreground Handling](https://developer.apple.com/documentation/foundation/notificationcenter)
- **Closures in Swift**: [Swift Closure Patterns](https://docs.swift.org/swift-book/LanguageGuide/Closures.html)

## 💡 Pro Tips

### Multi-Factor Authentication
1. **Test cyclical validation flows** - Users may need multiple attempts for username/password validation
2. **Parse password policies dynamically** - Extract password policies from SDK challenge data
3. **Handle iOS biometrics correctly** - Map Touch ID/Face ID authentication types from RDNALDACapabilities enum
4. **Provide real-time validation feedback** - Show password policy compliance and form validation errors

### Session Management (KEY FOCUS)
5. **Distinguish session timeout types** - Hard timeouts vs idle warnings require different UI and user actions
6. **Implement accurate background timers** - Use NotificationCenter observers for didEnterBackground/willEnterForeground
7. **Handle session extension gracefully** - Provide clear feedback for `extendSessionIdleTimeout()` success/failure
8. **Use dedicated storyboards** - Create separate storyboards for reusable components (SessionAlert.storyboard)
9. **Manage session state with singletons** - Use SessionManager.shared for app-wide coordination
10. **Implement countdown timers accurately** - Show remaining time with proper formatting (MM:SS) and real-time updates using Timer
11. **Handle session extension API properly** - Include loading states, error handling, and response callbacks
12. **Navigate automatically on timeout** - Use AppCoordinator to navigate to home screen when session expires
13. **Test session scenarios thoroughly** - Test hard timeouts, idle warnings, extensions, and background/foreground transitions

### Architecture & Development
14. **Use simple closures** - Avoid Combine complexity, stick to closure-based callbacks for educational clarity
15. **Leverage Swift optionals safely** - Check SDK types in headers (verify ! vs ? vs non-optional)
16. **Test on real devices and simulator** - Session timing and app state transitions behave differently
17. **Debug with comprehensive logging** - Use print() statements for session flow debugging
18. **Create visual UI with Storyboards** - Use Interface Builder for educational, copy-paste friendly UI
19. **Handle errors gracefully** - Check RDNAError.longErrorCode and RDNARequestStatus.statusCode
20. **Verify SDK types** - Always check SDK headers (RDNA.h, RDNAStruct.h) before coding

## 🔧 iOS-Specific Implementation Details

### Session Alert UI Pattern
```swift
// Using dedicated SessionAlert.storyboard
let storyboard = UIStoryboard(name: "SessionAlert", bundle: nil)
let alert = storyboard.instantiateViewController(
    withIdentifier: "SessionAlertViewController"
) as! SessionAlertViewController

// Configure with closures
alert.configure(
    type: .idleTimeout,
    message: "Your session will expire soon",
    timeLeftInSeconds: 300,
    canExtend: true,
    onExtend: { self.handleExtendSession() },
    onDismiss: { self.handleDismiss() }
)

// Present modally
alert.modalPresentationStyle = .overFullScreen
topViewController.present(alert, animated: true)
```

### Background Timer Accuracy
```swift
// Track background time with NotificationCenter
NotificationCenter.default.addObserver(
    self,
    selector: #selector(appDidEnterBackground),
    name: UIApplication.didEnterBackgroundNotification,
    object: nil
)

@objc func appDidEnterBackground() {
    backgroundTime = Date()
}

@objc func appWillEnterForeground() {
    let elapsed = Int(Date().timeIntervalSince(backgroundTime!))
    countdown = max(0, countdown - elapsed)
}
```

### SDK Type Verification
```swift
// ALWAYS verify types against SDK headers!
// Example: RDNAChallengeResponse has sessionInfo (NOT session!)

func onUserLoggedIn(_ userID: String, challengeResponse response: RDNAChallengeResponse, error: RDNAError) {
    // ✅ CORRECT
    let sessionID = response.sessionInfo.sessionID

    // ❌ WRONG - Property doesn't exist!
    // let sessionID = response.session.sessionID
}
```

## 🧪 Testing the Session Management Features

1. **Test Hard Timeout**:
   - Configure short mandatory timeout on server
   - Login to app
   - Wait for timeout
   - Verify red modal appears with "Close" only
   - Verify navigation to home screen

2. **Test Idle Timeout Warning**:
   - Configure idle timeout on server
   - Login to app and reach dashboard
   - Stay idle until warning appears
   - Verify orange modal with countdown timer
   - Verify "Extend Session" and "Close" buttons

3. **Test Session Extension**:
   - Trigger idle timeout warning
   - Click "Extend Session"
   - Verify loading state ("Extending...")
   - Verify modal dismisses on success
   - Verify error alert on failure

4. **Test Background Timer**:
   - Trigger idle timeout warning
   - Note countdown time
   - Minimize app to background
   - Wait 30 seconds
   - Return to foreground
   - Verify countdown adjusted correctly

---

**🔐 Congratulations! You've mastered Multi-Factor Authentication and Session Management with REL-ID SDK on iOS!**

*You're now equipped to build production-ready iOS applications with comprehensive MFA flows and sophisticated session management using simple, educational Swift patterns. Use this knowledge to create secure, user-friendly applications that provide excellent authentication experiences while maintaining user sessions intelligently.*
