//
//  RDNADelegateManager.swift
//  relidcodelab
//
//  Transformation Notes:
//  - Complete implementation of RDNACallbacks protocol (51 methods total)
//  - 3 initialize-related methods with full implementation and closure dispatch
//  - 48 remaining methods as empty stubs for relid-initialize codelab scope
//  - All parameter types extracted from SDK headers (RDNA.h, RDNAStruct.h)
//  - Swift naming conventions applied per NS_SWIFT_NAME macros
//  - Main thread dispatch for UI-related callbacks
//

import Foundation
import RELID

/// Singleton manager that implements the RDNACallbacks protocol
/// Handles all SDK callbacks with closure-based callback dispatching
class RDNADelegateManager: NSObject, RDNACallbacks {

    // MARK: - Singleton

    static let shared = RDNADelegateManager()

    private override init() {
        super.init()
    }

    // MARK: - Initialize Callback Closures

    /// Closure invoked during SDK initialization progress updates
    var onInitializeProgress: ((RDNAInitProgressStatus) -> Void)?

    /// Closure invoked when SDK initialization encounters an error
    var onInitializeError: ((RDNAError) -> Void)?

    /// Closure invoked when SDK initialization completes successfully
    var onInitialized: ((RDNAChallengeResponse) -> Void)?

    // MARK: - MTD Callback Closures

    /// Closure invoked when non-critical threats detected (user consent required)
    /// MTD-SPECIFIC: User can choose to proceed or exit
    var onUserConsentThreats: (([RDNAThreat]) -> Void)?

    /// Closure invoked when critical threats detected (immediate termination required)
    /// MTD-SPECIFIC: App must exit
    var onTerminateWithThreats: (([RDNAThreat]) -> Void)?

    // MARK: - MFA Callback Closures

    /// Closure invoked when SDK requests username
    /// MFA-SPECIFIC: Navigate to CheckUserScreen
    var onGetUser: ((_ userNames: [String], _ recentlyLoggedInUser: String, _ response: RDNAChallengeResponse, _ error: RDNAError) -> Void)?

    /// Closure invoked when SDK requests activation code
    /// MFA-SPECIFIC: Navigate to ActivationCodeScreen
    var onGetActivationCode: ((_ userID: String, _ verificationKey: String, _ attemptsLeft: Int, _ response: RDNAChallengeResponse, _ error: RDNAError) -> Void)?

    /// Closure invoked when SDK provides activation method options
    /// MFA-SPECIFIC: Navigate to activation options screen
    var onActivateUserOptions: ((_ userID: String, _ options: [String], _ info: [RDNAChallengeInfo]) -> Void)?

    /// Closure invoked when SDK requests password
    /// MFA-SPECIFIC: Navigate to SetPasswordScreen or VerifyPasswordScreen based on challengeMode
    var onGetPassword: ((_ userID: String, _ challengeMode: RDNAChallengeOpMode, _ attemptsLeft: Int, _ response: RDNAChallengeResponse, _ error: RDNAError) -> Void)?

    /// Closure invoked when SDK requests LDA consent
    /// MFA-SPECIFIC: Navigate to UserLDAConsentScreen
    var onGetUserConsentForLDA: ((_ userID: String, _ challengeMode: RDNAChallengeOpMode, _ authenticationType: RDNALDACapabilities, _ response: RDNAChallengeResponse, _ error: RDNAError) -> Void)?

    /// Closure invoked when SDK requests device name

    /// Closure invoked when user successfully logs in
    /// MFA-SPECIFIC: Navigate to DashboardScreen
    var onUserLoggedIn: ((_ userID: String, _ response: RDNAChallengeResponse, _ error: RDNAError) -> Void)?

    /// Closure invoked when user logs off
    /// MFA-SPECIFIC: Navigate back to TutorialHomeScreen
    var onUserLoggedOff: ((_ response: RDNAChallengeResponse, _ error: RDNAError) -> Void)?

