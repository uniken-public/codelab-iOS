# REL-ID iOS Codelab: Password Update Management

[![Swift](https://img.shields.io/badge/Swift-5.0-orange.svg)](https://swift.org/)
[![iOS](https://img.shields.io/badge/iOS-13.0+-blue.svg)](https://developer.apple.com/)
[![REL-ID SDK](https://img.shields.io/badge/REL--ID%20SDK-v25.06.03-green.svg)](https://developer.uniken.com/)
[![Password Update](https://img.shields.io/badge/Password%20Update-Enabled-blue.svg)]()
[![Challenge Mode 2](https://img.shields.io/badge/Challenge%20Mode-2-purple.svg)]()

> **Codelab Advanced:** Master user-initiated Password Update workflows with REL-ID SDK

This folder contains the source code for the solution demonstrating [REL-ID Password Update Management](https://codelab.uniken.com/codelabs/ios-update-password-flow/index.html?index=..%2F..index#0) using secure user-initiated password update flows with credential availability checking, policy validation, and view controller-level event handling.

## 🔐 What You'll Learn

In this advanced password update codelab, you'll master production-ready user-initiated password update patterns:

- ✅ **User-Initiated Updates**: Handle `challengeMode = 2` for dashboard password updates
- ✅ **Credential Availability Check**: `getAllChallenges()` and `initiateUpdateFlowForCredential()` APIs
- ✅ **Side Menu Navigation**: Conditional menu item based on credential availability
- ✅ **ViewController-Level Event Handling**: `onUpdateCredentialResponse` with proper cleanup
- ✅ **SDK Event Chain**: `onUpdateCredentialResponse` status codes trigger navigation flows
- ✅ **Three-Field Password Input**: Current password, new password, and confirm password validation
- ✅ **Password Policy Validation**: Extract and enforce `RELID_PASSWORD_POLICY` requirements
- ✅ **Auto-Field Clearing**: Clear password fields on screen appear for security
- ✅ **Error Handling**: Check API errors before status errors
- ✅ **Critical Error Management**: Handle statusCode 110, 153, 190 with logout flows

## 🎯 Learning Objectives

By completing this Password Update codelab, you'll be able to:

1. **Implement credential availability checking** with `getAllChallenges()` API after login
2. **Initiate update flows** using `initiateUpdateFlowForCredential("Password")` API
3. **Handle ViewController-level events** with `onUpdateCredentialResponse` and proper cleanup
4. **Build user-initiated update UI** with side menu navigation and conditional menu items
5. **Manage session persistence** - user stays logged in after password update
6. **Implement security best practices** with auto-field clearing on viewWillAppear
7. **Extract password policies** from `RELID_PASSWORD_POLICY` challenge data
8. **Create three-field password forms** with comprehensive validation rules
9. **Handle critical errors** with statusCode 110, 153, 190 logout scenarios
10. **Debug password update flows** and troubleshoot credential availability issues

## 🏗️ Prerequisites

Before starting this codelab, ensure you've completed:

- **[REL-ID MFA Codelab](https://codelab.uniken.com/codelabs/ios-mfa-activation-login-flow/index.html?index=..%2F..index#0)** - Complete MFA implementation required
- Understanding of UIKit navigation (UINavigationController, push/pop)
- Experience with UIViewController lifecycle and IBOutlets
- Knowledge of REL-ID SDK event-driven architecture patterns
- Familiarity with password policy parsing and validation
- Basic understanding of authentication state management and error handling
- Understanding of closures and delegation patterns in Swift

## 📁 Password Update Project Structure

```
relid-MFA-update-password/
├── 📱 iOS MFA + Password Update App
│   ├── relidcodelab.xcodeproj    # Xcode project
│   ├── relidcodelab.xcworkspace  # CocoaPods workspace
│   ├── Podfile                   # Pod dependencies
│   └── RELID.xcframework         # REL-ID SDK
│
├── 📦 Password Update Source Architecture
│   └── relidcodelab/
│       ├── Sources/
│       │   ├── Tutorial/         # Enhanced MFA + Password Update flows
│       │   │   ├── Navigation/   # Enhanced navigation with password update
│       │   │   │   └── AppCoordinator.swift      # Routing for challengeMode 2
│       │   │   ├── Screens/      # Enhanced screens with password update
│       │   │   │   ├── MFA/      # 🔐 MFA screens
│       │   │   │   │   ├── DashboardViewController.swift     # Dashboard
│       │   │   │   │   ├── MenuViewController.swift          # Drawer with conditional menu
│       │   │   │   │   ├── CheckUserViewController.swift     # User validation
│       │   │   │   │   └── ...                               # Other MFA screens
│       │   │   │   ├── UpdatePassword/ # 🆕 Password Update Management
│       │   │   │   │   └── UpdatePasswordViewController.swift # 🆕 User-initiated update (challengeMode 2)
│       │   │   │   └── Tutorial/  # Base tutorial screens
│       │   │   └── Utils/         # UI utilities
│       │   └── Uniken/            # 🛡️ Enhanced REL-ID Integration
│       │       ├── Services/      # 🆕 Enhanced SDK service layer
│       │       │   ├── RDNAService.swift                # Enhanced password update APIs
│       │       │   │                                   # - updatePassword(_:withNewPassword:challengeMode:)
│       │       │   │                                   # - getAllChallenges(_:)
│       │       │   │                                   # - initiateUpdateFlowForCredential(_:)
│       │       │   └── RDNADelegateManager.swift       # Complete event management
│       │       │                                       # - onGetPassword handler (challengeMode 2)
│       │       │                                       # - onUpdateCredentialResponse handler
│       │       │                                       # - onCredentialsAvailableForUpdate handler
│       │       ├── Utils/         # Helper utilities
│       │       │   ├── ConnectionProfileParser.swift   # Profile configuration
│       │       │   ├── PasswordPolicyHelper.swift      # Password validation
│       │       │   └── CredentialUpdateManager.swift   # 🆕 Shared credential state
│       │       └── CP/
│       │           └── agent_info.json                 # Connection profile
│       ├── Base.lproj/
│       │   └── Main.storyboard    # UI scenes including UpdatePasswordViewController
│       ├── AppDelegate.swift
│       └── SceneDelegate.swift
│
└── 📚 Configuration
    ├── Info.plist
    └── relidcodelab.entitlements
```

## 🚀 Quick Start

### Installation & Setup

```bash
# Navigate to the codelab folder
cd relid-MFA-update-password

# Ensure RELID.xcframework is present in project root
ls RELID.xcframework

# Install CocoaPods dependencies
pod install

# Open workspace in Xcode
open relidcodelab.xcworkspace

# Build and run (⌘+R)
# Select a simulator or device
# Click Run button or press ⌘+R
```

### Verify Password Update Features

Once the app launches, verify these password update capabilities:

1. ✅ Complete MFA flow and successful login to dashboard
2. ✅ `getAllChallenges()` called automatically after login
3. ✅ "🔑 Update Password" menu item appears in side menu
4. ✅ Tapping menu item calls `initiateUpdateFlowForCredential("Password")`
5. ✅ UpdatePasswordViewController displays with three password fields (current, new, confirm)
6. ✅ Password policy extracted from `RELID_PASSWORD_POLICY` and displayed
7. ✅ Attempts counter displays remaining attempts
8. ✅ `updatePassword(_:withNewPassword:challengeMode:)` API integration with validation
9. ✅ `onUpdateCredentialResponse` event handled within ViewController
10. ✅ Success navigates to dashboard after alert
11. ✅ Password fields auto-clear when screen appears
12. ✅ Error handling checks API error first, then status error

## 🎓 Learning Checkpoints

### Checkpoint 1: Password Update - Credential Availability
- [ ] I understand how `getAllChallenges()` checks for available credential updates after login
- [ ] I can implement `initiateUpdateFlowForCredential("Password")` to trigger update flow
- [ ] I know how to handle `onCredentialsAvailableForUpdate` callback with options array
- [ ] I can create conditional menu items based on credential availability
- [ ] I understand the difference between credential update (mode 2) and password expiry (mode 4)

### Checkpoint 2: Password Update - ViewController-Level Event Handling
- [ ] I can implement ViewController-level `onUpdateCredentialResponse` event handler
- [ ] I understand proper cleanup with `deinit`
- [ ] I know how to handle success (statusCode 0/100) vs error responses
- [ ] I can implement critical error handling (statusCode 110, 153, 190)
- [ ] I understand why ViewController-level handlers are used with cleanup

### Checkpoint 3: Password Update - User Experience
- [ ] I can implement side menu navigation integration for password update
- [ ] I know how to use `viewWillAppear` for auto-clearing password fields
- [ ] I understand the security benefits of clearing fields on screen appearance
- [ ] I can display attempts counter and password policy requirements
- [ ] I know how to maintain user session after update

### Checkpoint 4: UpdatePassword API Implementation
- [ ] I can implement `updatePassword(_:withNewPassword:challengeMode:)` API for challengeMode 2
- [ ] I understand three-field validation (current, new, confirm passwords)
- [ ] I can extract password policy from challenge data (`RELID_PASSWORD_POLICY`)
- [ ] I know how to validate new password differs from current password
- [ ] I can handle loading states during password update operations

### Checkpoint 5: Password Policy Validation
- [ ] I can parse password policy JSON from challenge data
- [ ] I understand password policy fields (minL, maxL, minDg, minUc, minLc, minSc, etc.)
- [ ] I can display user-friendly policy requirements to users
- [ ] I know how to handle UserIDcheck as boolean or string "true"
- [ ] I can debug policy validation issues and policy parsing errors

### Checkpoint 6: Production Password Update
- [ ] I understand security best practices for password update implementations
- [ ] I can implement comprehensive error handling for password update failures
- [ ] I know how to optimize user experience with clear policy messaging
- [ ] I understand user stays logged in after successful password update
- [ ] I understand compliance and audit requirements for password update workflows

## 🔄 Password Update User Flows

### Scenario 1: Standard Password Update Flow
1. **User logs in successfully** → Reaches dashboard after MFA completion
2. **getAllChallenges() called** → Automatic check for available credential updates
3. **onCredentialsAvailableForUpdate triggered** → Options array includes "Password"
4. **Side menu shows "🔑 Update Password"** → Conditional menu item appears
5. **User taps Update Password** → `initiateUpdateFlowForCredential("Password")` called
6. **SDK triggers getPassword** → `challengeMode = 2` (RDNA_OP_UPDATE_CREDENTIALS)
7. **Navigation to UpdatePasswordViewController** → Three password fields displayed
8. **Password policy displayed** → Extracted from `RELID_PASSWORD_POLICY` challenge info
9. **User enters passwords** → Current, new, and confirm password inputs
10. **Validation checks** → New password differs from current, passwords match, policy compliance
11. **Password updated** → `updatePassword(_:withNewPassword:challengeMode:)` API called
12. **onUpdateCredentialResponse** → ViewController-level handler processes success response (statusCode 100)
13. **Success alert shown** → "Password updated successfully"
14. **Navigate to dashboard** → Return to Dashboard after alert dismissed
15. **Fields auto-cleared** → Password fields cleared when screen appears again

### Scenario 2: Password Update with Critical Error
1. **User in UpdatePasswordViewController** → Three password fields displayed
2. **User enters passwords** → Attempts to update password
3. **Password update attempted** → `updatePassword(_:withNewPassword:challengeMode:)` API called
4. **Critical error occurs** → `onUpdateCredentialResponse` receives statusCode 153 (Attempts exhausted)
5. **onUpdateCredentialResponse handler** → Detects critical error (110, 153, 190)
6. **Error displayed with field clearing** → All password fields reset automatically
7. **Error alert shown** → "Update Failed" with status message
8. **Navigate to dashboard** → Return to Dashboard after alert dismissed
9. **SDK may trigger logout** → For certain critical errors, SDK triggers `onUserLoggedOff` → `getUser` events

**Important Note - SDK Event Chain & Status Codes**:

The `onUpdateCredentialResponse` callback returns specific status codes that may trigger automatic SDK event chains:

- **statusCode 100**: Password updated successfully - Navigate to Dashboard
- **statusCode 110**: Password has expired - Navigate to Dashboard, SDK may trigger logout
- **statusCode 153**: Attempts exhausted - Navigate to Dashboard, SDK may trigger logout
- **statusCode 190**: Password policy violation - Navigate to Dashboard

**Important**: All status codes navigate back to Dashboard after showing the appropriate alert.

## 📚 Advanced Resources

- **REL-ID Password Update Documentation**: [Update Credentials API Guide](https://developer.uniken.com/docs/update-credentials)
- **REL-ID Challenge Modes**: [Understanding Challenge Modes](https://developer.uniken.com/docs/challenge-modes)
- **Swift Closures**: [Closures Documentation](https://docs.swift.org/swift-book/LanguageGuide/Closures.html)
- **UIViewController Lifecycle**: [View Controller Programming Guide](https://developer.apple.com/library/archive/featuredarticles/ViewControllerPGforiPhoneOS/)

## 💡 Pro Tips

### Password Update Implementation Best Practices
1. **Check credential availability** - Call `getAllChallenges()` after login to check available updates
2. **Conditional menu display** - Show "Update Password" only when `onCredentialsAvailableForUpdate` includes "Password"
3. **ViewController-level event handlers** - Use ViewController-level `onUpdateCredentialResponse` with deinit cleanup
4. **Auto-clear on appear** - Implement `viewWillAppear` to clear password fields for security
5. **Navigate after all responses** - Both success and error navigate to Dashboard
6. **Handle critical errors** - Detect statusCode 110, 153, 190 for logout scenarios
7. **Side menu integration** - Use SideMenu pod for drawer navigation
8. **Loading state management** - Handle loading state for `initiateUpdateFlowForCredential`
9. **Error checking order** - Check `error.longErrorCode` first, then `status.statusCode`
10. **Test menu navigation** - Ensure proper parameter passing and navigation flow

### Integration & Development
11. **Preserve existing MFA flows** - Password update should enhance, not disrupt existing authentication
12. **Use Swift type safety** - Leverage `RDNAError`, `RDNARequestStatus`, `RDNAChallengeResponse` types
13. **Implement comprehensive logging** - Log flow progress for debugging without exposing passwords
14. **Test with various policies** - Ensure password update works with different password policy configurations
15. **Monitor user experience** - Track password update success rates and policy compliance
16. **Extract password policy** - Always extract `RELID_PASSWORD_POLICY` from challenge info
17. **Clear fields on errors** - Implement automatic field clearing for both API and status errors
18. **Validate password differences** - Ensure new password differs from current password
19. **Display policy requirements** - Show parsed policy requirements to users before input
20. **Three-field validation** - Validate current, new, and confirm passwords with proper error messages

### Security & Compliance
21. **Enforce password policies** - Always validate passwords against server-provided policy requirements
22. **Handle password history** - Respect server-configured password history limits
23. **Audit password changes** - Log password update events for security monitoring
24. **Ensure secure transmission** - All password communications use secure REL-ID channels
25. **Test security scenarios** - Verify password update security under various attack scenarios
26. **Clear sensitive data** - Implement auto-clearing of password fields on viewWillAppear
27. **Secure sensitive operations** - Never log or expose passwords in console or error messages
28. **Handle loading states** - Show clear loading indicators during password update operations

## 🔗 Key Implementation Files

```swift
// RDNAService.swift - Credential Update APIs
func getAllChallenges(_ userID: String) -> RDNAError {
    print("RDNAService - Getting all challenges for user: \(userID)")

    let error = rdna.getAllChallenges(userID)

    if error.longErrorCode == 0 {
        print("RDNAService - GetAllChallenges successful, awaiting onCredentialsAvailableForUpdate")
    } else {
        print("RDNAService - GetAllChallenges failed: \(error.errorString)")
    }

    return error
}

func initiateUpdateFlowForCredential(_ credentialName: String) -> RDNAError {
    print("RDNAService - Initiating update flow for credential: \(credentialName)")

    let error = rdna.initiateUpdateFlow(forCredential: credentialName)

    if error.longErrorCode == 0 {
        print("RDNAService - InitiateUpdateFlowForCredential successful, awaiting getPassword callback")
    } else {
        print("RDNAService - InitiateUpdateFlowForCredential failed: \(error.errorString)")
    }

    return error
}
```

```swift
// DashboardViewController.swift - Automatic getAllChallenges after login
func configure(userID: String, response: RDNAChallengeResponse, error: RDNAError) {
    self.userID = userID
    self.response = response
    self.error = error

    // After successful login, call getAllChallenges to check for credential updates
    let getAllError = RDNAService.shared.getAllChallenges(userID)
    if getAllError.longErrorCode == 0 {
        print("DashboardVC - GetAllChallenges successful, waiting for onCredentialsAvailableForUpdate")
    }
}

private func setupEventHandlers() {
    // Handle credentials available for update
    RDNADelegateManager.shared.onCredentialsAvailableForUpdate = { [weak self] userID, options, error in
        if error.longErrorCode == 0 {
            CredentialUpdateManager.shared.setAvailableCredentials(options)
        }
    }
}
```

```swift
// MenuViewController.swift - Conditional menu item
private func setupMenuItems() {
    var items = [
        MenuItem(icon: "🏠", title: "Dashboard", action: .dashboard),
        MenuItem(icon: "🔔", title: "Notifications", action: .notifications)
    ]

    // Conditionally add Update Password if available
    if CredentialUpdateManager.shared.isPasswordUpdateAvailable {
        items.append(MenuItem(icon: "🔑", title: "Update Password", action: .updatePassword))
    }

    items.append(MenuItem(icon: "🚪", title: "Logout", action: .logout))
    menuItems = items
}

private func navigateToUpdatePassword(using navController: UINavigationController) {
    // Call initiateUpdateFlowForCredential API
    let error = RDNAService.shared.initiateUpdateFlowForCredential("Password")

    if error.longErrorCode == 0 {
        // SDK will trigger getPassword callback with challengeMode=2
        // AppCoordinator handles navigation to UpdatePasswordViewController
    } else {
        // Show error alert
    }
}
```

```swift
// AppCoordinator.swift - Handle challengeMode 2 for password update
func showPasswordScreen(userID: String, challengeMode: RDNAChallengeOpMode,
                       attemptsLeft: Int, response: RDNAChallengeResponse, error: RDNAError) {

    // Route challengeMode=2 to UpdatePasswordViewController
    if challengeMode == .OP_UPDATE_CREDENTIALS {
        showUpdatePassword(userID: userID, challengeMode: challengeMode,
                          attemptsLeft: attemptsLeft, response: response, error: error)
        return
    }

    // Other challenge modes...
}
```

```swift
// UpdatePasswordViewController.swift - ViewController-level event handler
private func setupEventHandlers() {
    RDNADelegateManager.shared.onUpdateCredentialResponse = { [weak self] userID, credType, status, error in
        self?.handleUpdateCredentialResponse(userID: userID, credType: credType,
                                             status: status, error: error)
    }
}

private func handleUpdateCredentialResponse(userID: String, credType: String,
                                            status: RDNARequestStatus, error: RDNAError) {
    isSubmitting = false
    updateButton.isEnabled = true
    updateButton.setTitle("Update Password", for: .normal)

    // 1. Check API error first
    if error.longErrorCode != 0 {
        clearPasswordFields()
        showError(error.errorString ?? "Failed to update password")
        // Show alert → Navigate to Dashboard
        return
    }

    // 2. Check status code
    if status.statusCode == 100 || status.statusCode == 0 {
        // Success → Alert → Dashboard
    } else {
        // Error → Alert → Dashboard
    }
}

deinit {
    RDNADelegateManager.shared.onUpdateCredentialResponse = nil
}

// Auto-clear fields on screen appear
override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    clearPasswordFieldsAndError()
}
```

---

**🔐 Congratulations! You've mastered Password Update Management with REL-ID SDK!**

*You're now equipped to implement user-initiated password update flows with:*

- **Credential Availability Checking**: Automatic checking after login with `getAllChallenges()`
- **Conditional Menu Display**: Show update option only when available
- **ViewController-Level Event Handling**: Proper `onUpdateCredentialResponse` handling with cleanup
- **Security Best Practices**: Auto-clearing password fields on viewWillAppear
- **Seamless User Experience**: User stays logged in after successful password update

*Use this knowledge to create secure, user-friendly password update experiences that empower users to proactively manage their account security!*
