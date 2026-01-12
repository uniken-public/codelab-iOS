# REL-ID iOS Codelab: LDA Toggling Management

[![Swift](https://img.shields.io/badge/Swift-5.0-orange.svg)](https://swift.org/)
[![iOS](https://img.shields.io/badge/iOS-13.0+-blue.svg)](https://developer.apple.com/ios/)
[![REL-ID SDK](https://img.shields.io/badge/REL--ID%20SDK-v25.06.03-green.svg)](https://developer.uniken.com/)
[![LDA Toggling](https://img.shields.io/badge/LDA%20Toggling-Enabled-orange.svg)]()
[![Authentication Modes](https://img.shields.io/badge/Authentication%20Modes-Password%2FLDA-purple.svg)]()

> **Codelab Advanced:** Master LDA Toggling workflows with REL-ID SDK for seamless authentication mode switching

This folder contains the source code for the solution demonstrating [REL-ID LDA Toggling Management](https://codelab.uniken.com/codelabs/ios-lda-toggling/index.html?index=..%2F..index#0) using secure authentication mode switching between password and Local Device Authentication (LDA).

## 🔐 What You'll Learn

In this advanced LDA toggling codelab, you'll master production-ready authentication mode switching patterns:

- ✅ **Device Authentication Detection**: `getDeviceAuthenticationDetails()` API to retrieve supported LDA types
- ✅ **Interactive Toggle Interface**: User-friendly UISwitch controls for enabling/disabling authentication methods
- ✅ **Authentication Mode Management**: `manageDeviceAuthenticationModes()` API for toggling LDA
- ✅ **Event-Driven Status Updates**: Handle `onDeviceAuthManagementStatus` for real-time feedback
- ✅ **Challenge Mode Routing**: Manage password verification (modes 5, 14, 15) and consent flows (mode 16)
- ✅ **Two-Way Switching**: Enable switching from Password to LDA and LDA to Password
- ✅ **Type-Safe Implementation**: Complete Swift structs and protocols for LDA data structures

## 🎯 Learning Objectives

By completing this LDA Toggling Management codelab, you'll be able to:

1. **Implement LDA toggling workflows** with device authentication capability detection
2. **Build interactive toggle interfaces** with real-time status updates and loading states
3. **Handle authentication mode switching** from password to LDA and vice versa
4. **Create seamless user experiences** with proper challenge mode routing and revalidation
5. **Design event-driven LDA management** with proper SDK event handling
6. **Integrate LDA toggling functionality** with existing MFA authentication workflows
7. **Debug LDA toggling flows** and troubleshoot authentication mode switching issues

## 🏗️ Prerequisites

Before starting this codelab, ensure you've completed:

- **[REL-ID MFA Codelab](https://codelab.uniken.com/codelabs/ios-mfa-activation-login-flow/index.html?index=..%2F..index#0)** - Complete MFA implementation required
- **[REL-ID Forgot Password Codelab](https://codelab.uniken.com/codelabs/ios-forgot-password-flow/index.html?index=..%2F..index#0)** - Understanding of challenge modes and revalidation flows
- Understanding of password verification and LDA consent flows
- Experience with UIKit components and UIViewController lifecycle
- Knowledge of REL-ID SDK event-driven architecture patterns
- Familiarity with biometric authentication on iOS devices (Touch ID/Face ID)
- Basic understanding of authentication mode switching concepts

## 📁 LDA Toggling Management Project Structure

```
relid-MFA-lda-toggling/
├── 📱 Enhanced iOS MFA + LDA Toggling App
│   ├── relidcodelab.xcodeproj   # Xcode project file
│   ├── relidcodelab.xcworkspace # Xcode workspace (used after CocoaPods)
│   ├── Pods/                    # CocoaPods dependencies
│   └── Podfile                  # REL-ID SDK dependency configuration
│
├── 📦 LDA Toggling Source Architecture
│   └── relidcodelab/Sources/
│       ├── Tutorial/                # Enhanced MFA + LDA Toggling flow
│       │   ├── Navigation/
│       │   │   └── AppCoordinator.swift         # Navigation coordination
│       │   └── Screens/
│       │       ├── LDAToggling/             # 🆕 LDA Toggling Management
│       │       │   ├── LDATogglingViewController.swift       # 🆕 Interactive LDA toggle interface
│       │       │   └── LDAToggleAuthViewController.swift     # 🆕 Unified modal for all auth challenges
│       │       │                                             #     - Password verification (modes 5, 15)
│       │       │                                             #     - Password creation (mode 14)
│       │       │                                             #     - LDA consent (mode 16)
│       │       ├── MFA/                     # 🔐 MFA screens + Dashboard
│       │       │   ├── DashboardViewController.swift         # Enhanced dashboard
│       │       │   ├── CheckUserViewController.swift         # User validation
│       │       │   ├── MenuViewController.swift              # SideMenu drawer navigation
│       │       │   └── ...                                   # Other MFA screens
│       │       └── Notification/            # Notification Management System
│       │           └── GetNotificationsViewController.swift  # Server notification management
│       └── Uniken/                  # 🛡️ Enhanced REL-ID Integration
│           ├── Services/
│           │   ├── RDNAService.swift              # 🆕 Enhanced SDK wrapper
│           │   │                                  # - getDeviceAuthenticationDetails()
│           │   │                                  # - manageDeviceAuthenticationModes()
│           │   │                                  # - setPassword() for LDA toggling
│           │   │                                  # - setUserConsentForLDA() for LDA enable
│           │   └── RDNADelegateManager.swift      # Complete callback handling
│           │                                      # - onDeviceAuthManagementStatus handler
│           │                                      # - onGetPassword handler (modes 5, 14, 15)
│           │                                      # - onGetUserConsentForLDA handler (mode 16)
│           ├── Utils/                       # Helper utilities
│           │   ├── ConnectionProfileParser.swift  # Profile configuration
│           │   └── PasswordPolicyHelper.swift     # Password policy parsing
│           └── CP/                          # Connection Profile
│               └── agent_info.json          # Server configuration
│
└── 📚 Production Configuration
    ├── Podfile                  # CocoaPods dependencies
    ├── Info.plist              # App configuration
```

## 🚀 Quick Start

### Installation & Setup

```bash
# Navigate to the codelab folder
cd relid-MFA-lda-toggling

# Ensure RELID.xcframework is present in project root
ls RELID.xcframework

# Install CocoaPods dependencies (includes REL-ID SDK)
pod install

# IMPORTANT: Always use the .xcworkspace file after pod install
open relidcodelab.xcworkspace

# Build and run in Xcode
# Select target device/simulator and press Cmd+R
```

### Configure Info.plist

Ensure your `Info.plist` includes biometric authentication usage descriptions:

```xml
<key>NSFaceIDUsageDescription</key>
<string>We need Face ID to enable secure biometric authentication</string>
```

### Dependencies

This codelab uses the following CocoaPods dependencies:

- **RELID SDK** - REL-ID authentication framework
- **SideMenu** - Side drawer navigation menu
- **IQKeyboardManager** - Automatic keyboard management for text fields

### Verify LDA Toggling Features

Once the app launches, verify these LDA toggling capabilities:

1. ✅ Complete MFA flow available (prerequisite from previous codelab)
2. ✅ LDA Toggling screen accessible from SideMenu navigation
3. ✅ `getDeviceAuthenticationDetails()` API retrieves available LDA types
4. ✅ Interactive UISwitch controls for enabling/disabling authentication methods
5. ✅ `manageDeviceAuthenticationModes()` API integration with proper error handling
6. ✅ Password verification flow (challenge modes 5, 15) for authentication changes
7. ✅ LDA consent flow (challenge mode 16) for enabling biometric authentication
8. ✅ Password creation flow (challenge mode 14) for disabling LDA
9. ✅ Real-time status updates via `onDeviceAuthManagementStatus` event

## 🎓 Learning Checkpoints

### Checkpoint 1: Device Authentication Detection
- [ ] I understand how to retrieve device authentication capabilities using `getDeviceAuthenticationDetails()`
- [ ] I can parse authentication capability data (authenticationType and isConfigured)
- [ ] I know the different authentication type mappings (1=Touch ID, 2=Face ID, 4=Biometric, 9=LDA)
- [ ] I can handle devices with no LDA capabilities available
- [ ] I understand when to display LDA toggling UI based on available capabilities

### Checkpoint 2: Authentication Mode Management
- [ ] I can implement `manageDeviceAuthenticationModes()` API with proper parameters (isEnabled, authType)
- [ ] I understand the sync callback and async event pattern for this API
- [ ] I know how to handle loading states during authentication mode switching
- [ ] I can implement UISwitch controls with proper enabled/disabled state management
- [ ] I understand error handling for authentication mode management failures

### Checkpoint 3: Challenge Mode Routing for LDA Toggling
- [ ] I understand password verification challenge modes (0, 5, 15) for LDA toggling
- [ ] I can handle password creation challenge mode (14) when disabling LDA
- [ ] I understand LDA consent challenge mode (16) when enabling biometric authentication
- [ ] I know how to route users to appropriate view controllers based on challenge mode
- [ ] I can implement auto-dismissing view controllers after successful revalidation

### Checkpoint 4: Event-Driven Status Updates
- [ ] I can implement `onDeviceAuthManagementStatus` event handler
- [ ] I understand the status data structure (userID, OpMode, ldaType, status, error)
- [ ] I know how to differentiate between enable (OpMode=1) and disable (OpMode=0) operations
- [ ] I can display appropriate success/error messages based on status updates
- [ ] I understand when to refresh authentication details after status updates

### Checkpoint 5: Complete LDA Toggling Flow
- [ ] I can implement the complete Password to LDA flow:
  - Toggle ON → Password Verification (mode 5) → User Consent (mode 16) → Status Update → Biometric Enabled
- [ ] I can implement the complete LDA to Password flow:
  - Toggle OFF → Password Verification (mode 15) → Set Password (mode 14) → Status Update → Password Enabled
- [ ] I understand edge cases (network failures, user cancellation, device capability changes)
- [ ] I can implement comprehensive error handling for all toggling scenarios
- [ ] I can test LDA toggling with various device configurations

### Checkpoint 6: Production LDA Toggling Management
- [ ] I understand security best practices for authentication mode switching
- [ ] I can implement user-friendly UI with clear status indicators and feedback
- [ ] I know how to optimize performance with minimal API calls and efficient state management
- [ ] I can handle production deployment considerations for LDA toggling features
- [ ] I understand accessibility requirements for toggle interfaces

## 🔄 LDA Toggling User Flow

### Scenario 1: Enable Biometric Authentication (Password → LDA)
1. **User opens LDA Toggling screen** → `getDeviceAuthenticationDetails()` API called
2. **Available LDA types displayed** → UITableView shows authentication capabilities (e.g., Biometric Authentication)
3. **User toggles authentication ON** → `manageDeviceAuthenticationModes(true, authType)` API called
4. **Password verification initiated** → SDK triggers `onGetPassword` callback with `challengeMode = 5`
5. **Modal dialog appears** → LDAToggleAuthViewController shows in password verify mode
6. **User enters current password** → Taps "Verify" button
7. **Password verified successfully** → `setPassword()` API called, modal dismisses
8. **LDA consent required** → SDK triggers `onGetUserConsentForLDA` callback with `challengeMode = 16`
9. **Modal dialog appears** → LDAToggleAuthViewController shows in consent mode
10. **User approves biometric setup** → Taps "Enable LDA" button
11. **Biometric enrollment completed** → `setUserConsentForLDA(true)` API called
12. **Status update received** → SDK triggers `onDeviceAuthManagementStatus` event with `OpMode = 1`
13. **Success alert displayed** → "Biometric Authentication has been enabled successfully"
14. **Authentication details refreshed** → `getDeviceAuthenticationDetails()` called, UISwitch shows enabled state
15. **User can now login with biometric** → LDA toggling completed successfully

### Scenario 2: Disable Biometric Authentication (LDA → Password)
1. **User opens LDA Toggling screen** → `getDeviceAuthenticationDetails()` API called
2. **Enabled LDA types displayed** → UITableView shows configured authentication (UISwitch in ON state)
3. **User toggles authentication OFF** → `manageDeviceAuthenticationModes(false, authType)` API called
4. **Password verification initiated** → SDK triggers `onGetPassword` callback with `challengeMode = 15`
5. **Modal dialog appears** → LDAToggleAuthViewController shows in password verify mode
6. **User enters current password** → Taps "Verify" button
7. **Password verified successfully** → `setPassword()` API called, modal dismisses
8. **Password creation required** → SDK triggers `onGetPassword` callback with `challengeMode = 14`
9. **Modal dialog appears** → LDAToggleAuthViewController shows in password create mode
10. **User creates new password** → Enters password + confirmation, taps "Create Password"
11. **Password policy validation** → User enters password meeting requirements
12. **New password set** → `setPassword()` API called, modal dismisses
13. **Status update received** → SDK triggers `onDeviceAuthManagementStatus` event with `OpMode = 0`
14. **Success alert displayed** → "Biometric Authentication has been disabled successfully"
15. **Authentication details refreshed** → `getDeviceAuthenticationDetails()` called, UISwitch shows disabled state
16. **User can now login with password** → LDA toggling completed successfully

### Scenario 3: No LDA Available
1. **User opens LDA Toggling screen** → `getDeviceAuthenticationDetails()` API called
2. **No authentication capabilities returned** → Empty list or no LDA enrolled on device
3. **Empty state displayed** → "No Local Device Authentication (LDA) capabilities are available"
4. **Refresh option available** → User can retry checking device capabilities
5. **Guidance provided** → Message suggests enrolling biometrics in device settings

### Scenario 4: LDA Toggling Error Handling
1. **User toggles authentication** → `manageDeviceAuthenticationModes()` API called
2. **Network error or server issue** → API call fails or returns error code
3. **Error displayed to user** → "Failed to update authentication mode. Please try again."
4. **Loading state cleared** → UISwitch returns to previous state
5. **Retry option available** → User can attempt toggling again
6. **Status not updated** → Authentication mode remains unchanged

### Scenario 5: Direct Status Update (No Additional Challenge)
1. **User toggles authentication** → `manageDeviceAuthenticationModes()` API called
2. **No additional verification needed** → SDK returns status directly in sync callback
3. **Status update triggered** → Event handler processes management status data
4. **Success confirmation displayed** → User sees immediate feedback
5. **Authentication details refreshed** → Toggle state updated automatically

## 📚 Advanced Resources

- **REL-ID LDA Toggling Documentation**: [LDA Toggling Guide](https://developer.uniken.com/docs/lda-toggling)
- **REL-ID getDeviceAuthenticationDetails API**: [Device Authentication Details](https://developer.uniken.com/docs/getdeviceauthenticationdetails)
- **REL-ID manageDeviceAuthenticationModes API**: [Manage Authentication Modes](https://developer.uniken.com/docs/managedeviceauthenticationmodes)
- **REL-ID onDeviceAuthManagementStatus Event**: [Auth Management Status](https://developer.uniken.com/docs/ondeviceauthmanagementstatus)
- **REL-ID Password to LDA Flow**: [Enable Biometric](https://developer.uniken.com/docs/password-to-lda)
- **REL-ID LDA to Password Flow**: [Disable Biometric](https://developer.uniken.com/docs/lda-to-password)
- **iOS UISwitch Documentation**: [Toggle Implementation](https://developer.apple.com/documentation/uikit/uiswitch)
- **iOS Face ID & Touch ID**: [Local Authentication Framework](https://developer.apple.com/documentation/localauthentication)

## 💡 Pro Tips

### LDA Toggling Implementation Best Practices
1. **Check device capabilities first** - Always call `getDeviceAuthenticationDetails()` before showing toggle interface
2. **Handle authentication type mappings** - Map numeric auth types to user-friendly names (4=Biometric, 9=LDA, etc.)
3. **Provide clear user feedback** - Display loading states and success/error messages during toggling
4. **Implement proper error handling** - Handle Error Code 404 (no LDA found) and network failures gracefully
5. **Test challenge mode routing** - Ensure all challenge modes (5, 14, 15, 16) route correctly
6. **Optimize toggle interactions** - Prevent multiple simultaneous toggle operations
7. **Preserve existing authentication** - Ensure toggling doesn't disrupt current user sessions
8. **Design intuitive UI** - Use clear UISwitch controls with visible enabled/disabled states
9. **Handle edge cases** - Device capability changes, biometric removal, network interruptions
10. **Test on real devices** - Verify with actual biometric hardware (Touch ID/Face ID), not just simulators

### Integration & Development
11. **Preserve existing MFA flows** - Use callback preservation pattern to maintain non-LDA handlers
12. **Use unified modal dialogs** - Single ViewController with mode-based UI configuration for better UX
13. **Implement comprehensive logging** - Log SDK API calls, responses, and user actions for debugging
14. **Test with various device configurations** - Ensure toggling works across different devices and iOS versions
15. **Monitor user experience metrics** - Track toggling success rates and identify friction points
16. **Auto-dismiss modal dialogs** - Return users to LDA Toggling screen after challenge completion
17. **Refresh authentication details** - Always reload capabilities after successful status updates
18. **Use collapsible UI sections** - Dynamic height constraints for mode-specific elements
19. **Implement proper modal presentation** - Use .overFullScreen with semi-transparent overlay
20. **Handle password visibility toggles** - Provide eye icons for secure text entry UX

### Security & Compliance
21. **Validate authentication state** - Always verify authentication changes on server side
22. **Implement secure revalidation** - Require password verification or consent for mode changes
23. **Audit authentication changes** - Log LDA toggling events for security monitoring
24. **Handle challenge modes securely** - Ensure proper routing for verification flows (modes 5, 14, 15, 16)
25. **Test security scenarios** - Verify toggling behavior under attack scenarios and unauthorized access attempts
26. **Follow platform guidelines** - Adhere to iOS biometric authentication best practices and HIG
27. **Respect user privacy** - Never store or log biometric data, only authentication preferences
28. **Implement timeout handling** - Handle cases where users abandon revalidation flows
29. **Validate device integrity** - Ensure authentication mode changes occur on trusted devices
30. **Support graceful degradation** - Allow users to continue with alternate authentication if toggling fails

## 🔗 Key Implementation Files

### Core LDA Toggling Implementation
```swift
// RDNAService.swift - Device Authentication Details API
func getDeviceAuthenticationDetails() -> ([RDNALDACapabilities], RDNAError) {
    var capabilitiesArray: [RDNALDACapabilities] = []
    let error = rdna.getDeviceAuthenticationDetails(&capabilitiesArray)
    return (capabilitiesArray, error)
}

// RDNAService.swift - Manage Authentication Modes API
func manageDeviceAuthenticationModes(isEnabled: Bool, authType: RDNALDACapabilities) -> RDNAError {
    return rdna.manageDeviceAuthenticationModes(isEnabled, authenticationType: authType)
}

// RDNAService.swift - Set Password API (for LDA toggling)
func setPassword(_ password: String, challengeMode: RDNAChallengeOpMode) -> RDNAError {
    return rdna.setPassword(password, challengeOpMode: challengeMode)
}

// RDNAService.swift - Set User Consent for LDA API
func setUserConsentForLDA(shouldEnrollLDA: Bool, challengeMode: RDNAChallengeOpMode, authenticationType: RDNALDACapabilities) -> RDNAError {
    return rdna.setUserConsentForLDA(shouldEnrollLDA, challengeOpMode: challengeMode, authenticationType: authenticationType)
}
```

```swift
// RDNADelegateManager.swift - Callback Handlers
class RDNADelegateManager: NSObject, RDNACallbacks {
    static let shared = RDNADelegateManager()

    // Challenge mode callbacks
    var onGetPassword: ((RDNAChallengeResponse) -> Void)?
    var onGetUserConsentForLDA: ((RDNAChallengeResponse) -> Void)?
    var onDeviceAuthManagementStatus: ((RDNADeviceAuthManagementStatus) -> Void)?

    // SDK protocol implementations
    func getPassword(_ response: RDNAChallengeResponse) {
        DispatchQueue.main.async { [weak self] in
            self?.onGetPassword?(response)
        }
    }

    func getUserConsentForLDA(_ response: RDNAChallengeResponse) {
        DispatchQueue.main.async { [weak self] in
            self?.onGetUserConsentForLDA?(response)
        }
    }

    func deviceAuthManagementStatus(_ status: RDNADeviceAuthManagementStatus) {
        DispatchQueue.main.async { [weak self] in
            self?.onDeviceAuthManagementStatus?(status)
        }
    }
}
```

```swift
// LDATogglingViewController.swift - Authentication Type Mapping
private let authTypeNames: [Int: String] = [
    0: "None",
    1: "Biometric Authentication",  // RDNA_LDA_FINGERPRINT (iOS Touch ID)
    2: "Face ID",                    // RDNA_LDA_FACE (iOS Face ID)
    3: "Pattern Authentication",     // RDNA_LDA_PATTERN (Android)
    4: "Biometric Authentication",  // RDNA_LDA_SSKB_PASSWORD (Android)
    9: "Biometric Authentication",  // RDNA_DEVICE_LDA (iOS/Android)
]

// LDATogglingViewController.swift - Load Authentication Details
private func loadAuthenticationDetails() {
    showLoading(true)

    let (capabilities, error) = RDNAService.shared.getDeviceAuthenticationDetails()

    if error.longErrorCode == 0 {
        authCapabilities = capabilities
        tableView.reloadData()
        showLoading(false)
    } else {
        showLoading(false)
        showError(error.errorString ?? "Failed to load authentication details")
    }
}

// LDATogglingViewController.swift - Handle Toggle Change
@objc private func toggleValueChanged(_ sender: UISwitch) {
    guard processingAuthType == nil else { return } // Prevent multiple operations

    let capability = authCapabilities[sender.tag]
    let authType = capability
    let authTypeName = authTypeNames[Int(authType.rawValue)] ?? "Biometric Authentication"
    let newValue = sender.isOn

    print("LDATogglingViewController - Toggle change: authType=\(authType.rawValue), newValue=\(newValue)")

    processingAuthType = authType
    sender.isEnabled = false
    showLoading(true)

    let error = RDNAService.shared.manageDeviceAuthenticationModes(isEnabled: newValue, authType: authType)

    if error.longErrorCode == 0 {
        print("LDATogglingViewController - manageDeviceAuthenticationModes API call successful")
        // SDK will trigger callbacks (onGetPassword or onGetUserConsentForLDA)
        // Status update will come via onDeviceAuthManagementStatus
    } else {
        print("LDATogglingViewController - manageDeviceAuthenticationModes API error: \(error.errorString ?? "")")
        processingAuthType = nil
        sender.isOn = !sender.isOn // Revert toggle
        sender.isEnabled = true
        showLoading(false)
        showError(error.errorString ?? "Failed to update authentication mode")
    }
}

// LDATogglingViewController.swift - Handle Status Update Event
private func handleAuthManagementStatusReceived(_ status: RDNADeviceAuthManagementStatus) {
    processingAuthType = nil
    showLoading(false)

    // Re-enable all switches
    for cell in tableView.visibleCells {
        if let ldaCell = cell as? LDAToggleCell {
            ldaCell.toggleSwitch.isEnabled = true
        }
    }

    if status.error.longErrorCode != 0 {
        showError(status.error.errorString ?? "Failed to update authentication mode")
        return
    }

    if status.status.statusCode == 100 {
        let opMode = status.opMode == 1 ? "enabled" : "disabled"
        let authTypeName = authTypeNames[Int(status.ldaType.rawValue)] ?? "Biometric Authentication"

        let alert = UIAlertController(
            title: "Success",
            message: "\(authTypeName) has been \(opMode) successfully.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            self?.loadAuthenticationDetails() // Refresh after success
        })
        present(alert, animated: true)
    } else {
        showError(status.status.statusMessage ?? "Unknown error occurred")
    }
}
```

### Unified Modal Implementation for Authentication Challenges
```swift
// LDATogglingViewController.swift - Setup Event Handlers
private func setupEventHandlers() {
    // Preserve original handlers (for non-LDA toggling flows)
    originalPasswordHandler = RDNADelegateManager.shared.onGetPassword
    originalConsentHandler = RDNADelegateManager.shared.onGetUserConsentForLDA

    // Register LDA toggling-specific handlers
    RDNADelegateManager.shared.onGetPassword = { [weak self] response in
        guard let self = self else { return }

        let challengeMode = Int(response.challengeInfo.sessionInfo.sessionType.rawValue)
        let attemptsLeft = Int(response.noOfAttemptsLeft)

        print("LDATogglingViewController - Get password event received")
        print("  ChallengeMode: \(challengeMode), AttemptsLeft: \(attemptsLeft)")

        // Show unified modal for password challenges (modes 5, 14, 15)
        if challengeMode == 5 || challengeMode == 14 || challengeMode == 15 {
            self.handlePasswordChallenge(challengeMode: challengeMode, attemptsLeft: attemptsLeft, response: response)
        } else {
            // Pass to original handler for non-LDA flows
            self.originalPasswordHandler?(response)
        }
    }

    RDNADelegateManager.shared.onGetUserConsentForLDA = { [weak self] response in
        guard let self = self else { return }

        let challengeMode = Int(response.challengeInfo.sessionInfo.sessionType.rawValue)

        print("LDATogglingViewController - Get user consent for LDA event received")
        print("  ChallengeMode: \(challengeMode)")

        // Show unified modal for consent (mode 16)
        if challengeMode == 16 {
            self.handleConsentChallenge(response: response)
        } else {
            // Pass to original handler for non-LDA flows
            self.originalConsentHandler?(response)
        }
    }

    RDNADelegateManager.shared.onDeviceAuthManagementStatus = { [weak self] status in
        self?.handleAuthManagementStatusReceived(status)
    }
}

// LDATogglingViewController.swift - Show Unified Modal for Password Challenges
private func handlePasswordChallenge(challengeMode: Int, attemptsLeft: Int, response: RDNAChallengeResponse) {
    guard let userID = userID else { return }

    let error = RDNAError()
    // Extract error from response if available

    LDAToggleAuthViewController.show(
        in: self,
        challengeMode: challengeMode,
        userID: userID,
        attemptsLeft: attemptsLeft,
        passwordData: (response, error),
        onCancelled: { [weak self] in
            self?.restoreOriginalHandlers()
        }
    )
}

// LDATogglingViewController.swift - Show Unified Modal for Consent
private func handleConsentChallenge(response: RDNAChallengeResponse) {
    guard let userID = userID else { return }

    // Extract LDA capabilities from response
    let authType = response.additionalInfo.capabilities.ldaCapabilities.first ?? .RDNA_LDA_FINGERPRINT
    let error = RDNAError()

    LDAToggleAuthViewController.show(
        in: self,
        challengeMode: 16,
        userID: userID,
        attemptsLeft: 1,
        consentData: (authType, response, error),
        onCancelled: { [weak self] in
            self?.restoreOriginalHandlers()
        }
    )
}
```

### Unified Modal Authentication Dialog
```swift
// LDAToggleAuthViewController.swift - Unified Modal Implementation
class LDAToggleAuthViewController: UIViewController {

    enum LDAToggleDialogMode {
        case password           // ChallengeMode 5, 15 - Password verification
        case passwordCreate     // ChallengeMode 14 - Password creation
        case consent            // ChallengeMode 16 - LDA consent
    }

    // Dynamic UI configuration based on mode
    private func configureUI() {
        switch mode {
        case .password:
            configurePasswordMode()  // Single password field + attempts counter
        case .passwordCreate:
            configurePasswordCreateMode()  // Two password fields + policy display
        case .consent:
            configureConsentMode()  // Auth type card + info message
        }

        // Update user label with styled text
        let attributedText = NSMutableAttributedString()
        attributedText.append(NSAttributedString(string: "User: ", attributes: [
            .font: UIFont.systemFont(ofSize: 14),
            .foregroundColor: UIColor(hex: "#7f8c8d") ?? .gray
        ]))
        attributedText.append(NSAttributedString(string: userID, attributes: [
            .font: UIFont.boldSystemFont(ofSize: 14),
            .foregroundColor: UIColor(hex: "#2c3e50") ?? .black
        ]))
        userLabel.attributedText = attributedText
    }

    // Handle submit based on mode
    @IBAction func handleSubmitTapped(_ sender: UIButton) {
        print("LDAToggleAuthViewController - Submit button tapped (mode: \(mode))")
        switch mode {
        case .password:
            handlePasswordSubmit()  // Calls setPassword() for verification
        case .passwordCreate:
            handlePasswordCreateSubmit()  // Calls setPassword() for creation
        case .consent:
            handleConsentSubmit()  // Calls setUserConsentForLDA(true)
        }
    }

    // Handle cancel (sends rejection for consent mode)
    @IBAction func handleCancelTapped(_ sender: UIButton) {
        print("LDAToggleAuthViewController - Cancel button tapped")
        handleCancel()  // Calls setUserConsentForLDA(false) for consent mode
    }
}
```

## 🏛️ Architecture Highlights

This implementation showcases several production-ready patterns:

### Unified Modal Dialog Approach
- **Single ViewController** (`LDAToggleAuthViewController`) handles all three authentication challenges
- **Mode-based UI configuration** dynamically shows/hides elements using height constraints
- **Storyboard-based UI** with collapsible sections (priority-based Auto Layout)
- **Modal presentation** (`.overFullScreen`) with semi-transparent overlay for better UX

### Callback Preservation Pattern
- **Preserves original handlers** before overriding SDK callbacks
- **Restores handlers** when leaving LDA Toggling screen
- **Prevents interference** with other MFA flows in the app

### Dynamic UI Management
- **Height constraint manipulation** for collapsible sections (error, info, password fields)
- **Priority-based layout** with bypass constraints (priority 250) for smooth transitions
- **Styled attributed text** for user info and attempts counter with color coding
- **Password visibility toggles** with eye icons matching Flutter patterns

### Seamless Integration
- **IQKeyboardManager** handles keyboard automatically (no custom code needed)
- **Closure-based callbacks** instead of complex delegate chains
- **Direct SDK API calls** from ViewControllers (simple, educational pattern)

---

**🔐 Congratulations! You've mastered LDA Toggling Management with REL-ID SDK!**

*You're now equipped to implement secure, user-friendly authentication mode switching workflows with a unified modal approach. Use this knowledge to create flexible authentication experiences that allow users to seamlessly toggle between password and biometric authentication based on their preferences and device capabilities.*