    /// Closure invoked when credentials are available for update
    /// MFA-UPDATE-PASSWORD-SPECIFIC: Store available credentials to show/hide Update Password menu
    var onCredentialsAvailableForUpdate: ((_ userID: String, _ options: [String], _ error: RDNAError) -> Void)?

    /// Closure invoked when password update credentials response is received
    /// MFA-UPDATE-PASSWORD-SPECIFIC: Handle password update result in UpdatePasswordViewController
    var onUpdateCredentialResponse: ((_ userID: String, _ credType: String, _ status: RDNARequestStatus, _ error: RDNAError) -> Void)?

    // MARK: - Session Management Callback Closures (MFA-SESSION-SPECIFIC!)

    /// Closure invoked when hard session timeout occurs (mandatory timeout)
    /// MFA-SESSION-SPECIFIC: Show timeout alert, user must acknowledge
    /// - Parameter message: Timeout message string
    var onSessionTimeout: ((_ message: String) -> Void)?

    /// Closure invoked when idle session timeout warning occurs
    /// MFA-SESSION-SPECIFIC: Show timeout warning alert with extend option
    /// - Parameters:
    ///   - userID: Current user ID
    ///   - message: Warning message
    ///   - timeLeftInSeconds: Time remaining before timeout
    ///   - sessionCanBeExtended: 1 if extension allowed, 0 if not
    ///   - info: General session info (sessionType, currentWorkFlow)
    var onSessionTimeOutNotification: ((_ userID: String, _ message: String, _ timeLeftInSeconds: Int, _ sessionCanBeExtended: Int, _ info: RDNAGeneralInfo) -> Void)?

    /// Closure invoked with result of session extension request
    /// MFA-SESSION-SPECIFIC: Update UI based on extension success/failure
    /// - Parameters:
    ///   - userID: Current user ID
    ///   - info: General session info
    ///   - status: Request status (statusCode 100 = success)
    ///   - error: Error info (longErrorCode 0 = success)
    var onSessionExtensionResponse: ((_ userID: String, _ info: RDNAGeneralInfo, _ status: RDNARequestStatus, _ error: RDNAError) -> Void)?

    // MARK: - Additional Device Activation Callback Closures (MFA-ADDITIONAL-DEVICE-SPECIFIC!)

    /// Closure invoked when new device activation is needed via REL-ID Verify
    /// MFA-ADDITIONAL-DEVICE-SPECIFIC: Navigate to VerifyAuthScreen
    /// - Parameters:
    ///   - userID: User ID attempting activation
    ///   - options: Device activation options (typically ["REL-ID Verify"])
    ///   - info: Challenge info configured in backend
    var onAddNewDeviceOptions: ((_ userID: String, _ options: [String], _ info: [RDNAChallengeInfo]) -> Void)?

    // MARK: - Notification Management Callback Closures (MFA-ADDITIONAL-DEVICE-SPECIFIC!)

    /// Closure invoked with notifications retrieved from server
    /// MFA-ADDITIONAL-DEVICE-SPECIFIC: Update GetNotificationsScreen UI
    /// - Parameter status: Status containing notification array and metadata
    var onGetNotifications: ((RDNAStatusGetNotifications) -> Void)?

    /// Closure invoked after notification update request
    /// MFA-ADDITIONAL-DEVICE-SPECIFIC: Show update result in GetNotificationsScreen
    /// - Parameter status: Status containing update result and metadata
    var onUpdateNotification: ((RDNAStatusUpdateNotification) -> Void)?

    /// Closure invoked with notification history retrieved from server
    /// MFA-NOTIFICATION-HISTORY-SPECIFIC: Update NotificationHistoryScreen UI
    /// - Parameter status: Status containing notification history array and metadata
    var onGetNotificationsHistory: ((RDNAStatusGetNotificationHistory) -> Void)?

    // MARK: - Device Management Callback Closures (DEVICE-MANAGEMENT-SPECIFIC!)

    /// Closure invoked with registered device details from server
    /// DEVICE-MANAGEMENT-SPECIFIC: Update DeviceManagementViewController with device list
    /// - Parameter status: Status containing device array, cooling period info, and metadata
    var onGetRegistredDeviceDetails: ((RDNAStatusGetRegisteredDeviceDetails) -> Void)?

