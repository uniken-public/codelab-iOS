# REL-ID iOS Codelab: Password Expiry Management

[![iOS](https://img.shields.io/badge/iOS-13.0+-blue.svg)](https://developer.apple.com/ios/)
[![Swift](https://img.shields.io/badge/Swift-5.0+-orange.svg)](https://swift.org/)
[![REL-ID SDK](https://img.shields.io/badge/REL--ID%20SDK-v25.06.03-green.svg)](https://developer.uniken.com/)
[![UIKit](https://img.shields.io/badge/UIKit-Storyboards-blue.svg)]()
[![Password Expiry](https://img.shields.io/badge/Password%20Expiry-Enabled-orange.svg)]()
[![Challenge Mode 4](https://img.shields.io/badge/Challenge%20Mode-4-purple.svg)]()

> **Codelab Advanced:** Master Password Expiry workflows with REL-ID SDK updatePassword API

This folder contains the source code for the solution demonstrating [REL-ID Password Expiry Management](https://codelab.uniken.com/codelabs/ios-password-expiry-flow/index.html?index=..%2F..index#0) using secure expired password update flows with password reuse detection.

## 🔐 What You'll Learn

In this advanced password expiry codelab, you'll master production-ready expired password update patterns:

- ✅ **Password Expiry Detection**: Handle `challengeMode = 4` when password expires during login
- ✅ **UpdatePassword API Integration**: `updatePassword(_:withNewPassword:challenge:)` API implementation
- ✅ **Three-Field Password Input**: Current password, new password, and confirm password validation
- ✅ **Password Policy Validation**: Extract and enforce `RELID_PASSWORD_POLICY` requirements
- ✅ **Password Reuse Detection**: Handle statusCode 164 errors with automatic field clearing
- ✅ **Automatic Login**: Seamless `onUserLoggedIn` callback handling after successful password update
- ✅ **Event-Driven Architecture**: Handle password expiry event chain with proper error recovery

## 🎯 Learning Objectives

By completing this Password Expiry Management codelab, you'll be able to:

1. **Detect password expiry scenarios** and handle `challengeMode = 4` routing
2. **Implement updatePassword API** with current and new password validation
3. **Build expired password update flows** with automatic field clearing on errors
4. **Handle password reuse detection** with statusCode 164 error management
5. **Extract password policies** from `RELID_PASSWORD_POLICY` challenge data
6. **Create three-field password forms** with comprehensive validation rules
7. **Debug password expiry flows** and troubleshoot policy validation issues

## 🏗️ Prerequisites

Before starting this codelab, ensure you've completed:

- **[REL-ID MFA Codelab](https://codelab.uniken.com/codelabs/ios-mfa-activation-login-flow/index.html?index=..%2F..index#0)** - Complete MFA implementation required
- Understanding of password verification flows and challenge modes
- Experience with iOS UIKit form handling and multi-field validation
- Knowledge of REL-ID SDK event-driven architecture patterns
- Familiarity with password policy parsing and validation
- Basic understanding of authentication state management and error handling
- **Xcode 14.0+** installed
- **iOS Deployment Target**: 13.0+

## 📁 Password Expiry Management Project Structure

```
relid-MFA-password-expiry/
├── 📱 iOS MFA + Password Expiry App
│   ├── relidcodelab.xcodeproj/     # Xcode project
│   ├── relidcodelab.xcworkspace/   # CocoaPods workspace
│   └── RELID.xcframework/          # REL-ID SDK Framework
│
├── 📦 Password Expiry Source Architecture
│   └── relidcodelab/
│       ├── Sources/
│       │   ├── Tutorial/           # Enhanced MFA + Password Expiry flow
│       │   │   ├── Navigation/     # Enhanced navigation with password expiry support
│       │   │   │   └── AppCoordinator.swift    # Event-driven navigation + UpdateExpiryPassword routing
│       │   │   ├── Screens/        # Enhanced screens with password expiry
│       │   │   │   ├── Components/ # UI components
│       │   │   │   ├── MFA/        # 🔐 MFA screens + Password Expiry
│       │   │   │   │   ├── UpdateExpiryPasswordViewController.swift  # 🆕 Expired password update (challengeMode 4)
│       │   │   │   │   ├── VerifyPasswordViewController.swift  # Password verification with forgot password
│       │   │   │   │   ├── SetPasswordViewController.swift     # Password creation with policy validation
│       │   │   │   │   ├── CheckUserViewController.swift       # Enhanced user validation
│       │   │   │   │   ├── DashboardViewController.swift       # Enhanced dashboard
│       │   │   │   │   └── ...                                 # Other MFA screens
│       │   │   │   ├── Notification/ # Notification Management System
│       │   │   │   │   └── GetNotificationsViewController.swift # Server notification management
│       │   │   │   └── (Tutorial screens: Home, Error, Success, SecurityExit)
│       │   │   └── Utils/          # UI utilities
│       │   └── Uniken/             # 🛡️ Enhanced REL-ID Integration
│       │       ├── Services/       # 🆕 Enhanced SDK service layer
│       │       │   ├── RDNAService.swift                # Added updatePassword API
│       │       │   │                                    # - updatePassword(_:withNewPassword:challenge:)
│       │       │   │                                    # - setPassword(_:challengeMode:)
│       │       │   │                                    # - forgotPassword()
│       │       │   └── RDNADelegateManager.swift        # Complete callback management
│       │       │                                        # - onGetPassword (handles challengeMode 4)
│       │       │                                        # - onUserLoggedIn
│       │       ├── Utils/          # Helper utilities
│       │       │   ├── ConnectionProfileParser.swift   # Profile configuration
│       │       │   └── PasswordPolicyHelper.swift      # Password validation
│       │       ├── CP/             # Connection profiles
│       │       ├── MTD/            # Threat detection
│       │       └── Session/        # Session management
│       │
│       ├── Base.lproj/
│       │   └── Main.storyboard     # Complete UI including UpdateExpiryPasswordViewController
│       ├── AppDelegate.swift
│       └── SceneDelegate.swift
│
└── 📚 Configuration
    ├── Podfile                     # CocoaPods dependencies
    └── Info.plist
```

## 🚀 Quick Start

### Installation & Setup

```bash
# Navigate to the codelab folder
cd relid-MFA-password-expiry

# Ensure RELID.xcframework is present in project root
ls RELID.xcframework

# Install CocoaPods dependencies (includes RELID SDK)
pod install

# Open the workspace (NOT the .xcodeproj)
open relidcodelab.xcworkspace
```

### Build and Run

1. **Open in Xcode**: `relidcodelab.xcworkspace`
2. **Select target device**: iPhone simulator or physical device
3. **Build**: `Product → Build` (⌘B)
4. **Run**: `Product → Run` (⌘R)

### Verify Password Expiry Features

Once the app launches, verify these password expiry capabilities:

1. ✅ Complete MFA flow available (prerequisite from previous codelab)
2. ✅ Login with expired password triggers `getPassword` callback with `challengeMode = 4`
3. ✅ UpdateExpiryPasswordViewController displays three password fields (current, new, confirm)
4. ✅ Password policy extracted from `RELID_PASSWORD_POLICY` and displayed
5. ✅ Password reuse detection (statusCode 164) with automatic field clearing
6. ✅ `updatePassword()` API integration with comprehensive validation
7. ✅ Automatic login via `onUserLoggedIn` callback after successful password update

## 🎓 Learning Checkpoints

### Checkpoint 1: Password Expiry Detection
- [ ] I understand how SDK triggers `getPassword` with `challengeMode = 4` for expired passwords
- [ ] I can route challengeMode 4 to UpdateExpiryPasswordViewController in AppCoordinator
- [ ] I know how to extract statusMessage from response data (e.g., statusCode 118)
- [ ] I can handle loading states and error scenarios during password expiry detection
- [ ] I understand the security implications of password expiry workflows

### Checkpoint 2: UpdatePassword API Implementation
- [ ] I can implement `updatePassword(_:withNewPassword:challenge:)` API with proper error handling
- [ ] I understand three-field validation (current, new, confirm passwords)
- [ ] I can extract `RELID_PASSWORD_POLICY` from challenge data and parse policy requirements
- [ ] I know how to validate new password differs from current password
- [ ] I can handle loading states during password update operations

### Checkpoint 3: Password Reuse Detection
- [ ] I understand statusCode 164 indicates password reuse error
- [ ] I can implement automatic text field clearing when errors occur
- [ ] I know how to display user-friendly error messages for password reuse
- [ ] I can handle both API errors and status errors with field clearing
- [ ] I understand server-configured password history limits

### Checkpoint 4: Password Policy Validation
- [ ] I can parse RELID_PASSWORD_POLICY JSON from challenge data
- [ ] I understand password policy fields (minL, maxL, minDg, minUc, minLc, minSc, etc.)
- [ ] I can display user-friendly policy requirements to users
- [ ] I know how to use PasswordPolicyHelper for policy parsing
- [ ] I can debug policy validation issues and policy parsing errors

### Checkpoint 5: Production Password Expiry Management
- [ ] I understand security best practices for password expiry implementations
- [ ] I can implement comprehensive error handling for password update failures
- [ ] I know how to optimize user experience with clear policy messaging
- [ ] I can handle automatic login via `onUserLoggedIn` after successful update
- [ ] I understand compliance and audit requirements for password expiry workflows

## 🔄 Password Expiry User Flow

### Scenario 1: Standard Password Expiry Flow
1. **User enters credentials** → Login with `challengeMode = 0` (password verification)
2. **Password expired** → Server detects expired password (statusCode 118)
3. **SDK triggers getPassword** → `challengeMode = 4` (RDNA_OP_UPDATE_ON_EXPIRY)
4. **Navigation to UpdateExpiryPasswordViewController** → Three password fields displayed
5. **Password policy displayed** → Extracted from `RELID_PASSWORD_POLICY` challenge data
6. **User enters passwords** → Current, new, and confirm password inputs
7. **Validation checks** → New password differs from current, passwords match, policy compliance
8. **Password updated** → `updatePassword(_:withNewPassword:challenge:)` API called
9. **Automatic login** → SDK triggers `onUserLoggedIn` callback
10. **User reaches dashboard** → Password expiry flow completed successfully

### Scenario 2: Password Reuse Detection
1. **User enters UpdateExpiryPasswordViewController** → Three password fields displayed
2. **User enters previous password** → Password that was used recently
3. **Password update attempted** → `updatePassword()` API called
4. **Password reuse detected** → Server returns statusCode 164
5. **SDK re-triggers getPassword** → `challengeMode = 4` with error statusCode 164
6. **Error displayed with field clearing** → "Please enter a new password as your entered password has been used by you previously."
7. **All fields cleared automatically** → Current, new, and confirm password fields reset
8. **User enters different password** → Must select password not in history
9. **Password updated successfully** → `updatePassword()` API succeeds
10. **Automatic login** → SDK triggers `onUserLoggedIn` callback

### Scenario 3: Password Policy Violation
1. **User enters UpdateExpiryPasswordViewController** → Password policy requirements displayed
2. **User enters weak password** → Password doesn't meet policy requirements
3. **Password update attempted** → `updatePassword()` API called
4. **Policy validation fails** → Server returns error with policy violation details
5. **Error displayed** → Specific policy requirement not met shown to user
6. **Fields cleared** → All password fields reset for retry
7. **User enters compliant password** → Password meeting all policy requirements
8. **Password updated successfully** → `updatePassword()` API succeeds

## 📚 Advanced Resources

- **REL-ID Password Expiry Documentation**: [Password Expiry API Guide](https://developer.uniken.com/docs/password-expiry)
- **REL-ID Challenge Modes**: [Understanding Challenge Modes](https://developer.uniken.com/docs/challenge-modes)
- **iOS UIKit Documentation**: [UITextField Security](https://developer.apple.com/documentation/uikit/uitextfield)

## 💡 Pro Tips

### Password Expiry Implementation Best Practices
1. **Detect challengeMode 4** - Route `challengeMode = 4` from `getPassword` callback to UpdateExpiryPasswordViewController
2. **Extract password policy** - Always extract `RELID_PASSWORD_POLICY` from challenge data
3. **Clear fields on errors** - Implement automatic field clearing for both API and status errors
4. **Handle password reuse** - Detect statusCode 164 and provide clear user guidance
5. **Validate password differences** - Ensure new password differs from current password
6. **Display policy requirements** - Show parsed policy requirements to users before input
7. **Three-field validation** - Validate current, new, and confirm passwords with proper error messages
8. **Handle loading states** - Show clear loading indicators during password update operations
9. **Secure sensitive operations** - Never log or expose passwords in console or error messages
10. **Test edge cases** - Password reuse, policy violations, network failures, expired sessions

### Integration & Development
11. **Preserve existing MFA flows** - Password expiry should enhance, not disrupt existing authentication
12. **Use proper Swift types** - Leverage `RDNAError` and `RDNAChallengeResponse` for type safety
13. **Implement comprehensive logging** - Log flow progress for debugging without exposing passwords
14. **Test with various policies** - Ensure password update works with different password policy configurations
15. **Monitor user experience** - Track password expiry success rates and policy compliance

### Security & Compliance
16. **Enforce password policies** - Always validate passwords against server-provided policy requirements
17. **Handle password history** - Respect server-configured password history limits (e.g., last 5 passwords)
18. **Audit password changes** - Log password expiry and update events for security monitoring
19. **Ensure secure transmission** - All password communications should use secure channels
20. **Test security scenarios** - Verify password expiry security under various attack scenarios

## 🔗 Key Implementation Files

### Core Password Expiry Implementation

#### RDNAService.swift - UpdatePassword API
```swift
/// Update Password - Update expired password (Password Expiry Flow)
/// - Parameters:
///   - currentPassword: User's current (expired) password
///   - newPassword: New password to set
///   - challengeMode: Challenge mode (should be 4 for RDNA_OP_UPDATE_ON_EXPIRY)
/// - Returns: RDNAError indicating success or failure
func updatePassword(_ currentPassword: String, withNewPassword newPassword: String, challengeMode mode: RDNAChallengeOpMode) -> RDNAError {
    print("RDNAService - Updating password with challengeMode: \(mode.rawValue)")

    // Swift renames to 'challenge:' parameter
    let error = rdna.updatePassword(currentPassword, withNewPassword: newPassword, challenge: mode)

    if error.longErrorCode == 0 {
        print("RDNAService - UpdatePassword successful, awaiting onUserLoggedIn")
    } else {
        print("RDNAService - UpdatePassword failed: \(error.errorString)")
    }

    return error
}
```

#### AppCoordinator.swift - ChallengeMode 4 Routing
```swift
// In setupGlobalCallbackNavigation()
RDNADelegateManager.shared.onGetPassword = { [weak self] userID, challengeMode, attemptsLeft, response, error in
    print("AppCoordinator - onGetPassword called (mode: \(challengeMode.rawValue))")

    // PASSWORD EXPIRY CHECK - challengeMode=4 (RDNA_OP_UPDATE_ON_EXPIRY)
    if challengeMode == .OP_UPDATE_ON_EXPIRY {
        print("AppCoordinator: Password expiry detected, routing to UpdateExpiryPasswordViewController")
        self?.showUpdateExpiryPassword(
            userID: userID,
            challengeMode: challengeMode,
            attemptsLeft: attemptsLeft,
            response: response,
            error: error
        )
        return
    }

    // Handle other challenge modes (SET, VERIFY)
    self?.showPasswordScreen(
        userID: userID,
        challengeMode: challengeMode,
        attemptsLeft: attemptsLeft,
        response: response,
        error: error
    )
}
```

### Password Policy Extraction

#### UpdateExpiryPasswordViewController.swift - Password Policy Extraction
```swift
func processEventData() {
    guard let data = eventData else { return }

    // Extract password policy from challenge info
    if let policyJsonString = getChallengeValue(from: data.challengeResponse, key: "RELID_PASSWORD_POLICY") {
        passwordPolicyMessage = PasswordPolicyHelper.parseAndGeneratePolicyMessage(from: policyJsonString)
        policyContainer.isHidden = passwordPolicyMessage.isEmpty
        policyTextLabel.text = passwordPolicyMessage
    }

    // Handle errors with automatic field clearing
    if data.challengeResponse.status.statusCode != 0 {
        showError(data.challengeResponse.status.statusMessage)
        // Clear password fields
        currentPasswordTextField.text = ""
        newPasswordTextField.text = ""
        confirmPasswordTextField.text = ""
    }
}
```

#### UpdateExpiryPasswordViewController.swift - Password Update Handler
```swift
@IBAction func updatePasswordTapped(_ sender: UIButton) {
    // Validation
    let currentPassword = currentPasswordTextField.text?.trimmingCharacters(in: .whitespaces) ?? ""
    let newPassword = newPasswordTextField.text?.trimmingCharacters(in: .whitespaces) ?? ""
    let confirmPassword = confirmPasswordTextField.text?.trimmingCharacters(in: .whitespaces) ?? ""

    // Check password match
    guard newPassword == confirmPassword else {
        showError("New password and confirm password do not match")
        return
    }

    // Check password difference
    guard currentPassword != newPassword else {
        showError("New password must be different from current password")
        return
    }

    // Call SDK updatePassword method
    let error = RDNAService.shared.updatePassword(
        currentPassword,
        withNewPassword: newPassword,
        challengeMode: challengeMode
    )

    if error.longErrorCode == 0 {
        print("UpdatePassword successful, awaiting onUserLoggedIn")
    } else {
        showError(error.errorString)
        resetInputs()
    }
}
```

---

**🔐 Congratulations! You've mastered Password Expiry Management with REL-ID SDK!**

*You're now equipped to implement secure, user-friendly expired password update workflows with password reuse detection. Use this knowledge to create seamless password expiry experiences that enhance security while providing excellent user convenience during password expiration scenarios.*
