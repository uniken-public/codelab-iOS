# REL-ID iOS Codelab: Step-Up Authentication with Notifications

[![iOS](https://img.shields.io/badge/iOS-13.0+-blue.svg)](https://developer.apple.com/ios/)
[![Swift](https://img.shields.io/badge/Swift-5.0-orange.svg)](https://swift.org/)
[![UIKit](https://img.shields.io/badge/UIKit-Storyboards-blue.svg)](https://developer.apple.com/documentation/uikit)
[![REL-ID SDK](https://img.shields.io/badge/REL--ID%20SDK-v25.06.03-green.svg)](https://developer.uniken.com/)
[![Step-Up Auth](https://img.shields.io/badge/Step--Up%20Auth-Enabled-blue.svg)]()
[![Challenge Mode 3](https://img.shields.io/badge/Challenge%20Mode-3-purple.svg)]()

> **Codelab Advanced:** Master Step-Up Authentication for notification actions with REL-ID SDK using native iOS Swift & UIKit

This project demonstrates [REL-ID Step-Up Authentication](https://developer.uniken.com/docs/stepup-authentication-for-actions) using secure re-authentication flows for sensitive notification actions with password and LDA verification on iOS.

## 🔐 What You'll Learn

In this advanced step-up authentication codelab, you'll master production-ready notification action authentication patterns for iOS:

- ✅ **Step-Up Authentication Flow**: `updateNotification()` → SDK checks if action requires authentication → User authenticates via password or LDA
- ✅ **Password Authentication**: SDK triggers `getPassword` delegate with `challengeMode = 3` (RDNA_OP_AUTHORIZE_NOTIFICATION)
- ✅ **LDA Authentication**: SDK handles biometric authentication internally, no `getPassword` delegate call
- ✅ **Notification Actions**: `getNotifications()` and `updateNotification()` APIs
- ✅ **Password Modal UI**: Modal dialog with attempts counter, error handling, and animations
- ✅ **Delegate-Driven Flow**: `updateNotification()` → `getPassword` (if password required) → `onUpdateNotification` delegate
- ✅ **Error Handling**: Critical status codes (110, 153) and error code (131) with alerts before logout
- ✅ **Auto-Field Clearing**: Clear password field when authentication fails and retry triggers
- ✅ **Keyboard Management**: ScrollView with proper keyboard dismissal for modal
- ✅ **Delegate Preservation**: Chain delegate callbacks for different challenge modes
- ✅ **Success Flow**: Alert confirmation with navigation to dashboard
- ✅ **Modal Presentation Hierarchy**: Proper iOS modal presentation from top-most view controller

## 🎯 Learning Objectives

By completing this Step-Up Authentication codelab, you'll be able to:

1. **Implement notification retrieval** with `getNotifications()` API and auto-loading
2. **Handle notification actions** using `updateNotification()` API with action parameters
3. **Manage step-up authentication** for password (challengeMode 3) and LDA verification
4. **Build password modal UI** with Storyboard, IBOutlets, and custom animations
5. **Handle keyboard overlap** with UIScrollView and proper keyboard dismissal
6. **Clear password fields** automatically when authentication fails and retry triggers
7. **Preserve delegate callbacks** to chain handlers for different challenge modes
8. **Handle critical status codes** with statusCode 110, 153 alerts before SDK logout
9. **Handle LDA cancellation** with error code 131 and allow user retry
10. **Debug step-up auth flows** and troubleshoot delegate preservation issues
11. **Implement proper modal presentation** from top-most view controller in hierarchy
12. **Manage modal state** with action modal remaining visible during step-up authentication

## 🔑 Step-Up Authentication Logic

**Important**: Step-up authentication requires the user to be logged in. The authentication method used for step-up depends on how the user logged in and what authentication methods are enrolled for the app.

### Authentication Enrollment During Activation

During initial activation, users can enroll using:
- **Password only**
- **LDA (Local Device Authentication)** only - Biometric authentication (Face ID, Touch ID, etc.)
- **Both Password and LDA**

Once enrolled, users can log in using either LDA or password, depending on what has been set up.

### Step-Up Authentication Flow Logic

The SDK automatically determines which authentication method to use for step-up authentication based on:
1. **How the user logged in** (Password or LDA)
2. **What authentication methods are enrolled** for the app

| Login Method | Enrolled Methods | Step-Up Authentication Method | Notes |
|--------------|------------------|-------------------------------|-------|
| Password | Password only | **Password** | SDK triggers `getPassword` delegate with challengeMode 3 |
| LDA | LDA only | **LDA** | SDK handles biometric internally, no `getPassword` delegate call |
| Password | Both Password & LDA | **Password** | SDK triggers `getPassword` delegate with challengeMode 3 |
| LDA | Both Password & LDA | **LDA** (with Password fallback) | SDK attempts LDA first. If user cancels LDA, SDK directly triggers `getPassword` (no error) |

**Key Behaviors**:

- When user logs in with **Password** → Step-up uses **Password** (even if LDA is enrolled)
- When user logs in with **LDA** → Step-up uses **LDA** (with automatic Password fallback on cancellation)
- **LDA Cancellation Fallback**:
  - If **Password is enrolled**: SDK directly triggers `getPassword` delegate (no error, seamless fallback)
  - If **Password is NOT enrolled**: Error code 131 returned in `onUpdateNotification` delegate (user can retry LDA)

## 🏗️ Prerequisites

Before starting this codelab, ensure you've completed:

- **macOS** with Xcode 14.0+ installed
- **REL-ID MFA iOS Codelab** - Complete MFA implementation required
- **REL-ID Notifications iOS Codelab** - Notification retrieval and display
- Understanding of UIKit ViewControllers and Storyboards
- Experience with delegate patterns and closure-based callbacks
- Knowledge of REL-ID SDK authentication challenge modes
- Familiarity with biometric authentication and LDA concepts
- Basic understanding of security best practices for re-authentication flows
- Experience with UIKit modal presentation and navigation

## 📁 Step-Up Authentication Project Structure

```
relid-step-up-auth-notification/
├── 📱 iOS Step-Up Auth App
│   ├── relidcodelab.xcodeproj     # Xcode project
│   ├── relidcodelab.xcworkspace   # Workspace (with CocoaPods)
│   └── Podfile                    # CocoaPods dependencies
│
├── 📦 Step-Up Authentication Source Architecture
│   └── relidcodelab/
│       ├── Sources/               # Swift source files
│       │   ├── Uniken/            # 🛡️ REL-ID Integration Layer
│       │   │   ├── Services/      # SDK wrapper services
│       │   │   │   ├── RDNAService.swift           # SDK method wrappers
│       │   │   │   │                               # - getNotifications()
│       │   │   │   │                               # - updateNotification()
│       │   │   │   │                               # - setPassword()
│       │   │   │   └── RDNADelegateManager.swift   # Delegate callbacks
│       │   │   │                                   # - onGetPassword (challengeMode 3)
│       │   │   │                                   # - onGetNotifications
│       │   │   │                                   # - onUpdateNotification
│       │   │   ├── Utils/         # Helper utilities
│       │   │   │   └── ConnectionProfileParser.swift
│       │   │   └── CP/            # Configuration
│       │   │       └── agent_info.json
│       │   └── Tutorial/          # Tutorial implementation
│       │       ├── Screens/       # 🆕 Enhanced view controllers
│       │       │   ├── Notification/   # 🆕 Notification + Step-Up Auth
│       │       │   │   ├── GetNotificationsViewController.swift
│       │       │   │   │   # - Notification list with actions
│       │       │   │   │   # - Step-up auth trigger
│       │       │   │   │   # - Delegate preservation for mode 3
│       │       │   │   │   # - Action modal management
│       │       │   │   ├── StepUpPasswordViewController.swift   # 🆕
│       │       │   │   │   # - Password input modal
│       │       │   │   │   # - Attempts counter with color coding
│       │       │   │   │   # - Error display and animations
│       │       │   │   │   # - Keyboard handling
│       │       │   │   └── NotificationActionModalViewController.swift
│       │       │   │       # - Action selection modal
│       │       │   │       # - Loading states
│       │       │   ├── MFA/        # MFA view controllers
│       │       │   │   ├── DashboardViewController.swift
│       │       │   │   └── ...
│       │       │   └── Tutorial/   # Base tutorial screens
│       │       └── Navigation/     # Navigation coordinator
│       │           └── AppCoordinator.swift
│       ├── Storyboards/           # UI definitions
│       │   └── Main.storyboard    # 🆕 Complete UI with step-up modal
│       │       # - GetNotifications scene
│       │       # - StepUpPassword scene (modal)
│       │       # - NotificationAction scene (modal)
│       ├── Resources/             # Assets and configuration
│       │   ├── Assets.xcassets
│       │   └── Info.plist
│       ├── AppDelegate.swift      # App lifecycle
│       └── SceneDelegate.swift    # Scene management
│
├── Frameworks/                    # REL-ID SDK
│   └── RELID.xcframework          # Native iOS SDK
│
└── 📚 Documentation
    ├── README.md                  # This file
```

## 🚀 Quick Start

### Installation & Setup

```bash
# Navigate to the codelab folder
cd relid-step-up-auth-notification

# Ensure RELID.xcframework is present in project root
ls RELID.xcframework

# Install CocoaPods dependencies (if using CocoaPods)
cd relidcodelab
pod install
cd ..

# Open the workspace in Xcode
open relidcodelab.xcworkspace

# Or open the project directly
open relidcodelab.xcodeproj
```

### Configure RELID.xcframework

1. Ensure `RELID.xcframework` is in the `Frameworks/` directory
2. In Xcode:
   - Select the project in Project Navigator
   - Go to **General** tab
   - Under **Frameworks, Libraries, and Embedded Content**
   - Add `RELID.xcframework` if not present
   - Set to **Embed & Sign**

### Xcode Build & Run

1. Select a simulator or device from the scheme menu
2. Press **Cmd+R** to build and run
3. The app will launch on the selected device/simulator

### Verify Step-Up Authentication Features

Once the app launches, verify these step-up authentication capabilities:

**Basic Step-Up Authentication Flow (Password Login)**:

1. ✅ Complete MFA flow with password and successful login to dashboard
2. ✅ Navigate to "🔔 Get Notifications" from menu
3. ✅ `getNotifications()` called automatically on screen load
4. ✅ Notifications displayed with "View Actions" buttons
5. ✅ Tap "View Actions" to open action modal
6. ✅ Select action (e.g., "Approve") and tap Submit
7. ✅ SDK triggers `getPassword` delegate with `challengeMode = 3`
8. ✅ StepUpPasswordViewController displays with notification title, attempts counter
9. ✅ Enter incorrect password → error displays, password field clears, attempts decrease
10. ✅ Enter correct password → `onUpdateNotification` delegate with success
11. ✅ Success alert displayed → Navigate to dashboard

**Step-Up Authentication Flow (LDA Login)**:

12. ✅ Login with LDA (biometric) → Navigate to notifications screen
13. ✅ Tap action → SDK triggers LDA prompt (no `getPassword` delegate)
14. ✅ Complete LDA → `onUpdateNotification` with success
15. ✅ Cancel LDA (if both Password & LDA enrolled) → SDK falls back to password modal

**Error Handling**:

16. ✅ Critical status codes (110, 153) show alert before SDK logout
17. ✅ LDA cancellation triggers password fallback when both methods enrolled
18. ✅ Keyboard appears → modal scrolls, buttons remain visible
19. ✅ Password field clears when `getPassword` triggers again after error
20. ✅ Action modal remains visible behind step-up modal (proper hierarchy)

## 🎓 Learning Checkpoints

### Checkpoint 1: Step-Up Authentication - Notification Actions
- [ ] I understand how `getNotifications()` retrieves notifications from REL-ID server
- [ ] I can implement `updateNotification(uuid, action)` to process user actions
- [ ] I know when SDK triggers `getPassword` delegate with `challengeMode = 3` for step-up auth
- [ ] I can differentiate between LDA (biometric) and password step-up auth
- [ ] I understand the difference between initial authentication and step-up re-authentication
- [ ] I understand how login method (Password vs LDA) determines step-up authentication method
- [ ] I know the LDA cancellation fallback behavior (Password via `getPassword`)

### Checkpoint 2: Step-Up Authentication - Password Modal UI
- [ ] I can implement modal UIViewController with Storyboard
- [ ] I understand IBOutlet connections for UI elements
- [ ] I can display attempts counter with color-coding (UIView background color)
- [ ] I know how to show notification title/context in the modal
- [ ] I can implement loading states with UIActivityIndicatorView
- [ ] I understand modal presentation styles (.overFullScreen)
- [ ] I can create custom modal animations in viewDidAppear

### Checkpoint 3: Step-Up Authentication - Delegate Callback Preservation
- [ ] I can preserve existing delegate callbacks when setting screen-level handlers
- [ ] I understand how to chain handlers for different challenge modes
- [ ] I know how to handle `challengeMode = 3` in screen vs other modes globally
- [ ] I can implement closure-based callback preservation
- [ ] I understand proper cleanup in deinit or viewWillDisappear
- [ ] I understand why screen-level handler is better than global handler for challengeMode 3

### Checkpoint 4: Step-Up Authentication - Error Handling
- [ ] I can handle critical status codes (statusCode 110, 153) with alerts before logout
- [ ] I understand LDA cancellation (error code 131) and retry flow
- [ ] I know how to automatically clear password fields on retry
- [ ] I can display user-friendly error messages from SDK responses
- [ ] I understand when to show error vs when to trigger logout

### Checkpoint 5: Step-Up Authentication - Keyboard Management
- [ ] I can implement UIScrollView to prevent keyboard from hiding buttons
- [ ] I understand `keyboardDismissMode = .interactive` for touch handling
- [ ] I know how to resign first responder when dismissing modal
- [ ] I can set appropriate content insets for keyboard
- [ ] I understand how to limit modal height to accommodate keyboard

### Checkpoint 6: Step-Up Authentication - Modal Presentation Hierarchy
- [ ] I understand iOS modal presentation hierarchy rules
- [ ] I can present modals from the top-most view controller
- [ ] I know how to traverse the presentation hierarchy with `presentedViewController`
- [ ] I understand why presenting from base VC fails when modal is already presented
- [ ] I can keep action modal visible while presenting step-up modal on top

### Checkpoint 7: Production Step-Up Authentication
- [ ] I understand security best practices for step-up authentication
- [ ] I can implement comprehensive error handling for authentication failures
- [ ] I know how to optimize user experience with clear messaging
- [ ] I understand compliance and audit requirements for re-authentication flows
- [ ] I can debug step-up auth issues with delegate callback preservation

## 🔄 Step-Up Authentication User Flows

### Scenario 1: Standard Step-Up Authentication Flow (Password)
1. **User in GetNotificationsViewController** → Notifications loaded from server
2. **User taps "View Actions" button** → NotificationActionModalViewController presented
3. **Action modal displayed** → Radio button selection for action options
4. **User selects action and taps Submit** → `updateNotification(uuid, action)` called
5. **SDK requires step-up auth** → `getPassword` delegate triggered with `challengeMode = 3`
6. **Action modal stays visible** → Remains in background (not dismissed)
7. **StepUpPasswordViewController presented** → Password input with notification title, attempts counter
8. **User enters password** → `setPassword(password, 3)` called
9. **SDK verifies password** → `onUpdateNotification` delegate triggered with success
10. **Success alert displayed** → User sees confirmation message
11. **Both modals dismissed** → Step-up modal and action modal close
12. **Navigation to dashboard** → Alert "OK" button navigates to dashboard
13. **Notifications refreshed** → `loadNotifications()` called to refresh list

### Scenario 2: Step-Up Authentication with Wrong Password
1. **StepUpPasswordViewController displayed** → User sees password input with attempts counter
2. **User enters wrong password** → `setPassword(wrongPassword, 3)` called
3. **SDK verification fails** → `getPassword` delegate triggered again with error
4. **Error message displayed** → Error shown in dialog (red background)
5. **Password field cleared** → TextField text cleared automatically
6. **Attempts decremented** → Attempts counter updates (e.g., "2 attempts remaining")
7. **Color changes** → Green → Orange → Red based on attempts
8. **User retries** → Repeat steps 2-7 until correct password or attempts exhausted

### Scenario 3: Step-Up Authentication - Attempts Exhausted (Critical Error)
1. **User in StepUpPasswordViewController** → Final attempt remaining (red indicator)
2. **User enters wrong password** → Last attempt used
3. **SDK returns critical error** → `onUpdateNotification` delegate with statusCode 153
4. **Alert displayed BEFORE logout** → "Authentication Failed" alert with status message
5. **User acknowledges alert** → Tap "OK" button
6. **SDK triggers logout** → `onUserLoggedOff` delegate handled by RDNADelegateManager
7. **Navigation to home** → AppCoordinator navigates to login screen

### Scenario 4: Step-Up Authentication with LDA (Biometric)
1. **User logged in with LDA** → User previously authenticated using biometric
2. **User selects notification action** → `updateNotification(uuid, action)` called
3. **SDK triggers LDA prompt** → Biometric authentication prompt (Face ID, Touch ID)
4. **User authenticates with biometric** → SDK verifies internally
5. **Success** → `onUpdateNotification` delegate with success, navigate to dashboard

### Scenario 4a: Step-Up Authentication - LDA Cancelled with Password Fallback (Both Enrolled)
1. **User logged in with LDA** → User previously authenticated using biometric (both Password & LDA enrolled)
2. **User selects notification action** → `updateNotification(uuid, action)` called
3. **SDK triggers LDA prompt** → Biometric authentication prompt displayed
4. **User cancels LDA** → User dismisses biometric prompt
5. **SDK falls back to password** → SDK directly triggers `getPassword` delegate with `challengeMode = 3` (no error)
6. **StepUpPasswordViewController presents** → Password input shown as fallback
7. **User enters password** → `setPassword(password, 3)` called
8. **Success** → `onUpdateNotification` delegate with success, navigate to dashboard

### Scenario 4b: Step-Up Authentication - LDA Cancelled without Password Fallback (LDA Only)
1. **User logged in with LDA** → User previously authenticated using biometric (LDA only enrolled, no Password)
2. **User selects notification action** → `updateNotification(uuid, action)` called
3. **SDK triggers LDA prompt** → Biometric authentication prompt displayed
4. **User cancels LDA** → User dismisses biometric prompt
5. **SDK returns error** → `onUpdateNotification` delegate with error code 131
6. **Error alert displayed** → "Authentication Cancelled" alert shown
7. **User can retry** → Action modal remains open, user can tap action again to retry LDA

### Scenario 5: Step-Up Authentication - Password Expired During Action
1. **User in StepUpPasswordViewController** → Password input displayed
2. **User enters password** → `setPassword(password, 3)` called
3. **SDK detects expired password** → `onUpdateNotification` with statusCode 110
4. **Alert displayed BEFORE logout** → "Authentication Failed - Password Expired" alert
5. **User acknowledges alert** → Tap "OK" button
6. **SDK triggers logout** → `onUserLoggedOff` delegate, navigation to home

**Important Notes - Step-Up Authentication Callback Chain**:

- **challengeMode = 3**: Indicates `RDNA_OP_AUTHORIZE_NOTIFICATION` - password required for notification action
- **Authentication Method Selection**: SDK automatically chooses password or LDA based on login method and enrolled credentials
- **LDA Fallback**: When user logs in with LDA and cancels biometric, SDK automatically falls back to password via `getPassword`
- **Delegate Preservation**: Screen-level handler for mode 3, global handler for other modes
- **Error Codes**:
  - `statusCode 100`: Success - action completed
  - `statusCode 110`: Password expired - show alert BEFORE SDK logout
  - `statusCode 153`: Attempts exhausted - show alert BEFORE SDK logout
  - `error code 131`: LDA cancelled and Password NOT enrolled - Allow user to retry LDA
- **Auto-Clear Password**: When `getPassword` triggers again after error, password field clears automatically
- **Keyboard Handling**: UIScrollView ensures buttons remain visible when keyboard appears
- **Modal Hierarchy**: Step-up modal presents from action modal (top-most VC), not from base VC

## 🏗️ Architecture Deep Dive: Why Screen-Level Handler for ChallengeMode 3?

### Design Decision: Screen-Level vs Global Handler

The implementation handles `getPassword` with `challengeMode = 3` at the **screen level** (GetNotificationsViewController) rather than globally. This is a deliberate architectural choice with significant benefits:

#### ✅ Screen-Level Handler Approach (Current Implementation)

```swift
// GetNotificationsViewController.swift
private var originalGetPasswordHandler: ((String, RDNAChallengeOpMode, Int, RDNAChallengeResponse, RDNAError) -> Void)?

override func viewDidLoad() {
    super.viewDidLoad()

    // Preserve original handler
    originalGetPasswordHandler = RDNADelegateManager.shared.onGetPassword

    // Set screen-level handler
    RDNADelegateManager.shared.onGetPassword = { [weak self] userID, challengeMode, attemptsLeft, response, error in
        self?.handleGetPasswordStepUp(userID: userID, challengeMode: challengeMode,
                                      attemptsLeft: attemptsLeft, response: response, error: error)
    }
}

private func handleGetPasswordStepUp(...) {
    // Only handle challengeMode 3 (step-up auth)
    guard challengeMode.rawValue == 3 else {
        originalGetPasswordHandler?(userID, challengeMode, attemptsLeft, response, error)
        return
    }

    // Screen has direct access to notification context
    showStepUpModal()
}

deinit {
    // Restore original handler
    RDNADelegateManager.shared.onGetPassword = originalGetPasswordHandler
}
```

**Advantages**:
1. **Context Access**: Direct access to notification data (title, message, action) already loaded in screen
2. **Modal Management**: Easy to manage modal stack (action modal stays → step-up modal on top)
3. **State Locality**: All step-up auth state lives where it's used, no complex state management
4. **UI Flow**: Modal overlay maintains screen context, better UX
5. **Lifecycle Management**: Handler active only when screen is presented, automatic cleanup
6. **Delegate Preservation**: Chains with global handler, doesn't break other challenge modes
7. **Presentation Hierarchy**: Can present from top-most VC (action modal) correctly

#### ❌ Global Handler Approach (Alternative - Not Recommended)

```swift
// RDNADelegateManager.swift
func getPassword(_ userID: String, _ challengeMode: RDNAChallengeOpMode, ...) {
    if challengeMode.rawValue == 3 {
        // Problems:
        // - Notification context not available here
        // - Need complex state management to pass data
        // - Navigation to new screen breaks UX
        // - Hard to maintain modal hierarchy
        AppCoordinator.shared.showStepUpAuth(???)
    }
}
```

**Disadvantages**:
1. **No Context Access**: Notification data not available in global delegate manager
2. **Complex State Management**: Need singleton or notification pattern to pass data
3. **Navigation Overhead**: Navigate to new screen instead of modal overlay
4. **Poor UX**: User loses context of which notification they're acting on
5. **Tight Coupling**: Hard to reuse pattern for other step-up auth scenarios
6. **Maintenance Burden**: Flow scattered across multiple files
7. **Presentation Issues**: Can't easily present from correct VC in hierarchy

### Architecture Comparison Table

| Aspect | Screen-Level Handler (✅ Current) | Global Handler (❌ Alternative) |
|--------|-----------------------------------|--------------------------------|
| **Context Access** | Direct access to notification data | Need state management layer |
| **UI Pattern** | Modal overlay on same screen | Navigate to new screen |
| **Modal Management** | Simple (action modal → step-up on top) | Complex (cross-screen modals) |
| **Code Locality** | All related code in one place | Scattered across multiple files |
| **Maintenance** | Easy to understand and modify | Hard to trace flow |
| **Cleanup** | Automatic in deinit | Manual cleanup needed |
| **Reusability** | Pattern reusable for other screens | Tightly coupled to specific flow |
| **State Management** | Local properties, no singletons | Need global state management |
| **Presentation** | Can present from top-most VC | Hard to get correct presenter |

### Key Takeaway

**Screen-level handlers are the recommended pattern when:**
- Handler needs access to screen-specific context/data
- UI pattern uses modal overlays rather than navigation
- State is specific to the screen and doesn't need global access
- Handler should only be active when screen is presented
- Need to present modals from other modals (hierarchy management)

**Global handlers are appropriate when:**
- Handler needs to work across all screens
- Navigation to dedicated screen is the desired UX
- State needs to be shared globally
- Handler should always be active regardless of current screen

For step-up authentication with notifications, the screen-level approach is superior because it maintains context, simplifies state management, provides better UX, and handles modal presentation hierarchy correctly.

## 📚 Advanced Resources

- **REL-ID Step-Up Authentication Documentation**: [Step-Up Authentication Guide](https://developer.uniken.com/docs/stepup-authentication-for-actions)
- **REL-ID Notifications API**: [Notifications API Guide](https://developer.uniken.com/docs/notification-management)
- **REL-ID Challenge Modes**: [Understanding Challenge Modes](https://developer.uniken.com/docs/challenge-modes)
- **Apple UIKit Documentation**: [UIKit Framework](https://developer.apple.com/documentation/uikit)
- **Apple View Controller Programming**: [View Controller Guide](https://developer.apple.com/library/archive/featuredarticles/ViewControllerPGforiPhoneOS/index.html)

## 💡 Pro Tips

### Step-Up Authentication Implementation Best Practices
1. **Preserve delegate callbacks** - Chain handlers using closure preservation pattern
2. **Keep action modal visible** - Don't dismiss action modal when showing step-up modal
3. **Clear password on error** - Reset text field when error message changes
4. **Handle keyboard overlap** - Use UIScrollView with `keyboardDismissMode = .interactive`
5. **Show critical alerts** - Display alert BEFORE SDK triggers logout (110, 153)
6. **Handle LDA cancellation** - Allow retry when user cancels biometric (131)
7. **Use weak self** - Prevent retain cycles in closures
8. **Display notification context** - Show notification title in password modal
9. **Color-code attempts** - Visual feedback for remaining attempts (green→orange→red)
10. **Disable during submission** - Prevent double-submit with `isSubmitting` flag

### UIKit & Storyboard Best Practices
11. **Auto-load notifications** - Call `getNotifications()` in viewDidLoad
12. **Use IBOutlet connections** - Connect UI elements to properties in Storyboard
13. **Implement IBActions** - Connect button taps to handler methods
14. **Custom modal animations** - Animate in viewDidAppear for smooth transitions
15. **Proper modal presentation** - Use `.overFullScreen` for overlay modals
16. **Test with various actions** - Ensure step-up auth works with different notification actions
17. **Auto-focus password field** - Call `becomeFirstResponder()` on text field
18. **Test LDA and password** - Verify both authentication methods work
19. **Validate action selection** - Ensure action is selected before submission
20. **Refresh notifications** - Reload notifications after successful action

### Security & Compliance
21. **Enforce step-up auth** - Never bypass step-up authentication requirements
22. **Secure password handling** - Never log or expose passwords
23. **Audit notification actions** - Log notification actions for security monitoring
24. **Handle session timeouts** - Ensure step-up auth respects session timeouts
25. **Test security scenarios** - Verify step-up auth under various attack scenarios
26. **Clear sensitive data** - Clear password field in deinit and on error
27. **Respect attempts limits** - Honor server-configured attempt limits
28. **Handle LDA fallback** - Implement password fallback when user cancels biometric (both enrolled)
29. **Test all enrollment scenarios** - Verify password-only, LDA-only, and both enrolled scenarios
30. **Respect user login method** - Step-up auth should match how user logged in (password or LDA)

### iOS-Specific Tips
31. **Present from top VC** - Use `while let presented = topVC.presentedViewController` to find top-most VC
32. **Prevent double dismiss** - Use `isDismissing` flag to guard against multiple dismiss calls
33. **Reset loading states** - Always reset `actionLoading` and `actionModal.isActionLoading` on cancel
34. **Handle modal transitions** - Wait for modal animations to complete before presenting another
35. **Debug with print statements** - Add logging to understand presentation hierarchy and callback flow

## 🔗 Key Implementation Files

### RDNAService.swift - Notification APIs

```swift
import Foundation
import RELID

class RDNAService {
    static let shared = RDNAService()
    private let rdna = RDNA.sharedInstance()

    /// Get notifications from server
    func getNotifications(_ recordCount: Int16, startIndex: Int16) -> RDNAError {
        let params = RDNANotificationData()
        params.recordCount = UInt16(recordCount)
        params.startIndex = UInt16(startIndex)
        return rdna.getNotifications(params)
    }

    /// Update notification with action
    func updateNotification(_ uuid: String, response: String) -> RDNAError {
        return rdna.updateNotification(uuid, response: response)
    }

    /// Set password with challenge mode
    func setPassword(_ password: String, challengeMode: RDNAChallengeOpMode) -> RDNAError {
        return rdna.setPassword(password, challengeMode: challengeMode)
    }
}
```

### GetNotificationsViewController.swift - Delegate Preservation Pattern

```swift
import UIKit
import RELID

class GetNotificationsViewController: UIViewController {

    // Preserve original delegate handler
    private var originalGetPasswordHandler: ((String, RDNAChallengeOpMode, Int, RDNAChallengeResponse, RDNAError) -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()

        // Save original handler
        originalGetPasswordHandler = RDNADelegateManager.shared.onGetPassword

        // Set screen-level handler with preservation
        RDNADelegateManager.shared.onGetPassword = { [weak self] userID, challengeMode, attemptsLeft, response, error in
            self?.handleGetPasswordStepUp(userID: userID, challengeMode: challengeMode,
                                          attemptsLeft: attemptsLeft, response: response, error: error)
        }
    }

    /// Handle getPassword with callback preservation
    private func handleGetPasswordStepUp(userID: String, challengeMode: RDNAChallengeOpMode,
                                        attemptsLeft: Int, response: RDNAChallengeResponse, error: RDNAError) {
        // Only handle challengeMode 3 (step-up auth)
        guard challengeMode.rawValue == 3 else {
            // Call original handler for other modes
            originalGetPasswordHandler?(userID, challengeMode, attemptsLeft, response, error)
            return
        }

        // Update step-up state
        stepUpAttemptsLeft = attemptsLeft
        stepUpSubmitting = false

        // Check for errors
        let statusCode = response.status.statusCode.rawValue
        if statusCode != 100 {
            stepUpErrorMessage = response.status.message
        } else {
            stepUpErrorMessage = nil
        }

        // Show step-up password modal (action modal remains visible behind)
        // Wait briefly for action modal animation to complete
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            guard let self = self else { return }

            if !self.showStepUpAuth {
                self.showStepUpAuth = true
                self.showStepUpModal()
            } else {
                self.updateStepUpModalState()
            }
        }
    }

    deinit {
        // Restore original handler
        RDNADelegateManager.shared.onGetPassword = originalGetPasswordHandler
    }
}
```

### GetNotificationsViewController.swift - Error Handling

```swift
/// Handle update notification response
private func handleUpdateNotificationReceived(notificationUUID: String, response: RDNAChallengeResponse, error: RDNAError) {
    actionLoading = false
    stepUpSubmitting = false

    // Check for LDA cancelled (error code 131)
    if error.longErrorCode == 131 {
        showStepUpAuth = false
        showAlert(title: "Authentication Cancelled",
                 message: "Local device authentication was cancelled. Please try again.")
        return
    }

    let statusCode = response.status.statusCode.rawValue
    let statusMessage = response.status.message

    if statusCode == 0 || statusCode == 100 {
        // Success
        dismissStepUpModal()
        dismissActionModal()
        loadNotifications()

        // Show alert after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            self.showAlert(title: "Success", message: statusMessage ?? "Action completed successfully") {
                AppCoordinator.shared.showDashboard()
            }
        }
    } else if statusCode == 110 || statusCode == 153 {
        // Critical errors - show alert BEFORE SDK logout
        dismissStepUpModal()
        dismissActionModal()
        showAlert(title: "Authentication Failed",
                 message: statusMessage ?? "Authentication failed")
    } else {
        // Other errors
        showAlert(title: "Update Failed",
                 message: statusMessage ?? "Failed to update notification")
    }
}
```

### StepUpPasswordViewController.swift - Auto-Clear Password & Keyboard

```swift
import UIKit

class StepUpPasswordViewController: UIViewController {

    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var scrollView: UIScrollView!

    var errorMessage: String? = nil {
        didSet {
            updateUIState()
        }
    }

    private var isDismissing: Bool = false

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()

        // Auto-focus password field
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.passwordTextField.becomeFirstResponder()
        }
    }

    private func setupUI() {
        // Scroll view for keyboard handling
        scrollView.keyboardDismissMode = .interactive

        // Configure text field
        passwordTextField.isSecureTextEntry = true
        passwordTextField.autocapitalizationType = .none
        passwordTextField.autocorrectionType = .no
        passwordTextField.returnKeyType = .done
        passwordTextField.delegate = self
    }

    private func updateUIState() {
        // Clear password field when error changes
        if errorMessage != nil {
            passwordTextField.text = ""
        }

        // Update error display, attempts counter, etc.
        // ...
    }

    /// Dismiss modal with animation
    func dismiss() {
        // Prevent double dismissal
        guard !isDismissing else {
            print("StepUpPasswordViewController - Already dismissing, ignoring")
            return
        }

        isDismissing = true
        passwordTextField.resignFirstResponder()

        UIView.animate(withDuration: 0.2, animations: {
            self.modalContainer.alpha = 0
            self.overlayView.alpha = 0
        }) { _ in
            self.dismiss(animated: false) {
                self.onCancel?()
            }
        }
    }
}
```

### StepUpPasswordViewController.swift - Modal Presentation from Top VC

```swift
// GetNotificationsViewController.swift
private func showStepUpModal() {
    guard let modal = storyboard.instantiateViewController(
        withIdentifier: "StepUpPasswordViewController"
    ) as? StepUpPasswordViewController else { return }

    // Configure modal
    modal.notificationTitle = selectedNotification?.subject ?? ""
    modal.attemptsLeft = stepUpAttemptsLeft
    modal.errorMessage = stepUpErrorMessage

    // Set closures
    modal.onSubmitPassword = { [weak self] password in
        self?.handleStepUpPasswordSubmit(password: password)
    }

    modal.onCancel = { [weak self] in
        self?.handleStepUpCancel()
    }

    // Present from the top-most view controller in the hierarchy
    // This ensures proper modal stacking (action modal → step-up modal)
    var topVC: UIViewController = self
    while let presented = topVC.presentedViewController {
        topVC = presented
    }

    print("Presenting step-up modal from: \(type(of: topVC))")
    modal.modalPresentationStyle = .overFullScreen
    modal.modalTransitionStyle = .crossDissolve

    stepUpModal = modal
    topVC.present(modal, animated: false)
}
```

### GetNotificationsViewController.swift - Cancel Handler with State Reset

```swift
/// Handle step-up modal cancellation
private func handleStepUpCancel() {
    print("GetNotificationsViewController - Step-up auth cancelled")

    // Reset action modal loading state so user can try again
    actionLoading = false
    actionModal?.isActionLoading = false

    dismissStepUpModal()
}

/// Dismiss step-up modal
private func dismissStepUpModal() {
    guard showStepUpAuth, let modal = stepUpModal else { return }

    showStepUpAuth = false
    stepUpErrorMessage = nil

    modal.dismiss()
    stepUpModal = nil
}
```

---

## 🐛 Troubleshooting

### Issue: StepUpPasswordViewController not instantiating from Storyboard

**Symptom**: Crash with "Failed to load StepUpPasswordViewController from Storyboard"

**Solution**:
1. Open Main.storyboard in Xcode
2. Find the StepUpPasswordViewController scene
3. In Identity Inspector:
   - Custom Class: `StepUpPasswordViewController`
   - Module: `relidcodelab`
   - Storyboard ID: `StepUpPasswordViewController`
4. Ensure the file is added to the Xcode target:
   - Select file in Project Navigator
   - File Inspector → Target Membership
   - Check `relidcodelab` target

### Issue: IBOutlets are nil when accessing in code

**Symptom**: Crash with "Fatal error: Unexpectedly found nil while implicitly unwrapping an Optional value"

**Solution**:
1. Check IBOutlet connections in Storyboard
2. Ensure outlets are connected by right-clicking on View Controller
3. Only access IBOutlets after `viewDidLoad()` is called
4. Add guards when accessing outlets that might not be loaded yet

### Issue: Step-up modal not appearing after action button tap

**Symptom**: `viewDidLoad` called but `viewDidAppear` never called

**Solutions**:
1. **Check presentation timing**: Add delay after action modal animation
2. **Verify presentation hierarchy**: Present from top-most VC, not base VC
3. **Check modal already presenting**: Don't present if modal already showing
4. **Verify Storyboard ID**: Must match the identifier used in `instantiateViewController`

### Issue: Action modal buttons not clickable after canceling step-up

**Symptom**: Buttons don't respond to taps after dismissing step-up modal

**Solutions**:
1. **Don't dismiss action modal**: Keep it visible when showing step-up modal
2. **Reset loading state**: Set `actionLoading = false` and `actionModal.isActionLoading = false` on cancel
3. **Check view hierarchy**: Ensure no invisible views blocking touches

### Issue: "Step-up auth cancelled" logged twice

**Symptom**: Duplicate log messages when canceling

**Solution**: Add `isDismissing` flag to prevent double dismiss:
```swift
private var isDismissing: Bool = false

func dismiss() {
    guard !isDismissing else { return }
    isDismissing = true
    // ... rest of dismiss code
}
```

### Issue: Password field not clearing after error

**Symptom**: Password remains after incorrect entry

**Solution**: Update `errorMessage` property, not just the label:
```swift
var errorMessage: String? = nil {
    didSet {
        if isViewLoaded {
            updateUIState()
        }
    }
}

private func updateUIState() {
    if errorMessage != nil {
        passwordTextField.text = ""  // Clear field
    }
}
```

---

**🔐 Congratulations! You've mastered Step-Up Authentication with REL-ID SDK on iOS!**

*You're now equipped to implement secure step-up authentication flows with:*

- **Notification Action Security**: Re-authentication for sensitive notification actions
- **Password and LDA Support**: Both password and biometric authentication methods
- **Delegate Preservation**: Proper callback chaining for different challenge modes
- **Error Handling**: Critical error alerts before SDK logout
- **User Experience**: Auto-clear password fields, keyboard management, attempts counter
- **Modal Hierarchy**: Proper iOS presentation from top-most view controller
- **UIKit Best Practices**: Storyboards, IBOutlets, custom animations, and proper cleanup

*Use this knowledge to create secure, user-friendly step-up authentication experiences that protect sensitive operations while maintaining excellent usability on iOS!*