    /// Closure invoked after device update (rename/delete) request
    /// DEVICE-MANAGEMENT-SPECIFIC: Show update result in DeviceDetailViewController
    /// - Parameter status: Status containing update result (statusCode 100 = success, 146 = cooling period)
    var onUpdateDeviceDetails: ((RDNAStatusUpdateDeviceDetails) -> Void)?

    // MARK: - LDA Management Callback Closures (MFA-LDA-TOGGLING-SPECIFIC!)

    /// Closure invoked when device authentication management status is received
    /// MFA-LDA-TOGGLING-SPECIFIC: Update LDATogglingViewController UI with toggle result
    /// - Parameters:
    ///   - userID: User ID who performed the operation
    ///   - isAuthTypeEnabled: true if LDA was enabled, false if disabled
    ///   - authenticationType: The LDA type that was toggled (RDNALDACapabilities enum)
    ///   - status: Request status (statusCode 100 = success)
    ///   - error: Error info (longErrorCode 0 = success, 217 = user cancelled consent)
    var onDeviceAuthManagementStatus: ((_ userID: String, _ isAuthTypeEnabled: Bool, _ authenticationType: RDNALDACapabilities, _ status: RDNARequestStatus, _ error: RDNAError) -> Void)?

    // MARK: - Data Signing Callback Closures (DATA-SIGNING-SPECIFIC!)

    /// Closure invoked when data signing operation completes
    /// DATA-SIGNING-SPECIFIC: Display signature result in DataSigningResultViewController
    /// - Parameters:
    ///   - dataSigningDetails: Signed data details containing:
    ///     * dataPayload: Original payload that was signed
    ///     * payloadSignature: Digital signature of the payload
    ///     * dataSignatureID: Unique signature identifier
    ///     * authLevel: Authentication level used (RDNAAuthLevel)
    ///     * authenticatorType: Authenticator type used (RDNAAuthenticatorType)
    ///     * reason: Reason for signing
    ///   - status: Request status (statusCode 100 = success)
    ///   - error: Error info (longErrorCode 0 = success)
    var onAuthenticateUserAndSignData: ((_ dataSigningDetails: RDNADataSigningDetails, _ status: RDNARequestStatus, _ error: RDNAError) -> Void)?

    // MARK: - Internationalization Callback Closures (INTERNATIONALIZATION-SPECIFIC!)

    /// Closure invoked when SDK language is changed
    /// INTERNATIONALIZATION-SPECIFIC: Update LanguageManager state and UI
    /// - Parameters:
    ///   - localeCode: New language locale code (e.g., "en-US", "ar-SA", "hi-IN")
    ///   - localeName: Display name of the language (e.g., "English", "Arabic")
    ///   - languageDirection: Text direction (LTR, RTL, etc.)
    ///   - supportedLanguages: Updated array of all supported languages with metadata
    ///   - appMessages: Dictionary of localized app-specific messages/error codes
    ///   - status: Request status (statusCode 100 or 0 = success)
    ///   - error: Error info (longErrorCode 0 = success)
    var onSetLanguageResponse: ((_ localeCode: String, _ localeName: String, _ languageDirection: RDNALanguageDirection, _ supportedLanguages: [RDNASupportedLanguage], _ appMessages: [String: String], _ status: RDNARequestStatus, _ error: RDNAError) -> Void)?

    // MARK: - RDNACallbacks Protocol Implementation

    // MARK: Initialize Methods (Active Implementation)

    func onInitializeError(_ error: RDNAError) {
        DispatchQueue.main.async { [weak self] in
            self?.onInitializeError?(error)
        }
    }

    func onInitialized(_ response: RDNAChallengeResponse) {
        DispatchQueue.main.async { [weak self] in
            self?.onInitialized?(response)
        }
    }

    func onInitializeProgress(_ state: RDNAInitProgressStatus) {
        DispatchQueue.main.async { [weak self] in
            self?.onInitializeProgress?(state)
        }
    }

