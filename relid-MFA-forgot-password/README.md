# REL-ID iOS Codelab: Forgot Password Management

[![Swift](https://img.shields.io/badge/Swift-5.0+-orange.svg)](https://swift.org/)
[![iOS](https://img.shields.io/badge/iOS-13.0+-blue.svg)](https://developer.apple.com/ios/)
[![REL-ID SDK](https://img.shields.io/badge/REL--ID%20SDK-v25.06.03-green.svg)](https://developer.uniken.com/)
[![UIKit](https://img.shields.io/badge/UIKit-Storyboards-purple.svg)]()
[![Forgot Password](https://img.shields.io/badge/Forgot%20Password-Enabled-orange.svg)]()
[![Verification Challenge](https://img.shields.io/badge/Verification%20Challenge-OTP%2FEmail-purple.svg)]()

> **Codelab Advanced:** Master Forgot Password workflows with REL-ID SDK verification challenges

This folder contains the source code for the solution demonstrating [REL-ID Forgot Password Management](https://codelab.uniken.com/codelabs/ios-forgot-password-flow/index.html?index=..%2F..index#9) using secure verification challenge-based password reset flows.

## 🔐 What You'll Learn

In this advanced forgot password codelab, you'll master production-ready password reset patterns:

- ✅ **Forgot Password API Integration**: `forgotPassword()` API implementation with verification challenges
- ✅ **Conditional UI Display**: Show "Forgot Password?" button only when `challengeMode = .CHALLENGE_OP_VERIFY`
- ✅ **Verification Challenge Flow**: Handle `onGetActivationCode` callbacks for OTP/email verification
- ✅ **Dynamic Password Reset**: Navigate through `onGetUserConsentForLDA` or `onGetPassword` callbacks post-verification
- ✅ **Automatic Login**: Seamless `onUserLoggedIn` callback handling after successful password reset
- ✅ **Configuration-Driven**: Respect server-side forgot password feature enablement
- ✅ **Event-Driven Architecture**: Handle complete forgot password event chain with closures

## 🎯 Learning Objectives

By completing this Forgot Password Management codelab, you'll be able to:

1. **Implement forgot password workflows** with secure verification challenge integration
2. **Handle conditional forgot password display** based on challenge mode and server configuration
3. **Build complete password reset flows** from verification to automatic login
4. **Create seamless user experiences** with loading states and error handling
5. **Design event-driven password reset** with proper SDK callback chain management
6. **Integrate forgot password functionality** with existing MFA authentication workflows
7. **Debug forgot password flows** and troubleshoot verification-related issues

## 🏗️ Prerequisites

Before starting this codelab, ensure you've completed:

- **[REL-ID MFA Codelab](https://codelab.uniken.com/codelabs/ios-mfa-activation-login-flow/index.html?index=..%2F..index#0)** - Complete MFA implementation required
- **Xcode 14.0+** installed on your Mac
- **iOS Deployment Target** 13.0 or higher
- Understanding of password verification flows and challenge modes
- Experience with UIKit, Storyboards, and UIViewController lifecycle
- Knowledge of REL-ID SDK event-driven architecture patterns
- Familiarity with activation code and OTP verification workflows
- Basic understanding of authentication state management
- **CocoaPods** installed for dependency management

## 📁 Forgot Password Management Project Structure

```
relid-MFA-forgot-password/
├── 📱 iOS MFA + Forgot Password App
│   ├── relidcodelab.xcodeproj      # Xcode project file
│   ├── relidcodelab.xcworkspace    # Xcode workspace (CocoaPods)
│   ├── Podfile                     # CocoaPods dependencies
│   ├── RELID.xcframework           # REL-ID SDK framework
│   └── relidcodelab/               # Main app folder
│
├── 📦 Forgot Password Source Architecture
│   └── relidcodelab/Sources/
│       ├── Tutorial/               # Enhanced MFA + Forgot Password flow
│       │   ├── Navigation/         # Enhanced navigation with forgot password support
│       │   │   └── AppCoordinator.swift     # Event-driven navigation coordinator
│       │   ├── Screens/            # Enhanced screens with forgot password
│       │   │   ├── Components/     # Reusable UI components
│       │   │   │   └── PaddedLabel.swift    # Custom label helper
│       │   │   ├── MFA/            # 🔐 MFA screens + Forgot Password
│       │   │   │   ├── VerifyPasswordViewController.swift  # 🆕 Password verification with forgot password button
│       │   │   │   ├── SetPasswordViewController.swift     # Password creation for reset flow
│       │   │   │   ├── ActivationCodeViewController.swift  # OTP verification for forgot password
│       │   │   │   ├── UserLDAConsentViewController.swift  # LDA consent post password reset
│       │   │   │   ├── CheckUserViewController.swift       # Enhanced user validation
│       │   │   │   ├── DashboardViewController.swift       # Enhanced dashboard
│       │   │   │   ├── VerifyAuthViewController.swift      # Additional device activation
│       │   │   │   └── MenuViewController.swift            # Drawer menu
│       │   │   ├── Notification/   # Notification Management System
│       │   │   │   ├── GetNotificationsViewController.swift # Server notification management
│       │   │   │   └── NotificationActionModalViewController.swift
│       │   │   ├── TutorialHomeViewController.swift        # Entry point
│       │   │   ├── TutorialSuccessViewController.swift     # Success screen
│       │   │   ├── TutorialErrorViewController.swift       # Error screen
│       │   │   └── SecurityExitViewController.swift        # MTD exit screen
│       │   └── Utils/              # Helper utilities
│       │       └── UIExtensions.swift                      # UI helper extensions
│       └── Uniken/                 # 🛡️ Enhanced REL-ID Integration
│           ├── Services/           # 🆕 Enhanced SDK service layer
│           │   ├── RDNAService.swift                # Added forgot password API
│           │   │                                    # - forgotPassword(userName:)
│           │   │                                    # - setPassword(_:challengeMode:)
│           │   │                                    # - setActivationCode(_:)
│           │   │                                    # - setUserConsentForLDA(...)
│           │   └── RDNADelegateManager.swift        # Complete callback management
│           │                                        # - onGetActivationCode closure
│           │                                        # - onGetPassword closure
│           │                                        # - onGetUserConsentForLDA closure
│           │                                        # - onUserLoggedIn closure
│           ├── Utils/              # Helper utilities
│           │   ├── ConnectionProfileParser.swift    # Profile configuration
│           │   ├── ProgressHelper.swift             # Init progress messages
│           │   ├── PasswordPolicyHelper.swift       # Password validation
│           │   └── UIColor+Extensions.swift         # Color utilities
│           ├── CP/                 # Connection Profile
│           │   └── agent_info.json                  # Server configuration
│           ├── MTD/                # Mobile Threat Detection
│           │   ├── MTDThreatManager.swift            # Threat handling
│           │   └── ThreatDetectionViewController.swift
│           └── Session/            # Session Management
│               ├── SessionManager.swift              # Session state tracking
│               ├── SessionAlertViewController.swift  # Session timeout alerts
│               └── SessionAlert.storyboard           # Alert UI
│
└── 📚 Storyboards & Resources
    ├── Base.lproj/
    │   ├── Main.storyboard         # All screen UI definitions
    │   └── LaunchScreen.storyboard
    ├── Assets.xcassets             # App icons and images
    └── Info.plist                  # App configuration
```

## 🚀 Quick Start

### Installation & Setup

```bash
# Navigate to the codelab folder
cd relid-MFA-forgot-password

# Ensure RELID.xcframework is present in project root
ls RELID.xcframework

# Install CocoaPods dependencies
pod install

# Open the workspace (NOT the .xcodeproj!)
open relidcodelab.xcworkspace
```

### Build & Run

1. **Open Xcode**: Open `relidcodelab.xcworkspace`
2. **Select Simulator**: Choose iPhone simulator (iOS 13.0+)
3. **Build**: Product → Build (⌘B)
4. **Run**: Product → Run (⌘R)

### Verify Forgot Password Features

Once the app launches, verify these forgot password capabilities:

1. ✅ Complete MFA flow available (prerequisite from previous codelab)
2. ✅ VerifyPasswordViewController displays "Forgot Password?" button when `challengeMode = .CHALLENGE_OP_VERIFY`
3. ✅ `forgotPassword()` API integration with proper error handling
4. ✅ Verification challenge flow with `onGetActivationCode` callback handling
5. ✅ Dynamic post-verification flow (`onGetUserConsentForLDA` or `onGetPassword`)
6. ✅ Automatic login via `onUserLoggedIn` callback after successful password reset

## 🎓 Learning Checkpoints

### Checkpoint 1: Forgot Password API Integration
- [ ] I understand when "Forgot Password?" button should be displayed (`challengeMode = .CHALLENGE_OP_VERIFY`)
- [ ] I can implement `forgotPassword()` API with proper RDNAError handling
- [ ] I know how to check `ENABLE_FORGOT_PASSWORD` configuration from challenge info
- [ ] I can handle loading states and error scenarios during forgot password initiation
- [ ] I understand the security implications of forgot password workflows

### Checkpoint 2: Verification Challenge Flow
- [ ] I can handle `onGetActivationCode` callbacks triggered after `forgotPassword()` call
- [ ] I understand OTP/email verification challenge implementation
- [ ] I can implement ActivationCodeViewController for forgot password verification
- [ ] I know how to handle verification attempts and retry logic
- [ ] I can debug verification challenge flow issues

### Checkpoint 3: Dynamic Post-Verification Flow
- [ ] I understand the dual path after verification: `onGetUserConsentForLDA` OR `onGetPassword`
- [ ] I can handle LDA consent flow when biometric setup is required
- [ ] I can implement password reset flow when direct password change is needed
- [ ] I know how to preserve existing callback handlers while adding forgot password flow
- [ ] I can manage state transitions between different post-verification scenarios

### Checkpoint 4: Complete Event Chain Management
- [ ] I can implement the complete forgot password callback chain:
  - `forgotPassword()` → `onGetActivationCode` → verification → `onGetUserConsentForLDA`/`onGetPassword` → `onUserLoggedIn`
- [ ] I understand callback closure preservation patterns for multiple flow support
- [ ] I can debug complex callback chain issues and identify failure points
- [ ] I know how to handle edge cases and error recovery in multi-step flows
- [ ] I can test forgot password flow with various server configurations

### Checkpoint 5: Production Forgot Password Management
- [ ] I understand security best practices for forgot password implementations
- [ ] I can implement comprehensive error handling for verification and reset failures
- [ ] I know how to optimize user experience with clear status messaging and guidance
- [ ] I can handle production deployment considerations for forgot password features
- [ ] I understand compliance and audit requirements for password reset workflows

## 🔄 Forgot Password User Flow

### Scenario 1: Standard Forgot Password Flow with LDA Setup
1. **User enters VerifyPasswordViewController** → `challengeMode = .CHALLENGE_OP_VERIFY` (password verification)
2. **"Forgot Password?" button displayed** → `ENABLE_FORGOT_PASSWORD = true` configuration active
3. **User taps "Forgot Password?"** → `forgotPassword(userId)` API called
4. **Verification challenge initiated** → SDK triggers `onGetActivationCode` callback
5. **User receives OTP/Email** → Navigation to ActivationCodeViewController
6. **User enters verification code** → `setActivationCode()` API called
7. **LDA consent required** → SDK triggers `onGetUserConsentForLDA` callback
8. **User approves biometric setup** → Navigation to UserLDAConsentViewController
9. **LDA setup completed** → `setUserConsentForLDA()` API called
10. **Automatic login** → SDK triggers `onUserLoggedIn` callback
11. **User reaches dashboard** → Forgot password flow completed successfully

### Scenario 2: Direct Password Reset Flow
1. **User enters VerifyPasswordViewController** → `challengeMode = .CHALLENGE_OP_VERIFY` (password verification)
2. **"Forgot Password?" button displayed** → `ENABLE_FORGOT_PASSWORD = true` configuration active
3. **User taps "Forgot Password?"** → `forgotPassword(userId)` API called
4. **Verification challenge initiated** → SDK triggers `onGetActivationCode` callback
5. **User receives OTP/Email** → Navigation to ActivationCodeViewController
6. **User enters verification code** → `setActivationCode()` API called
7. **Password reset required** → SDK triggers `onGetPassword` callback with `challengeMode = .CHALLENGE_OP_SET`
8. **User creates new password** → Navigation to SetPasswordViewController
9. **Password policy validation** → User enters password meeting policy requirements
10. **New password set** → `setPassword()` API called
11. **Automatic login** → SDK triggers `onUserLoggedIn` callback
12. **User reaches dashboard** → Forgot password flow completed successfully

### Scenario 3: Forgot Password Feature Disabled
1. **User enters VerifyPasswordViewController** → `challengeMode = .CHALLENGE_OP_VERIFY` (password verification)
2. **"Forgot Password?" button NOT displayed** → `ENABLE_FORGOT_PASSWORD = false` or not configured
3. **User must use regular password** → Standard password verification flow
4. **Alternative support channels** → User contacts support for password reset assistance

### Scenario 4: Forgot Password Error Handling
1. **User taps "Forgot Password?"** → `forgotPassword(userId)` API called
2. **Feature not supported error** → Error code `.ERR_FEATURE_OR_OPERATION_NOT_SUPPORTED` returned from server
3. **Error displayed to user** → "Forgot password feature is not available"
4. **Fallback to standard flow** → User must use regular password verification
5. **Support guidance provided** → Clear messaging about alternative options

## 📚 Advanced Resources

- **REL-ID Forgot Password Documentation**: [Forgot Password API Guide](https://developer.uniken.com/docs/forgot-password)
- **REL-ID Challenge Modes**: [Understanding Challenge Modes](https://developer.uniken.com/docs/challenge-modes)
- **Apple UIKit Documentation**: [UIViewController Guide](https://developer.apple.com/documentation/uikit/uiviewcontroller)
- **Swift Closures**: [Understanding Closures](https://docs.swift.org/swift-book/LanguageGuide/Closures.html)

## 💡 Pro Tips

### Forgot Password Implementation Best Practices
1. **Check configuration dynamically** - Always verify `ENABLE_FORGOT_PASSWORD` from server configuration
2. **Handle challengeMode correctly** - Only show forgot password when `challengeMode = .CHALLENGE_OP_VERIFY`
3. **Provide clear user feedback** - Display loading states and error messages during verification
4. **Implement proper error handling** - Handle `.ERR_FEATURE_OR_OPERATION_NOT_SUPPORTED` gracefully
5. **Test verification challenges thoroughly** - Ensure OTP/email delivery and validation works correctly
6. **Design for both flow paths** - Support both LDA consent and direct password reset scenarios
7. **Preserve existing callback handlers** - Use closure preservation patterns for multiple flow support
8. **Optimize user experience** - Minimize steps and provide clear guidance throughout the flow
9. **Secure sensitive operations** - Never log or expose user credentials or verification codes
10. **Test edge cases** - Network failures, invalid codes, expired sessions, server errors

### Integration & Development
11. **Preserve existing MFA flows** - Forgot password should enhance, not disrupt existing functionality
12. **Use proper Swift types** - Leverage `RDNAError`, `RDNAChallengeResponse` types for type safety
13. **Implement comprehensive logging** - Log flow progress for debugging without exposing sensitive data
14. **Test with various server configurations** - Ensure forgot password works across different server setups
15. **Monitor user experience metrics** - Track forgot password success rates and identify pain points

### Security & Compliance
16. **Follow password policy guidelines** - Enforce strong password requirements during reset
17. **Implement rate limiting awareness** - Handle verification attempt limits gracefully
18. **Audit forgot password usage** - Log forgot password attempts for security monitoring
19. **Ensure secure transmission** - All forgot password communications should use secure channels
20. **Test breach scenarios** - Verify forgot password security under various attack scenarios

## 🔗 Key Implementation Files

### Core Forgot Password Implementation

**RDNAService.swift - Forgot Password API**
```swift
/// Forgot Password - Initiate forgot password flow
/// ⭐ KEY METHOD FOR THIS CODELAB ⭐
func forgotPassword(_ userName: String? = nil) -> RDNAError {
    print("RDNAService - Initiating forgot password flow")

    let error: RDNAError
    if let userName = userName {
        error = rdna.forgotPassword(userName)
    } else {
        error = rdna.forgotPassword()
    }

    if error.longErrorCode == 0 {
        print("RDNAService - Forgot password initiated successfully")
    } else {
        print("RDNAService - Forgot password failed: \(error.errorString)")
    }

    return error
}
```

**VerifyPasswordViewController.swift - Forgot Password Button**
```swift
// ⭐ FORGOT PASSWORD ACTION - KEY FEATURE
@IBAction func forgotPasswordTapped(_ sender: UIButton) {
    print("VerifyPasswordViewController - Forgot Password button tapped")

    // Call SDK forgotPassword method
    let error = RDNAService.shared.forgotPassword(userID)

    if error.longErrorCode != 0 {
        // Handle error
        if error.errorCode == .ERR_FEATURE_OR_OPERATION_NOT_SUPPORTED {
            showResult("Forgot Password feature is not enabled on this server.",
                      isSuccess: false)
        } else {
            showResult(error.errorString ?? "Failed to initiate forgot password flow",
                      isSuccess: false)
        }
        return
    }

    // Success - SDK will trigger verification challenge
    showResult("Password reset initiated. Please complete the verification challenge.",
              isSuccess: true)
}
```

### Event Chain Flow Implementation

**AppCoordinator.swift - Event-Driven Navigation**
```swift
// Event flow: forgotPassword() → onGetActivationCode →
//             onGetUserConsentForLDA/onGetPassword → onUserLoggedIn

private func setupGlobalCallbackNavigation() {

    // 1. Handle activation code verification (triggered after forgotPassword)
    RDNADelegateManager.shared.onGetActivationCode = { [weak self] userID, verificationKey, attemptsLeft, response, error in
        print("AppCoordinator - onGetActivationCode called")
        self?.showActivationCode(
            userID: userID,
            verificationKey: verificationKey,
            attemptsLeft: attemptsLeft,
            response: response,
            error: error
        )
    }

    // 2. Handle password reset (triggered after successful verification)
    RDNADelegateManager.shared.onGetPassword = { [weak self] userID, challengeMode, attemptsLeft, response, error in
        print("AppCoordinator - onGetPassword called (mode: \(challengeMode.rawValue))")
        self?.showPasswordScreen(
            userID: userID,
            challengeMode: challengeMode,  // .CHALLENGE_OP_SET for password reset
            attemptsLeft: attemptsLeft,
            response: response,
            error: error
        )
    }

    // 3a. Handle LDA consent (if required post-verification)
    RDNADelegateManager.shared.onGetUserConsentForLDA = { [weak self] userID, challengeMode, authenticationType, response, error in
        print("AppCoordinator - onGetUserConsentForLDA called")
        self?.showUserLDAConsent(
            userID: userID,
            challengeMode: challengeMode,
            authenticationType: authenticationType,
            response: response,
            error: error
        )
    }

    // 4. Handle automatic login after password reset
    RDNADelegateManager.shared.onUserLoggedIn = { [weak self] userID, response, error in
        print("AppCoordinator - onUserLoggedIn called")
        self?.showDashboard(userID: userID, response: response, error: error)
    }
}
```

**Smart Password Screen Routing**
```swift
/// Navigate to appropriate password screen based on challenge mode
func showPasswordScreen(userID: String, challengeMode: RDNAChallengeOpMode,
                       attemptsLeft: Int, response: RDNAChallengeResponse,
                       error: RDNAError) {
    let isSetMode = (challengeMode == .CHALLENGE_OP_SET)

    let viewControllerID: String
    if isSetMode {
        viewControllerID = "SetPasswordViewController"  // For password reset
    } else {
        viewControllerID = "VerifyPasswordViewController"  // For password verification
    }

    guard let vc = storyboard.instantiateViewController(
        withIdentifier: viewControllerID) as? UIViewController else {
        return
    }

    // Configure and push
    if let setPasswordVC = vc as? SetPasswordViewController {
        setPasswordVC.configure(userID: userID, challengeMode: challengeMode,
                               attemptsLeft: attemptsLeft, response: response, error: error)
    } else if let verifyPasswordVC = vc as? VerifyPasswordViewController {
        verifyPasswordVC.configure(userID: userID, challengeMode: challengeMode,
                                  attemptsLeft: attemptsLeft, response: response, error: error)
    }

    navigationController?.pushViewController(vc, animated: true)
}
```

---

**🔐 Congratulations! You've mastered Forgot Password Management with REL-ID SDK on iOS!**

*You're now equipped to implement secure, user-friendly password reset workflows with verification challenges. Use this knowledge to create seamless forgot password experiences that enhance security while providing excellent user convenience during password recovery scenarios.*
