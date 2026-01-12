# REL-ID iOS Codelab: Cryptographic Data Signing

[![iOS](https://img.shields.io/badge/iOS-13.0%2B-blue.svg)](https://developer.apple.com/ios/)
[![Swift](https://img.shields.io/badge/Swift-5.0-orange.svg)](https://swift.org/)
[![REL-ID SDK](https://img.shields.io/badge/REL--ID%20SDK-Latest-green.svg)](https://developer.uniken.com/)
[![Data Signing](https://img.shields.io/badge/Data%20Signing-Enabled-orange.svg)]()
[![Biometric Auth](https://img.shields.io/badge/Biometric%20Auth-Level%204-purple.svg)]()
[![Step-up Authentication](https://img.shields.io/badge/Step--up%20Auth-Password%20Challenge-red.svg)]()

> **Codelab Advanced:** Master cryptographic data signing with REL-ID SDK authentication levels on iOS

This folder contains the source code for the solution demonstrating REL-ID Data Signing using secure cryptographic authentication with multi-level biometric and password verification on native iOS.

## 🔐 What You'll Learn

In this advanced data signing codelab, you'll master production-ready cryptographic signing patterns for iOS:

- ✅ **Data Signing API Integration**: `authenticateUserAndSignData()` API with authentication level handling
- ✅ **Authentication Level Mastery**: Understanding supported levels (0, 1, 4) and their security implications
- ✅ **Authenticator Type Selection**: NONE and IDV Server Biometric type implementations
- ✅ **Step-Up Authentication Flow**: Password challenges for Level 4 biometric verification
- ✅ **State Management**: `resetAuthenticateUserAndSignDataState()` for proper cleanup
- ✅ **Event-Driven Architecture**: Handle `onAuthenticateUserAndSignData` callbacks via delegate pattern
- ✅ **Cryptographic Result Handling**: Signature verification and display patterns
- ✅ **UIKit Storyboard UI**: Complete data signing interface with iOS design patterns

## 🎯 Learning Objectives

By completing this Data Signing codelab, you'll be able to:

1. **Implement secure data signing workflows** with proper authentication level selection on iOS
2. **Handle multi-level authentication** from basic re-auth to step-up biometric verification
3. **Build cryptographic signing interfaces** with UIKit and Storyboards
4. **Create seamless authentication flows** with password challenge modals
5. **Design secure state management** with proper cleanup and reset patterns
6. **Integrate data signing functionality** with existing MFA authentication workflows
7. **Debug authentication flows** and troubleshoot signing-related security issues on iOS

## 🏗️ Prerequisites

Before starting this codelab, ensure you've completed:

- **[REL-ID iOS MFA Codelab](https://codelab.uniken.com/codelabs/ios-mfa-activation-login-flow/index.html)** - Complete MFA implementation required
- Understanding of authentication levels and biometric verification
- Experience with UIKit, Storyboards, and iOS form handling
- Knowledge of REL-ID SDK delegate-based architecture patterns
- Familiarity with cryptographic concepts and digital signatures
- Basic understanding of authentication state management and cleanup
- Xcode 14.0+ installed with iOS 13.0+ deployment target

## 📁 Data Signing Project Structure

```
relid-data-signing/
├── 📱 Native iOS MFA + Data Signing App
│   ├── relidcodelab.xcodeproj      # Xcode project
│   ├── relidcodelab.xcworkspace    # CocoaPods workspace
│   ├── Podfile                     # CocoaPods dependencies
│   └── Frameworks/
│       └── RELID.xcframework       # REL-ID SDK framework
│
├── 📦 Data Signing Source Architecture
│   └── relidcodelab/
│       ├── Sources/
│       │   ├── Uniken/             # 🛡️ REL-ID SDK Integration Layer
│       │   │   ├── Services/       # SDK wrapper services
│       │   │   │   ├── RDNAService.swift              # Main SDK wrapper
│       │   │   │   │                                 # - authenticateUserAndSignData()
│       │   │   │   │                                 # - resetAuthenticateUserAndSignDataState()
│       │   │   │   │                                 # - setPassword() for step-up
│       │   │   │   └── RDNADelegateManager.swift     # SDK delegate callbacks
│       │   │   │                                    # - onAuthenticateUserAndSignData handler
│       │   │   │                                    # - onGetPassword handler (challengeMode=12)
│       │   │   │                                    # - Closure-based callback pattern
│       │   │   ├── Utils/          # Helper utilities
│       │   │   │   └── ConnectionProfileParser.swift # Profile configuration
│       │   │   └── CP/             # Connection Profile
│       │   │       └── agent_info.json              # Server configuration
│       │   │
│       │   └── Tutorial/           # 🔐 Data Signing Implementation
│       │       ├── Navigation/     # Simple coordinator pattern
│       │       │   └── AppCoordinator.swift         # Navigation coordinator
│       │       │                                   # - showDataSigningInput()
│       │       │                                   # - showDataSigningResult()
│       │       │                                   # - Screen-level password modal handling
│       │       ├── Screens/        # Data Signing ViewControllers
│       │       │   ├── DataSigning/                # 🆕 Data Signing Flow
│       │       │   │   ├── DataSigningInputViewController.swift      # Main signing interface
│       │       │   │   │                                            # - Form validation
│       │       │   │   │                                            # - Auth level/type pickers
│       │       │   │   │                                            # - Screen-level password callback
│       │       │   │   ├── DataSigningResultViewController.swift    # Signature results display
│       │       │   │   │                                           # - Cryptographic result cards
│       │       │   │   │                                           # - Copy signature functionality
│       │       │   │   └── PasswordChallengeModalViewController.swift # Step-up auth modal
│       │       │   │                                               # - Password input with validation
│       │       │   │                                               # - Error/status handling from getPassword
│       │       │   │                                               # - Attempts tracking
│       │       │   │                                               # - Self-managed presentation
│       │       │   └── [Other MFA Screens...]      # From MFA codelab
│       │       └── Utils/          # UI helpers
│       │           └── UIColor+Hex.swift           # Color utilities
│       │
│       ├── Storyboards/
│       │   └── Main.storyboard     # Complete UI definitions
│       │                          # - DataSigningInputViewController scene (100% UI match from RN)
│       │                          # - DataSigningResultViewController scene (100% UI match from RN)
│       │                          # - PasswordChallengeModalViewController scene (100% UI match from RN)
│       │
│       ├── Resources/
│       │   ├── Assets.xcassets    # App icons and images
│       │   └── Info.plist         # App configuration
│       │
│       ├── AppDelegate.swift      # App lifecycle
│       └── SceneDelegate.swift    # Scene management
│
└── 📚 Production Configuration
    ├── Podfile                    # CocoaPods dependencies (RELID.xcframework)
    ├── .gitignore
    └── README.md                  # This file
```

## 🚀 Quick Start

### Installation & Setup

```bash
# Navigate to the codelab folder
cd relid-codelab-ios/relid-data-signing

# Place the RELID.xcframework in Frameworks/ folder
# (Contact Uniken support for the latest framework)

# Install CocoaPods dependencies
pod install

# Open the workspace (NOT the .xcodeproj)
open relidcodelab.xcworkspace

# Build and run in Xcode
# Select target device/simulator → Product → Run (Cmd+R)
```

### Verify Data Signing Features

Once the app launches, verify these data signing capabilities:

1. ✅ Complete MFA flow available (prerequisite from previous codelab)
2. ✅ Data Signing input screen with authentication level selection
3. ✅ `authenticateUserAndSignData()` API integration with proper error handling
4. ✅ Step-up authentication flow with password challenge modal
5. ✅ Cryptographic signature generation and result display
6. ✅ State cleanup via `resetAuthenticateUserAndSignDataState()` API
7. ✅ Screen-level password callback handling (like LDA toggling pattern)
8. ✅ Error and status display on password retry scenarios

## 🔑 REL-ID Authentication Level & Type Mapping

### Official REL-ID Data Signing Authentication Mapping

> **⚠️ Critical**: Not all authentication level and type combinations are supported for data signing. Only the combinations listed below are valid - all others will cause SDK errors.

| RDNAAuthLevel | RDNAAuthenticatorType | Supported Authentication | Description |
|---------------|----------------------|-------------------------|-------------|
| `NONE` (0) | `NONE` (0) | No Authentication | No authentication required - **NOT RECOMMENDED for production** |
| `LEVEL_1_LOGGING_CREDENTIALS` (1) | `NONE` (0) | Device biometric, Device passcode, or Password | Priority: Device biometric → Device passcode → Password |
| `LEVEL_2_NA` (2) | **NOT SUPPORTED** | ❌ **SDK will error out** | Level 2 is not supported for data signing |
| `LEVEL_3_OTHER_AUTHENTICATORS` (3) | **NOT SUPPORTED** | ❌ **SDK will error out** | Level 3 is not supported for data signing |
| `LEVEL_4_STRONG_AUTHENTICATOR` (4) | `IDV_SERVER_BIOMETRIC` (1) | IDV Server Biometric | **Maximum security** - Any other authenticator type will cause SDK error |

> **🎯 Production Recommendation**: Use `LEVEL_4_STRONG_AUTHENTICATOR` with `IDV_SERVER_BIOMETRIC` for all production data signing operations requiring maximum security.

### How to Use AuthLevel and AuthenticatorType

REL-ID data signing supports three authentication modes:

#### **1. No Authentication (Level 0)** - Testing Only
```swift
authLevel: RDNAAuthLevel(rawValue: 0)!,        // NONE
authenticatorType: RDNAAuthenticatorType(rawValue: 0)!  // NONE
```
- **Use Case**: Testing environments only
- **Security**: No authentication required
- **⚠️ Warning**: Never use in production applications

#### **2. Re-Authentication (Level 1)** - Standard Documents
```swift
authLevel: RDNAAuthLevel(rawValue: 1)!,        // LEVEL_1_LOGGING_CREDENTIALS
authenticatorType: RDNAAuthenticatorType(rawValue: 0)!  // NONE
```
- **Use Case**: Standard document signing with flexible authentication
- **Security**: User logs in the same way they logged into the app
- **Authenticator Priority**: Device biometric → Device passcode → Password
- **Behavior**: REL-ID automatically selects best available authenticator

#### **3. Step-up Authentication (Level 4)** - High-Value Transactions
```swift
authLevel: RDNAAuthLevel(rawValue: 4)!,        // LEVEL_4_STRONG_AUTHENTICATOR
authenticatorType: RDNAAuthenticatorType(rawValue: 1)!  // IDV_SERVER_BIOMETRIC
```
- **Use Case**: High-value transactions, sensitive documents, compliance requirements
- **Security**: Maximum security with server-side biometric verification
- **Requirement**: Must use `IDV_SERVER_BIOMETRIC` - other types will cause errors
- **Behavior**: Forces strong biometric authentication regardless of user's enrolled authenticators
- **Flow**: Password challenge (challengeMode=12) → Biometric verification

## 🎓 Learning Checkpoints

### Checkpoint 1: Authentication Level & Type Understanding
- [ ] I understand the 3 supported authentication levels for data signing (0, 1, 4)
- [ ] I know why levels 2 and 3 are NOT SUPPORTED and will cause SDK errors
- [ ] I can correctly pair authentication levels with their required authenticator types
- [ ] I understand the security implications of each authentication level
- [ ] I can choose appropriate levels based on document sensitivity and compliance needs

### Checkpoint 2: Data Signing API Integration
- [ ] I can implement `authenticateUserAndSignData()` API with proper parameter handling
- [ ] I understand the sync response pattern (RDNAError) and error handling requirements
- [ ] I know how to handle the `onAuthenticateUserAndSignData` callback via RDNADelegateManager
- [ ] I can implement proper input validation for payload, reason, and authentication parameters
- [ ] I understand the cryptographic signature response format (RDNADataSigningDetails)

### Checkpoint 3: Step-Up Authentication Flow
- [ ] I can handle `onGetPassword` events with challengeMode=12 at screen level
- [ ] I understand when and why password challenges are presented to users
- [ ] I can implement password challenge modals with proper security considerations
- [ ] I know how to handle authentication failures and retry logic during step-up flows
- [ ] I can display error/status from getPassword callback on modal retry
- [ ] I can debug step-up authentication issues and identify failure points

### Checkpoint 4: State Management & Reset Patterns
- [ ] I can implement `resetAuthenticateUserAndSignDataState()` API for proper cleanup
- [ ] I understand when to call reset API (cancellation only - not on result screen)
- [ ] I know how to manage form state and modal visibility during signing flows
- [ ] I can handle state transitions between input, authentication, and result screens
- [ ] I can implement callback preservation pattern for screen-level event handling

### Checkpoint 5: Production Security & Error Handling
- [ ] I understand security best practices for iOS data signing implementations
- [ ] I can implement comprehensive error handling (check error first, then status)
- [ ] I know how to handle unsupported authentication combinations gracefully
- [ ] I can optimize user experience with loading states and clear status messaging
- [ ] I understand compliance and audit requirements for cryptographic data signing

## 🔄 Data Signing User Flow

### Scenario 1: Standard Data Signing with Level 1 (Re-Authentication)
1. **User enters DataSigningInputViewController** → Selects Level 1 authentication via picker
2. **User fills payload and reason** → Enters document data and signing purpose in text fields
3. **User taps "Sign Data"** → `authenticateUserAndSignData()` API called with Level 1
4. **Authentication prompt appears** → Device biometric/passcode/password (automatic selection)
5. **User completes authentication** → SDK processes biometric/credential verification
6. **Signing completed** → SDK triggers `onAuthenticateUserAndSignData` delegate callback
7. **Results displayed** → Navigation to DataSigningResultViewController with signature
8. **User reviews signature** → Cryptographic signature, ID, and metadata displayed in cards
9. **User taps "Sign Another Document"** → Navigate back to input screen (no reset call)
10. **Clean state achieved** → Return to input screen for new signing operation

### Scenario 2: High-Security Signing with Level 4 (Step-up Biometric)
1. **User enters DataSigningInputViewController** → Selects Level 4 authentication via picker
2. **User fills high-value payload** → Enters sensitive document data and compliance reason
3. **User taps "Sign Data"** → `authenticateUserAndSignData()` API called with Level 4 + IDV Server Biometric
4. **Step-up authentication initiated** → SDK triggers `onGetPassword` delegate with challengeMode=12
5. **Screen-level handler intercepts** → `handleGetPasswordForDataSigning()` checks mode=12
6. **Password challenge modal appears** → PasswordChallengeModalViewController presents itself
7. **User enters password** → `setPassword()` API called for step-up verification
8. **Biometric prompt triggered** → Server-side biometric authentication required
9. **User completes biometric** → Face ID/Touch ID verification with maximum security
10. **Signing completed** → SDK triggers `onAuthenticateUserAndSignData` delegate callback
11. **Secure results displayed** → High-security signature with audit trail information

### Scenario 3: Password Retry During Step-up Challenge (Wrong Password)
1. **User initiates Level 4 signing** → High-security document signing request
2. **First password modal appears** → User enters incorrect password
3. **SDK calls onGetPassword AGAIN** → challengeMode=12, attemptsLeft=2, status.statusCode=102
4. **Existing modal dismissed** → `presentPasswordChallengeModal()` detects modal already presented
5. **New modal presents immediately** → With updated error/status from getPassword callback
6. **viewDidAppear triggers** → `displayGetPasswordError()` shows alert with status message
7. **User sees error alert** → "Invalid Password provided. Please try again."
8. **User enters correct password** → Password verified for step-up authorization
9. **Biometric authentication proceeds** → Server-side biometric verification initiated
10. **Authentication successful** → Maximum security verification completed
11. **Document signed cryptographically** → Secure signature generation with audit trail

### Scenario 4: User Cancels Password Challenge
1. **Password challenge modal appears** → User sees password input with cancel option
2. **User taps "Cancel"** → Triggers `cancelButtonTapped()` action
3. **Reset state called** → `resetAuthenticateUserAndSignDataState()` executed
4. **Modal dismisses** → `onCancelled` closure called
5. **Loading state reset** → Sign Data button returns to normal state
6. **User can retry** → Back at input screen, ready for new attempt

### Scenario 5: Error Handling (Unsupported Combinations, Network Issues)
1. **User selects invalid combination** → e.g., Level 2 or Level 4 with wrong authenticator type
2. **Validation error displayed** → Clear alert message about unsupported authentication combination
3. **User corrects selection** → Guided to valid Level 1 or Level 4 + IDV Server Biometric
4. **Network error during signing** → Connection failure during authentication or signing
5. **Error dialog with details** → Error code and message displayed to user
6. **No automatic reset** → State preserved for retry (only cancel resets)
7. **User retry or cancel** → Option to retry with same parameters or cancel operation
8. **Graceful recovery** → Clear feedback and ability to retry or cancel

## 💡 Pro Tips

### iOS Data Signing Implementation Best Practices
1. **Validate authentication combinations** - Always check Level + Authenticator Type compatibility before API calls
2. **Handle step-up authentication gracefully** - Provide clear user guidance during password challenges
3. **Implement screen-level callback handling** - Use callback preservation pattern like LDA toggling
4. **Check error before status** - Always check `error.longErrorCode` first, then `status.statusCode`
5. **Reset only on cancel** - Call `resetAuthenticateUserAndSignDataState()` only when user cancels, not on result screen
6. **Display getPassword errors/status** - Show error/status from getPassword callback in modal (retry scenarios)
7. **Dismiss and re-present modal** - Handle retry by dismissing existing modal and showing new one
8. **Use viewDidAppear for alerts** - Show alerts after modal is fully presented, not in viewDidLoad
9. **Secure sensitive data display** - Never log or expose signing payloads or passwords
10. **Test all authentication paths** - Verify Level 1 flexible auth and Level 4 step-up flows

### iOS-Specific Security & Best Practices
11. **Use UIKit best practices** - Follow iOS Human Interface Guidelines for auth flows
12. **Handle keyboard properly** - Auto-focus password field, dismiss on tap outside
13. **Provide visual feedback** - Loading indicators, button states, password visibility toggles
14. **Match RN UI exactly** - Ensure iOS UI matches React Native implementation (100% parity)
15. **Use Storyboards efficiently** - Complete XML generation, not just instructions
16. **Implement proper constraints** - Unique IDs, responsive layouts for all device sizes
17. **Follow iOS security guidelines** - Keychain for sensitive data, proper memory management

### Security & Compliance
18. **Audit signing operations** - Log signing attempts and results for security monitoring
19. **Enforce document classification** - Match authentication levels to document sensitivity
20. **Validate signature integrity** - Verify cryptographic signatures before displaying results
21. **Implement rate limiting awareness** - Handle authentication attempt limits gracefully

## 🔗 Key Implementation Files

### Core Data Signing API Implementation

**RDNAService.swift** - Data Signing API Wrapper
```swift
import RELID

class RDNAService {
    static let shared = RDNAService()
    private let rdna = RDNA.sharedInstance()

    /// Authenticate user and sign data with specified authentication level
    /// - Parameters:
    ///   - payload: Data to be signed
    ///   - authLevel: Authentication level (0, 1, or 4)
    ///   - authenticatorType: Authenticator type (0 for NONE, 1 for IDV Server Biometric)
    ///   - reason: Reason for signing
    /// - Returns: RDNAError with error information
    func authenticateUserAndSignData(
        payload: String,
        authLevel: RDNAAuthLevel,
        authenticatorType: RDNAAuthenticatorType,
        reason: String
    ) -> RDNAError {
        print("RDNAService - Authenticating user and signing data")
        print("  Payload: \(payload)")
        print("  Auth Level: \(authLevel.rawValue)")
        print("  Authenticator Type: \(authenticatorType.rawValue)")
        print("  Reason: \(reason)")

        let error = rdna.authenticateUserAndSignData(
            payload,
            authLevel: authLevel,
            authenticatorType: authenticatorType,
            reason: reason
        )

        if error.longErrorCode == 0 {
            print("RDNAService - AuthenticateUserAndSignData request successful")
            print("  Awaiting getPassword callback with challengeMode=12")
        } else {
            print("RDNAService - AuthenticateUserAndSignData request failed")
            print("  Error Code: \(error.longErrorCode)")
            print("  Error Message: \(error.errorString ?? "Unknown error")")
        }

        return error
    }

    /// Reset data signing state - call only on cancellation
    /// - Returns: RDNAError with error information
    func resetAuthenticateUserAndSignDataState() -> RDNAError {
        print("RDNAService - Resetting data signing state")

        let error = rdna.resetAuthenticateUserAndSignDataState()

        if error.longErrorCode == 0 {
            print("RDNAService - State reset successfully")
        } else {
            print("RDNAService - State reset failed: \(error.errorString ?? "Unknown error")")
        }

        return error
    }

    /// Set password for step-up authentication (challengeMode=12)
    /// - Parameters:
    ///   - password: User password
    ///   - challengeMode: Challenge mode (should be 12 for data signing)
    /// - Returns: RDNAError with error information
    func setPassword(_ password: String, challengeMode: RDNAChallengeOpMode) -> RDNAError {
        print("RDNAService - Setting password for challengeMode: \(challengeMode.rawValue)")

        let error = rdna.setPassword(password, challengeMode: challengeMode)

        if error.longErrorCode == 0 {
            print("RDNAService - Password set successfully")
        } else {
            print("RDNAService - setPassword failed: \(error.errorString ?? "Unknown error")")
        }

        return error
    }
}
```

**RDNADelegateManager.swift** - Delegate Callback Handler
```swift
import RELID

class RDNADelegateManager: NSObject, RDNACallbacks {
    static let shared = RDNADelegateManager()

    // MARK: - Closure Properties (Screen-level handlers)

    /// Data signing result callback
    /// Triggered when signing completes (success or failure)
    var onAuthenticateUserAndSignData: ((RDNADataSigningDetails, RDNARequestStatus, RDNAError) -> Void)?

    /// Password challenge callback (challengeMode=12 for data signing)
    /// Handled at screen level - preserved/restored by each screen
    var onGetPassword: ((_ userID: String, _ challengeMode: RDNAChallengeOpMode, _ attemptsLeft: Int, _ response: RDNAChallengeResponse, _ error: RDNAError) -> Void)?

    // MARK: - RDNACallbacks Protocol Implementation

    func onAuthenticateUserAndSignData(
        _ dataSigningDetails: RDNADataSigningDetails,
        status: RDNARequestStatus,
        error: RDNAError
    ) {
        print("RDNADelegateManager - onAuthenticateUserAndSignData callback received")
        print("  Error Code: \(error.longErrorCode)")
        print("  Status Code: \(status.statusCode)")

        DispatchQueue.main.async { [weak self] in
            self?.onAuthenticateUserAndSignData?(dataSigningDetails, status, error)
        }
    }

    func getPassword(
        _ userID: String,
        challengeMode: RDNAChallengeOpMode,
        attemptsLeft: Int,
        response: RDNAChallengeResponse,
        error: RDNAError
    ) {
        print("RDNADelegateManager - getPassword callback received")
        print("  ChallengeMode: \(challengeMode.rawValue)")
        print("  AttemptsLeft: \(attemptsLeft)")

        DispatchQueue.main.async { [weak self] in
            self?.onGetPassword?(userID, challengeMode, attemptsLeft, response, error)
        }
    }

    // ... 35+ other protocol methods (stubs)
}
```

### Event Handler Implementation (Screen-Level)

**DataSigningInputViewController.swift** - Callback Preservation Pattern
```swift
class DataSigningInputViewController: UIViewController {

    // Preserved original password handler (callback preservation pattern)
    private var originalPasswordHandler: ((_ userID: String, _ challengeMode: RDNAChallengeOpMode, _ attemptsLeft: Int, _ response: RDNAChallengeResponse, _ error: RDNAError) -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupEventHandlers()
    }

    deinit {
        cleanupEventHandlers()
    }

    private func setupEventHandlers() {
        print("DataSigningInputViewController - Setting up event handlers")

        let delegateManager = RDNADelegateManager.shared

        // Preserve original password handler
        originalPasswordHandler = delegateManager.onGetPassword

        // Register for data signing result callback
        delegateManager.onAuthenticateUserAndSignData = { [weak self] dataSigningDetails, status, error in
            self?.handleSigningResult(dataSigningDetails: dataSigningDetails, status: status, error: error)
        }

        // Register for password challenge with callback preservation
        delegateManager.onGetPassword = { [weak self] userID, challengeMode, attemptsLeft, response, error in
            self?.handleGetPasswordForDataSigning(userID: userID, challengeMode: challengeMode, attemptsLeft: attemptsLeft, response: response, error: error)
        }
    }

    private func cleanupEventHandlers() {
        print("DataSigningInputViewController - Cleaning up event handlers")

        let delegateManager = RDNADelegateManager.shared

        // Clear our handler
        delegateManager.onAuthenticateUserAndSignData = nil

        // Restore preserved password handler
        delegateManager.onGetPassword = originalPasswordHandler
    }

    private func handleGetPasswordForDataSigning(userID: String, challengeMode: RDNAChallengeOpMode, attemptsLeft: Int, response: RDNAChallengeResponse, error: RDNAError) {
        let mode = Int(challengeMode.rawValue)

        // Only handle data signing password mode (12)
        if mode == 12 {
            print("DataSigningInputViewController - Handling challengeMode 12 for data signing")
            presentPasswordChallengeModal(userID: userID, attemptsLeft: Int32(attemptsLeft), response: response, error: error)
        } else {
            // Other challengeModes: call preserved original handler
            originalPasswordHandler?(userID, challengeMode, attemptsLeft, response, error)
        }
    }

    private func handleSigningResult(dataSigningDetails: RDNADataSigningDetails, status: RDNARequestStatus, error: RDNAError) {
        isLoading = false

        // Check error first (priority over status)
        if error.longErrorCode != 0 {
            print("DataSigningInputViewController - Data signing failed (error)")
            showAlert(title: "Signing Failed", message: error.errorString ?? "An error occurred")
            return
        }

        // No error - check status
        if status.statusCode == 100 {
            // Success - navigate to result screen
            print("DataSigningInputViewController - Data signing successful!")
            AppCoordinator.shared.showDataSigningResult(dataSigningDetails: dataSigningDetails)
        } else {
            // Status is not 100 - show status message
            print("DataSigningInputViewController - Data signing failed (status)")
            showAlert(title: "Signing Failed", message: status.statusMessage ?? "Failed with status \(status.statusCode)")
        }
    }
}
```

### Password Challenge Modal Implementation

**PasswordChallengeModalViewController.swift** - Self-Managed Modal
```swift
class PasswordChallengeModalViewController: UIViewController {

    // Modal data (from getPassword callback)
    var userID: String!
    var attemptsLeft: Int32 = 3
    var challengeMode: RDNAChallengeOpMode = RDNAChallengeOpMode(rawValue: 12)!
    var response: RDNAChallengeResponse!
    var getPasswordError: RDNAError!
    var onCancelled: (() -> Void)?

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        // Display error/status alert after view is fully presented
        displayGetPasswordError()
    }

    private func displayGetPasswordError() {
        // Check error first (priority over status)
        if getPasswordError.longErrorCode != 0 {
            let errorMessage = "\(getPasswordError.errorString ?? "Authentication failed") (Code: \(getPasswordError.longErrorCode))"
            showAlert(title: "Authentication Error", message: errorMessage)
            return
        }

        // No error - check status from response
        if let status = response?.status {
            if status.statusCode != 100 {
                let statusMessage = status.statusMessage ?? "Authentication failed with status code \(status.statusCode)"
                showAlert(title: "Authentication Failed", message: statusMessage)
            }
        }
    }

    @IBAction func cancelButtonTapped(_ sender: UIButton) {
        print("PasswordChallengeModalViewController - Cancel button tapped")

        // Reset data signing state in SDK
        let error = RDNAService.shared.resetAuthenticateUserAndSignDataState()

        if error.longErrorCode != 0 {
            print("PasswordChallengeModalViewController - Warning: Failed to reset state")
        } else {
            print("PasswordChallengeModalViewController - State reset successfully")
        }

        // Dismiss modal
        passwordTextField.resignFirstResponder()
        dismiss(animated: true) {
            self.onCancelled?()
        }
    }

    @IBAction func authenticateButtonTapped(_ sender: UIButton) {
        let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPassword.isEmpty else {
            showAlert(title: "Invalid Input", message: "Please enter your password")
            return
        }

        isSubmitting = true
        passwordTextField.resignFirstResponder()

        // Call SDK setPassword
        let error = RDNAService.shared.setPassword(trimmedPassword, challengeMode: challengeMode)

        if error.longErrorCode != 0 {
            // setPassword failed - show error in modal
            isSubmitting = false
            showAlert(title: "Error", message: "Failed to submit password: \(error.errorString)")
        } else {
            // Success - dismiss modal (parent will receive SDK result)
            dismiss(animated: true)
        }
    }

    /// Static factory method - Self-managed presentation
    static func show(
        in parentViewController: UIViewController,
        userID: String,
        attemptsLeft: Int32,
        response: RDNAChallengeResponse,
        error: RDNAError,
        onCancelled: (() -> Void)? = nil
    ) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let vc = storyboard.instantiateViewController(withIdentifier: "PasswordChallengeModalViewController") as? PasswordChallengeModalViewController else {
            return
        }

        // Configure before presenting
        vc.userID = userID
        vc.attemptsLeft = attemptsLeft
        vc.challengeMode = RDNAChallengeOpMode(rawValue: 12)!
        vc.response = response
        vc.getPasswordError = error
        vc.onCancelled = onCancelled

        // Present modally
        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve
        parentViewController.present(vc, animated: true)
    }
}
```

### Result Handling Implementation

**DataSigningResultViewController.swift** - Display Results
```swift
class DataSigningResultViewController: UIViewController {

    var dataSigningDetails: RDNADataSigningDetails!

    override func viewDidLoad() {
        super.viewDidLoad()
        prepareResultItems()
        displayResults()
    }

    private func prepareResultItems() {
        resultItems = [
            (name: "Data Payload", value: dataSigningDetails.dataPayload ?? "N/A", isSignature: false),
            (name: "Payload Signature", value: dataSigningDetails.payloadSignature ?? "N/A", isSignature: true),
            (name: "Signature ID", value: dataSigningDetails.dataSignatureID ?? "N/A", isSignature: false),
            (name: "Authentication Level", value: getAuthLevelName(dataSigningDetails.authLevel), isSignature: false),
            (name: "Authenticator Type", value: getAuthenticatorTypeName(dataSigningDetails.authenticatorType), isSignature: false),
            (name: "Signing Reason", value: dataSigningDetails.reason ?? "N/A", isSignature: false)
        ]
    }

    @IBAction func signAnotherButtonTapped(_ sender: UIButton) {
        // Navigate back to input screen (no need to reset state)
        print("DataSigningResultViewController - Navigating back to input screen")
        AppCoordinator.shared.showDataSigningInput()
    }
}
```

## 📊 Data Signing Result Details

After successful signing, the SDK returns `RDNADataSigningDetails` with these properties:

```swift
struct RDNADataSigningDetails {
    var dataPayload: String?           // Original payload that was signed
    var payloadSignature: String?      // Cryptographic signature (Base64 encoded)
    var dataSignatureID: String?       // Unique signature identifier
    var authLevel: RDNAAuthLevel       // Authentication level used (0, 1, or 4)
    var authenticatorType: RDNAAuthenticatorType  // Authenticator type used
    var reason: String?                // Reason for signing
    var dataPayloadLength: Int         // Length of payload
    var status: RDNARequestStatus      // Request status
}
```

## 🔒 Security Considerations

### Password Handling
- ✅ Use secure text entry for password fields
- ✅ Clear password from memory after use
- ✅ Never log or print passwords
- ✅ Validate password before sending to SDK

### State Management
- ✅ Reset state only on cancellation
- ✅ Preserve state on errors for retry
- ✅ Clean up event handlers in deinit
- ✅ Use weak self in closures to prevent retain cycles

### UI Security
- ✅ Hide sensitive data during app backgrounding
- ✅ Clear sensitive data from UI on navigation
- ✅ Use secure coding practices (no force unwraps on sensitive data)
- ✅ Validate all user inputs before processing


---

**🔐 Congratulations! You've mastered Cryptographic Data Signing with REL-ID SDK!**

*You're now equipped to implement secure, production-ready data signing workflows with multi-level authentication. Use this knowledge to create robust signing experiences that provide maximum security while maintaining excellent user experience during document authorization and high-value transaction scenarios.*