    // MARK: User Authentication Methods (MFA-SPECIFIC - Active Implementation)

    func getUser(_ userNames: [String], recentlyLoggedInUser: String, response: RDNAChallengeResponse, error: RDNAError) {
        // MFA-SPECIFIC: SDK requests username input
        DispatchQueue.main.async { [weak self] in
            self?.onGetUser?(userNames, recentlyLoggedInUser, response, error)
        }
    }

    func getActivationCode(_ userID: String, verificationKey: String, attemptsLeft: Int32, response: RDNAChallengeResponse, error: RDNAError) {
        // MFA-SPECIFIC: SDK requests activation code input
        DispatchQueue.main.async { [weak self] in
            self?.onGetActivationCode?(userID, verificationKey, Int(attemptsLeft), response, error)
        }
    }

    func activateUserOptions(_ userID: String, options: [String], info: [RDNAChallengeInfo]) {
        // MFA-SPECIFIC: SDK provides activation method options
        DispatchQueue.main.async { [weak self] in
            self?.onActivateUserOptions?(userID, options, info)
        }
    }

    func getPassword(_ userID: String, challenge mode: RDNAChallengeOpMode, attemptsLeft: Int32, response: RDNAChallengeResponse, error: RDNAError) {
        // MFA-SPECIFIC: SDK requests password input
        // challengeMode indicates SET (creation) or VERIFY (verification)
        DispatchQueue.main.async { [weak self] in
            self?.onGetPassword?(userID, mode, Int(attemptsLeft), response, error)
        }
    }

    func getUserConsentForLDA(userID: String, challengeMode: RDNAChallengeOpMode, authenticationType: RDNALDACapabilities, response: RDNAChallengeResponse, error: RDNAError) {
        // MFA-SPECIFIC: SDK requests LDA (biometric) consent
        DispatchQueue.main.async { [weak self] in
            self?.onGetUserConsentForLDA?(userID, challengeMode, authenticationType, response, error)
        }
    }

    func getDeviceName(_ userID: String, deviceName: String, response: RDNAChallengeResponse, error: RDNAError) {
    }

    func getEmailOTP(userID: String, verificationKey: String, attemptsLeft: Int32, response: RDNAChallengeResponse, error: RDNAError) {
       // Not used in this codelab. This may be used in a future one.
    }

    func getSMSOTP(userID: String, verificationKey: String, attemptsLeft: Int32, mode: RDNAChallengeOpMode, response: RDNAChallengeResponse, error: RDNAError) {
       // Not used in this codelab. This may be used in a future one.
    }

    func addNewDeviceOptions(_ userID: String, options: [String], info: [RDNAChallengeInfo]) {
        // MFA-ADDITIONAL-DEVICE-SPECIFIC: SDK requests new device activation via REL-ID Verify
        print("RDNADelegateManager - Add new device options received:")
        print("  User: \(userID)")
        print("  Options: \(options)")
        print("  Info count: \(info.count)")

        DispatchQueue.main.async { [weak self] in
            self?.onAddNewDeviceOptions?(userID, options, info)
        }
    }

    func onUserLogged(in userID: String, challengeResponse response: RDNAChallengeResponse, error: RDNAError) {
        // MFA-SPECIFIC: User successfully logged in
        DispatchQueue.main.async { [weak self] in
            self?.onUserLoggedIn?(userID, response, error)
        }
    }

    func onUserLoggedOff(_ response: RDNAChallengeResponse, error: RDNAError) {
        // MFA-SPECIFIC: User logged off
        DispatchQueue.main.async { [weak self] in
            self?.onUserLoggedOff?(response, error)
        }
    }

    // MARK: TOTP Methods (Stubs)

    func onTOTPRegistrationStatus(_ error: RDNAError) {
       // Not used in this codelab. This may be used in a future one.
    }

    func onTOTPGenerated(_ userName: String, totp TOTP: String, expiryTimeInSec: Int32, error: RDNAError) {
       // Not used in this codelab. This may be used in a future one.
    }

    func getTOTPPassword(_ userID: String, challenge mode: RDNAChallengeOpMode, attemptsLeft: Int32, response: RDNAChallengeResponse, error: RDNAError) {
       // Not used in this codelab. This may be used in a future one.
    }

    // MARK: Runtime Lifecycle Methods (Stubs)

    func onPauseRuntime(_ status: RDNAStatusPauseRuntime) -> Int32 {
       // Not used in this codelab. This may be used in a future one.
        return 0
    }

    func onResumeRuntime(_ status: RDNAStatusResumeRuntime) -> Int32 {
       // Not used in this codelab. This may be used in a future one.
        return 0
    }

    func onConfigReceived(_ status: RDNAStatusGetConfig) -> Int32 {
       // Not used in this codelab. This may be used in a future one.
        return 0
    }

    func getCredentials(_ domainUrl: String) -> RDNAIWACreds {
       // Not used in this codelab. This may be used in a future one.
        return RDNAIWACreds()
    }

    // MARK: Post-Login Challenge Methods (Stubs)

    func onGetPostLoginChallenges(_ status: RDNAStatusGetPostLoginChallenges) -> Int32 {
       // Not used in this codelab. This may be used in a future one.
        return 0
    }

    func onGetRegistredDeviceDetails(_ status: RDNAStatusGetRegisteredDeviceDetails) -> Int32 {
        // DEVICE-MANAGEMENT-SPECIFIC: Devices retrieved from server
        print("RDNADelegateManager - Get registered device details response received:")
        print("  Error code: \(status.errCode)")
        print("  Devices count: \(status.devices.count)")
        print("  Cooling period timestamp: \(status.deviceManagementCoolingPeriodEndTimestamp)")

        DispatchQueue.main.async { [weak self] in
            self?.onGetRegistredDeviceDetails?(status)
        }
        return 0
    }

    func onUpdateDeviceDetails(_ status: RDNAStatusUpdateDeviceDetails) -> Int32 {
        // DEVICE-MANAGEMENT-SPECIFIC: Device update response received
        print("RDNADelegateManager - Update device details response received:")
        print("  Error code: \(status.errCode)")
        print("  Status code: \(status.status.statusCode.rawValue)")

        DispatchQueue.main.async { [weak self] in
            self?.onUpdateDeviceDetails?(status)
        }
        return 0
    }

    // MARK: Notification Methods (MFA-ADDITIONAL-DEVICE-SPECIFIC - Active Implementation)

    func onGetNotifications(_ status: RDNAStatusGetNotifications) -> Int32 {
        // MFA-ADDITIONAL-DEVICE-SPECIFIC: Notifications retrieved from server
        print("RDNADelegateManager - Get notifications response received:")
        print("  Total count: \(status.totalNotificationCount)")
        print("  Fetched count: \(status.fetchedNotificationCount)")
        print("  Error code: \(status.errCode)")

        DispatchQueue.main.async { [weak self] in
            self?.onGetNotifications?(status)
        }
        return 0
    }

    func onUpdateNotification(_ status: RDNAStatusUpdateNotification) -> Int32 {
        // MFA-ADDITIONAL-DEVICE-SPECIFIC: Notification update status
        print("RDNADelegateManager - Update notification response received:")
        print("  Notification ID: \(status.notificationID)")
        print("  Status code: \(status.status.statusCode.rawValue)")
        print("  Error code: \(status.errCode)")

        DispatchQueue.main.async { [weak self] in
            self?.onUpdateNotification?(status)
        }
        return 0
    }

    func onGetNotificationsHistory(_ status: RDNAStatusGetNotificationHistory) -> Int32 {
        // MFA-NOTIFICATION-HISTORY-SPECIFIC: Notification history retrieved from server
        print("RDNADelegateManager - Get notification history response received:")
        print("  Total count: \(status.totalNotificationCount)")
        print("  Error code: \(status.errCode)")

        DispatchQueue.main.async { [weak self] in
            self?.onGetNotificationsHistory?(status)
        }
        return 0
    }

    // MARK: Login ID Methods (Stubs)

    func getLoginId() {
       // Not used in this codelab. This may be used in a future one.
    }

    func onLoginIdUpdateStatus(_ newLoginID: String, status: RDNARequestStatus, error: RDNAError) {
       // Not used in this codelab. This may be used in a future one.
    }

    func onForgotLoginIDStatus(_ status: RDNARequestStatus, error: RDNAError) {
       // Not used in this codelab. This may be used in a future one.
    }

    // MARK: Credential Update Methods (Stubs)

    func onCredentialsAvailable(forUpdate userID: String, options: [String], error: RDNAError) {
       DispatchQueue.main.async { [weak self] in
           self?.onCredentialsAvailableForUpdate?(userID, options, error)
       }
    }

    func onUpdateCredentialResponse(_ userID: String, credType: String, status: RDNARequestStatus, error: RDNAError) {
       DispatchQueue.main.async { [weak self] in
           self?.onUpdateCredentialResponse?(userID, credType, status, error)
       }
    }

    func onHandleCustomChallenge(_ userID: String, challenge challengeJson: String, status: RDNARequestStatus, error: RDNAError) {
       // Not used in this codelab. This may be used in a future one.
    }

    // MARK: Termination Methods (Stubs)

    func onTerminate(_ status: RDNAStatusTerminate) -> Int32 {
       // Not used in this codelab. This may be used in a future one.
        return 0
    }

    // MARK: Device Token Methods (PUSH-NOTIFICATION-SPECIFIC - Active Implementation)

    /// Get device token for push notifications
    /// Called by REL-ID SDK to retrieve the FCM/APNS token
    /// - Returns: Device token string (FCM by default, recommended for cross-platform)
    func getDeviceToken() -> String {
        // Return FCM token (recommended for cross-platform push notifications)
        // To return APNS token instead, use: .getDeviceToken(type: .apns)
        let token = PushNotificationManager.shared.getDeviceToken(type: .fcm)

        if token.isEmpty {
            print("RDNADelegateManager - SDK requested device token: empty (not yet registered)")
        } else {
            let tokenType = token.count > 100 ? "FCM" : "APNS"
            print("RDNADelegateManager - SDK requested device token")
            print("   Type: \(tokenType)")
            print("   Length: \(token.count) chars")
            print("   Token: \(token)")
        }

        return token
    }

    // MARK: Session Management Methods (MFA-SESSION-SPECIFIC - Active Implementation)

    func onSessionTimeout(_ status: String) -> Int32 {
        // MFA-SESSION-SPECIFIC: Hard session timeout (mandatory)
        // Session has expired and cannot be extended
        print("RDNADelegateManager - Session timeout (hard): \(status)")
        DispatchQueue.main.async { [weak self] in
            self?.onSessionTimeout?(status)
        }
        return 0
    }

    func onSessionTimeOutNotification(_ userID: String, message: String, timeLeftInSecond: Int32, sessionCanBeExtended: Int32, info: RDNAGeneralInfo) {
        // MFA-SESSION-SPECIFIC: Idle session timeout warning
        // Session will expire soon, user can extend if sessionCanBeExtended = 1
        print("RDNADelegateManager - Session timeout notification:")
        print("  User: \(userID)")
        print("  Time left: \(timeLeftInSecond)s")
        print("  Can extend: \(sessionCanBeExtended == 1 ? "Yes" : "No")")
        print("  Session type: \(info.sessionType.rawValue)")

        DispatchQueue.main.async { [weak self] in
            self?.onSessionTimeOutNotification?(userID, message, Int(timeLeftInSecond), Int(sessionCanBeExtended), info)
        }
    }

    func onSessionExtensionResponse(_ userID: String, info: RDNAGeneralInfo, status: RDNARequestStatus, error: RDNAError) {
        // MFA-SESSION-SPECIFIC: Result of session extension attempt
        // Check error.longErrorCode and status.statusCode to determine success
        let isSuccess = error.longErrorCode == 0 && status.statusCode == 100
        print("RDNADelegateManager - Session extension response:")
        print("  User: \(userID)")
        print("  Status: \(status.statusCode) - \(status.statusMessage)")
        print("  Error: \(error.longErrorCode) - \(error.errorString)")
        print("  Success: \(isSuccess)")

        DispatchQueue.main.async { [weak self] in
            self?.onSessionExtensionResponse?(userID, info, status, error)
        }
    }

    // MARK: Logging Methods (Stubs)

    func onSdkLogPrintRequest(_ level: RDNALoggingLevel, andlogData logData: String) -> Int32 {
        print(logData)
        return 0
    }

    // MARK: Security Threat Methods (MTD-SPECIFIC - Active Implementation)

    func onUserConsentThreats(_ threats: [RDNAThreat]) {
        // MTD-SPECIFIC: Non-critical threats requiring user consent
        // User can choose to proceed or exit
        DispatchQueue.main.async { [weak self] in
            self?.onUserConsentThreats?(threats)
        }
    }

    func onTerminate(with threats: [RDNAThreat]) {
        // MTD-SPECIFIC: Critical threats requiring immediate app termination
        // App must exit (navigate to SecurityExitScreen on iOS)
        DispatchQueue.main.async { [weak self] in
            self?.onTerminateWithThreats?(threats)
        }
    }

    // MARK: Secret Question Methods (Stubs)

    func onSelectSecretQuestionAnswer(_ userID: String, challenge mode: RDNAChallengeOpMode, arrayOfQuestions questionSetArr: [Any], numberOfQuestionsToSet: Int32, response: RDNAChallengeResponse, error: RDNAError) {
       // Not used in this codelab. This may be used in a future one.
    }

    func getSecretAnswer(_ userID: String, challenge mode: RDNAChallengeOpMode, attemptsLeft: Int32, secretQuestion rdnaSecretQuestionAnswer: RDNASecretQuestionAndAnswer, response: RDNAChallengeResponse, error: RDNAError) {
       // Not used in this codelab. This may be used in a future one.
    }

    // MARK: Device Authentication Management Methods (Active Implementation)

    func onDeviceAuthManagementStatus(_ userID: String, isAuthTypeEnabled: Bool, authenticationType: RDNALDACapabilities, status: RDNARequestStatus, error: RDNAError) {
        print("RDNADelegateManager - onDeviceAuthManagementStatus callback received")
        print("  UserID: \(userID)")
        print("  IsAuthTypeEnabled: \(isAuthTypeEnabled)")
        print("  AuthenticationType: \(authenticationType.rawValue)")
        print("  Status Code: \(status.statusCode)")
        print("  Error Code: \(error.longErrorCode)")

        // MFA-LDA-TOGGLING-SPECIFIC: Dispatch to LDATogglingViewController
        DispatchQueue.main.async { [weak self] in
            self?.onDeviceAuthManagementStatus?(userID, isAuthTypeEnabled, authenticationType, status, error)
        }
    }

    // MARK: Access Token Methods (Stubs)

    func onAccessTokenRefreshed(_ accessToken: String, status: RDNARequestStatus, error: RDNAError) {
       // Not used in this codelab. This may be used in a future one.
    }

    // MARK: User Enrollment Methods (Stubs)

    func onUserEnrollmentResponse(_ enrolledUserID: String, status: RDNARequestStatus, error: RDNAError) {
       // Not used in this codelab. This may be used in a future one.
    }

    // MARK: Data Signing Methods (Active Implementation - DATA-SIGNING-SPECIFIC!)

    func onAuthenticateUserAndSignData(_ dataSigningDetails: RDNADataSigningDetails, status: RDNARequestStatus, error: RDNAError) {
        print("RDNADelegateManager - onAuthenticateUserAndSignData called")
        print("  Payload: \(dataSigningDetails.dataPayload ?? "nil")")
        print("  Signature: \(dataSigningDetails.payloadSignature ?? "nil")")
        print("  Signature ID: \(dataSigningDetails.dataSignatureID ?? "nil")")
        print("  Auth Level: \(dataSigningDetails.authLevel.rawValue)")
        print("  Authenticator Type: \(dataSigningDetails.authenticatorType.rawValue)")
        print("  Reason: \(dataSigningDetails.reason ?? "nil")")
        print("  Status Code: \(status.statusCode)")
        print("  Error Code: \(error.longErrorCode)")

        // DATA-SIGNING-SPECIFIC: Dispatch to DataSigningInputViewController or DataSigningResultViewController
        DispatchQueue.main.async { [weak self] in
            self?.onAuthenticateUserAndSignData?(dataSigningDetails, status, error)
        }
    }

    // MARK: Internationalization Methods (Active Implementation - INTERNATIONALIZATION-SPECIFIC!)

    /// onSetLanguageResponse - Called when SDK language is successfully changed
    /// **VERIFIED against RDNAAuthProtocol.h lines 509-515**
    /// - Parameters:
    ///   - localeCode: New language locale code (e.g., "en-US", "ar-SA")
    ///   - localeName: Display name of the language (e.g., "English", "Arabic")
    ///   - languageDirection: Text direction enum (RDNA_LOCALE_LTR, RDNA_LOCALE_RTL, etc.)
    ///   - supportedLanguages: Updated array of RDNASupportedLanguage objects
    ///   - appMessages: Dictionary of localized messages for the app
    ///   - status: Request status (statusCode 100 or 0 = success)
    ///   - error: Error information (longErrorCode 0 = success)
    func onSetLanguageResponse(_ localeCode: String, localeName: String, languageDirection: RDNALanguageDirection, supportedLanguages: [RDNASupportedLanguage], appMessages: [String : String], status: RDNARequestStatus, error: RDNAError) {
        print("RDNADelegateManager - onSetLanguageResponse called")
        print("  Locale Code: \(localeCode)")
        print("  Locale Name: \(localeName)")
        print("  Direction: \(languageDirection.rawValue) (0=LTR, 1=RTL)")
        print("  Supported Languages Count: \(supportedLanguages.count)")
        print("  App Messages Count: \(appMessages.count)")
        print("  Status Code: \(status.statusCode)")
        print("  Error Code: \(error.longErrorCode)")

        if error.longErrorCode != 0 {
            print("  ⚠️ Language change failed: \(error.errorString)")
        } else {
            print("  ✅ Language changed successfully to: \(localeName)")

            // Log all supported languages
            for lang in supportedLanguages {
                print("    - \(lang.displayText) (\(lang.language)) - Direction: \(lang.direction.rawValue)")
            }
        }

        // INTERNATIONALIZATION-SPECIFIC: Dispatch to LanguageManager for state update
        DispatchQueue.main.async { [weak self] in
            self?.onSetLanguageResponse?(localeCode, localeName, languageDirection, supportedLanguages, appMessages, status, error)
        }
    }

    // MARK: Authentication Options Methods (Stubs)

    func onAuthenticationOptionsAvailable(_ userID: String, authenticationOptions: [String], challenge mode: RDNAChallengeOpMode, response: RDNAChallengeResponse, error: RDNAError) {
       // Not used in this codelab. This may be used in a future one.
    }

    // MARK: SIM Binding Methods (Stubs)

    func onGetUserConsent(forSimBinding challengeOpMode: RDNAChallengeOpMode, response: RDNAChallengeResponse, error: RDNAError) {
       // Not used in this codelab. This may be used in a future one.
    }

    func onGetUserAccountConfirmation(forSimBinding challengeOpMode: RDNAChallengeOpMode, userIDList: [String], response: RDNAChallengeResponse, error: RDNAError) {
       // Not used in this codelab. This may be used in a future one.
    }

    func onGetUserDetails(forSimBinding challengeOpMode: RDNAChallengeOpMode, response: RDNAChallengeResponse, error: RDNAError) {
       // Not used in this codelab. This may be used in a future one.
    }
    
    func onTelemetryTraceIDGenerated(_ traceID: String, error: RDNAError) {
        
    }
}
