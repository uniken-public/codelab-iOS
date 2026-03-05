//
//  RDNAService.swift
//  relidcodelab
//
//  Transformed from: reactnative/relid-initialize/src/uniken/services/rdnaService.ts
//  Purpose: Simple wrapper for RELID SDK methods
//  Architecture: Singleton pattern, direct SDK calls
//

import Foundation
import RELID

/// RDNAService - Simple wrapper for RELID SDK
/// Focus: SDK integration teaching, not iOS architecture
class RDNAService {

    // MARK: - Singleton

    static let shared = RDNAService()

    private let rdna = RDNA.sharedInstance()

    private init() {}

    // MARK: - SDK Methods (Verified against RDNA.h)

    /// Get SDK Version
    /// - Returns: SDK version string (e.g., "3.2.0")
    func getSDKVersion() -> String {
        // ⚠️ Class method, call on RDNA class directly
        return RDNA.getSDKVersion()
    }

    /// Initialize SDK (on background thread)
    /// Loads connection profile automatically from agent_info.json
    /// - Parameters:
    ///   - cipherSpec: Cipher specification (default: "" - empty, SDK uses default)
    ///   - cipherSalt: Cipher salt (default: "" - empty, SDK uses default)
    ///   - loggingLevel: SDK logging level (default: .NO_LOGS)
    ///   - completion: Completion handler called on main thread with RDNAError
    func initialize(
        cipherSpec: String = "",
        cipherSalt: String = "",
        loggingLevel: RDNALoggingLevel = .NO_LOGS,
        completion: @escaping (RDNAError) -> Void
    ) {
        // Run SDK initialization on background thread to avoid blocking UI
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }

            // Load connection profile from agent_info.json
            let profile: ConnectionProfile
            do {
                profile = try ConnectionProfileParser.loadFromJSON()
                print("RDNAService - Connection profile loaded successfully")
                print("RelId: \(profile.relId)")
                print("Host: \(profile.host)")
                print("Port: \(profile.port)")
            } catch {
                // Connection profile parsing failed
                let rdnaError = RDNAError()
                rdnaError.longErrorCode = -1
                rdnaError.errorCode = .ERR_INVALID_AGENT_INFO
                rdnaError.errorString = "Failed to load connection profile: \(error.localizedDescription)"

                // Return error on main thread
                DispatchQueue.main.async {
                    completion(rdnaError)
                }
                return
            }

            // ⚠️ Port conversion: String → UInt16
            guard let portNumber = UInt16(profile.port) else {
                let rdnaError = RDNAError()
                rdnaError.longErrorCode = -1
                rdnaError.errorCode = .ERR_INVALID_PORTNUM
                rdnaError.errorString = "Invalid port number: \(profile.port)"

                // Return error on main thread
                DispatchQueue.main.async {
                    completion(rdnaError)
                }
                return
            }

            // ⚠️ SDK requires NSNull() for optional parameters, NOT nil
            // Check SDK_TYPE_MAPPINGS.md for details
            let error = self.rdna.initialize(
                profile.relId,
                callbacks: RDNADelegateManager.shared,
                gatewayHost: profile.host,
                gatewayPort: portNumber,
                cipherSpec: cipherSpec,
                cipherSalt: cipherSalt,
                proxySettings: nil,
                rdnasslCertificate: nil,
                dnsServerList: nil,
                rdnaLoggingLevel: loggingLevel,
                appContext:self  // ⚠️ Use NSNull(), NOT nil!
            )

            // Return result on main thread
            DispatchQueue.main.async {
                completion(error)
            }
        }
    }

    /// Initialize SDK with advanced configuration options (on background thread)
    /// VERIFIED: RDNA.h lines 131-146
    /// Loads connection profile automatically from agent_info.json
    /// - Parameters:
    ///   - cipherSpec: Cipher specification (default: "" - empty, SDK uses default)
    ///   - cipherSalt: Cipher salt (default: "" - empty, SDK uses default)
    ///   - loggingLevel: SDK logging level (default: .NO_LOGS)
    ///   - initOptions: Optional configuration for language, permissions, and telemetry.
    ///                  If not provided, uses default values suitable for most applications
    ///   - completion: Completion handler called on main thread with RDNAError
    ///
    /// Example usage:
    /// ```swift
    /// // Basic initialization (uses defaults)
    /// RDNAService.shared.initialize { error in
    ///     // handle result
    /// }
    ///
    /// // Advanced initialization with custom configuration
    /// let initOptions = RDNAInitOptions()
    ///
    /// // Language configuration
    /// let langOptions = RDNAinternationalizationOptions()
    /// langOptions.localeCode = "ar"           // ISO 639-1 code: 'en', 'ar', 'es', etc.
    /// langOptions.localeName = "Arabic"       // Display name for the locale
    /// langOptions.languageDirection = .RDNA_LOCALE_RTL  // RTL for Arabic
    /// initOptions.internationalizationOptions = langOptions
    ///
    /// // Permission configuration
    /// let permOptions = RDNAPermissionOptions()
    /// permOptions.isLocationPermissionRequired = true    // Request location permission
    /// permOptions.isLocationPermissionMandatory = false  // SDK can work without it
    /// initOptions.permissionOptions = permOptions
    ///
    /// // OpenTelemetry configuration
    /// let otelConfig = RDNAOtelConfig()
    /// otelConfig.otelHTTPEndpointURL = ""      // Empty = disabled
    /// otelConfig.enableEncoding = ""
    /// otelConfig.disableTrace = 1              // 1 = disabled, 0 = enabled
    /// otelConfig.otelTraceFlushTimeout = 0
    /// initOptions.otelConfig = otelConfig
    ///
    /// RDNAService.shared.initialize(initOptions: initOptions) { error in
    ///     // handle result
    /// }
    /// ```
    func initialize(
        cipherSpec: String = "",
        cipherSalt: String = "",
        loggingLevel: RDNALoggingLevel = .NO_LOGS,
        initOptions: RDNAInitOptions? = nil,
        completion: @escaping (RDNAError) -> Void
    ) {
        // Run SDK initialization on background thread to avoid blocking UI
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }

            // Load connection profile from agent_info.json
            let profile: ConnectionProfile
            do {
                profile = try ConnectionProfileParser.loadFromJSON()
                print("RDNAService - Connection profile loaded successfully")
                print("RelId: \(profile.relId)")
                print("Host: \(profile.host)")
                print("Port: \(profile.port)")
            } catch {
                // Connection profile parsing failed
                let rdnaError = RDNAError()
                rdnaError.longErrorCode = -1
                rdnaError.errorCode = .ERR_INVALID_AGENT_INFO
                rdnaError.errorString = "Failed to load connection profile: \(error.localizedDescription)"

                // Return error on main thread
                DispatchQueue.main.async {
                    completion(rdnaError)
                }
                return
            }

            // ⚠️ Port conversion: String → UInt16
            guard let portNumber = UInt16(profile.port) else {
                let rdnaError = RDNAError()
                rdnaError.longErrorCode = -1
                rdnaError.errorCode = .ERR_INVALID_PORTNUM
                rdnaError.errorString = "Invalid port number: \(profile.port)"

                // Return error on main thread
                DispatchQueue.main.async {
                    completion(rdnaError)
                }
                return
            }

            // If no initOptions provided, create empty object with SDK defaults
            // SDK will internally set default values:
            // - Language: Empty (SDK defaults to 'en'), LTR direction
            // - Permissions: Location required but not mandatory
            // - Telemetry: Disabled (disableTrace: 1)
            let finalInitOptions: RDNAInitOptions
            if let providedOptions = initOptions {
                finalInitOptions = providedOptions
                print("RDNAService - Using provided initOptions")
            } else {
                // Create empty initOptions - SDK sets defaults internally
                finalInitOptions = RDNAInitOptions()
                print("RDNAService - Using default initOptions (SDK defaults)")
            }

            print("RDNAService - Starting initialization with initOptions")

            // Call SDK initialize with initOptions parameter
            // ⚠️ This uses the extended initialize method that accepts RDNAInitOptions
            // ⚠️ Note: This method signature requires Int32 for loggingLevel, not RDNALoggingLevel enum
            let error = self.rdna.initialize(
                profile.relId,
                callbacks: RDNADelegateManager.shared,
                gatewayHost: profile.host,
                gatewayPort: portNumber,
                cipherSpec: cipherSpec,
                cipherSalt: cipherSalt,
                proxySettings: nil,
                rdnasslCertificate: nil,
                dnsServerList: nil,
                rdnaLoggingLevel: Int32(loggingLevel.rawValue),
                appContext: self,
                rdnaInitOptions: finalInitOptions
            )

            // Return result on main thread
            DispatchQueue.main.async {
                completion(error)
            }
        }

    }

    // MARK: - Internationalization Methods (INTERNATIONALIZATION-SPECIFIC!)

    /// Set SDK Language - Change language dynamically at runtime
    ///
    /// This method changes the SDK's language dynamically without requiring app restart.
    /// It triggers the onSetLanguageResponse callback with updated language data.
    ///
    /// **VERIFIED against RDNA.h line 719-724:**
    /// ```objc
    /// - (RDNAError *)setSDKLanguage:(NSString *)localeCode
    ///               localeDirection:(RDNALanguageDirection)localeDirection;
    /// ```
    ///
    /// **Workflow:**
    /// 1. App calls setSDKLanguage with new locale code and direction
    /// 2. SDK validates the language (must be in supportedLanguages list)
    /// 3. SDK updates internal language state
    /// 4. SDK triggers onSetLanguageResponse callback with result
    /// 5. Callback provides updated supportedLanguages, appMessages, etc.
    ///
    /// **RDNALanguageDirection values:**
    /// - `.RDNA_LOCALE_LTR` (0): Left-to-Right (English, Spanish, Hindi, etc.)
    /// - `.RDNA_LOCALE_RTL` (1): Right-to-Left (Arabic, Hebrew)
    /// - `.RDNA_LOCALE_TBRL` (2): Top-Bottom-Right-Left
    /// - `.RDNA_LOCALE_TBLR` (3): Top-Bottom-Left-Right
    ///
    /// **Example:**
    /// ```swift
    /// // Change to Arabic (RTL)
    /// let error = RDNAService.shared.setSDKLanguage("ar", direction: .RDNA_LOCALE_RTL)
    /// if error.longErrorCode == 0 {
    ///     print("Language change initiated, awaiting onSetLanguageResponse callback")
    /// }
    ///
    /// // Change to English (LTR)
    /// let error = RDNAService.shared.setSDKLanguage("en", direction: .RDNA_LOCALE_LTR)
    /// ```
    ///
    /// - Parameters:
    ///   - localeCode: Language locale code (e.g., "en", "ar", "hi", "es", "fr")
    ///                 Can be short code ("en") or full locale ("en-US")
    ///   - direction: Text direction for the language (LTR, RTL, etc.)
    /// - Returns: RDNAError indicating success or failure of the request
    /// - Note: Success (errorCode == 0) means request accepted, actual result comes via callback
    /// - Note: Error codes: Check SDK documentation for language validation errors
    /// - Note: Callback: onSetLanguageResponse provides updated language data
    func setSDKLanguage(_ localeCode: String, direction: RDNALanguageDirection) -> RDNAError {
        print("RDNAService - Setting SDK language to: \(localeCode), direction: \(direction.rawValue)")

        // ⚠️ VERIFIED: RDNA.h line 724
        // Method signature: setSDKLanguage:localeDirection:
        // Swift name: setSDKLanguage(_:localeDirection:)
        let error = rdna.setSDKLanguage(localeCode, localeDirection: direction)

        if error.longErrorCode == 0 {
            print("RDNAService - SetSDKLanguage request successful")
            print("  Awaiting onSetLanguageResponse callback for result")
        } else {
            print("RDNAService - SetSDKLanguage failed:")
            print("  Error: \(error.errorString)")
            print("  Code: \(error.longErrorCode)")
        }

        return error
    }

    /// Take Action on Threats (MTD-SPECIFIC!)
    /// - Parameter threats: Array of RDNAThreat objects with modified shouldProceedWithThreats values
    /// - Returns: RDNAError indicating success or failure
    func takeActionOnThreats(_ threats: [RDNAThreat]) -> RDNAError {
        // ⚠️ Call SDK method directly - synchronous API
        let error = rdna.takeAction(on: threats)
        return error
    }

    // MARK: - MFA-Specific Methods (Verified against RDNA.h)

    /// Set User - Submit username for MFA flow
    /// - Parameter userName: Username to submit
    /// - Returns: RDNAError indicating success or failure
    func setUser(_ userName: String) -> RDNAError {
        let error = rdna.setUser(userName)
        return error
    }

    /// Set Activation Code - Submit activation code/OTP
    /// - Parameter activationCode: Activation code/OTP to submit
    /// - Returns: RDNAError indicating success or failure
    func setActivationCode(_ activationCode: String) -> RDNAError {
        let error = rdna.setActivationCode(activationCode)
        return error
    }

    /// Resend Activation Code - Request new activation code
    /// - Returns: RDNAError indicating success or failure
    func resendActivationCode() -> RDNAError {
        let error = rdna.resendActivationCode()
        return error
    }

    /// Activate Using - Submit authentication method choice
    /// Note: Swift renames this to activate(using:) due to NS_SWIFT_NAME
    /// - Parameter choice: Authentication method (e.g., "Password", "TouchID", "FaceID")
    /// - Returns: RDNAError indicating success or failure
    func activateUsing(_ choice: String) -> RDNAError {
        let error = rdna.activate(using: choice)
        return error
    }

    /// Set User Consent for LDA - Submit biometric consent
    /// - Parameters:
    ///   - shouldEnrollLDA: Whether user consents to enroll LDA
    ///   - challengeMode: Challenge operation mode
    ///   - authenticationType: Type of LDA (fingerprint, face, etc.)
    /// - Returns: RDNAError indicating success or failure
    func setUserConsentForLDA(shouldEnrollLDA: Bool, challengeMode: RDNAChallengeOpMode, authenticationType: RDNALDACapabilities) -> RDNAError {
        let error = rdna.setUserConsentForLDA(shouldEnrollLDA: shouldEnrollLDA, challengeMode: challengeMode, authenticationType: authenticationType)
        return error
    }

    /// Set Password - Submit password (creation or verification)
    /// Note: Swift renames challengeMode to challenge due to NS_SWIFT_NAME
    /// - Parameters:
    ///   - password: Password to submit
    ///   - challengeMode: .CHALLENGE_OP_SET (creation) or .CHALLENGE_OP_VERIFY (verification)
    /// - Returns: RDNAError indicating success or failure
    func setPassword(_ password: String, challengeMode: RDNAChallengeOpMode) -> RDNAError {
        let error = rdna.setPassword(password, challenge: challengeMode)
        return error
    }

    /// Reset Auth State - Reset authentication flow to beginning
    /// - Returns: RDNAError indicating success or failure
    func resetAuthState() -> RDNAError {
        let error = rdna.resetAuthState()
        return error
    }

    /// Log Off - Logout user and terminate session
    /// - Parameter userID: User ID to logout
    /// - Returns: RDNAError indicating success or failure
    func logOff(_ userID: String) -> RDNAError {
        let error = rdna.logOff(userID)
        return error
    }

    /// Terminate - Terminate SDK session
    /// - Returns: RDNAError indicating success or failure
    func terminate() -> RDNAError {
        let error = rdna.terminate()
        return error
    }

    // MARK: - Password Management Methods

    /// Update Password - Update expired password (Password Expiry Flow)
    /// ⭐ KEY METHOD FOR PASSWORD EXPIRY CODELAB ⭐
    ///
    /// This method is specifically used for updating expired passwords during authentication flows.
    /// When a password is expired during login (challengeMode=0), the SDK automatically
    /// re-triggers getPassword() with challengeMode=4 (RDNA_OP_UPDATE_ON_EXPIRY).
    /// The app should then call this method with both current and new passwords.
    ///
    /// SDK Method Signature (from RDNA.h line 744):
    /// - (RDNAError *)updatePassword:(NSString *)currentPassword withNewPassword:(NSString *)newPassword challengeMode:(RDNAChallengeOpMode)mode;
    ///
    /// Workflow:
    /// 1. User attempts login with expired password
    /// 2. SDK triggers getPassword with challengeMode=4 (RDNA_OP_UPDATE_ON_EXPIRY)
    /// 3. App navigates to UpdateExpiryPasswordViewController
    /// 4. User enters current password, new password, and confirms
    /// 5. App calls updatePassword() with challengeMode=4
    /// 6. SDK validates both passwords and updates
    /// 7. SDK triggers onUpdateCredentialResponse callback
    /// 8. SDK triggers onUserLoggedIn on success
    ///
    /// - Parameters:
    ///   - currentPassword: User's current (expired) password
    ///   - newPassword: New password to set
    ///   - challengeMode: Challenge mode (should be 4 for RDNA_OP_UPDATE_ON_EXPIRY)
    /// - Returns: RDNAError indicating success or failure
    /// - Note: On success, triggers onUpdateCredentialResponse and onUserLoggedIn events
    /// - Note: Error codes: 219 = Same new and current password, 193 = Password policy validation failed
    func updatePassword(_ currentPassword: String, withNewPassword newPassword: String, challengeMode mode: RDNAChallengeOpMode) -> RDNAError {
        print("RDNAService - Updating password with challengeMode: \(mode.rawValue)")

        let error = rdna.updatePassword(currentPassword, withNewPassword: newPassword, challenge: mode)

        if error.longErrorCode == 0 {
            print("RDNAService - UpdatePassword successful, awaiting onUpdateCredentialResponse or getPassword")
        } else {
            print("RDNAService - UpdatePassword failed: \(error.errorString) (code: \(error.longErrorCode))")
        }

        return error
    }

    /// Get All Challenges - Retrieve all available challenges for credential updates
    ///
    /// This method retrieves all authentication challenges available for the logged-in user.
    /// It triggers onCredentialsAvailableForUpdate callback with list of credentials that can be updated.
    /// Used to determine if "Update Password" menu option should be shown.
    ///
    /// Workflow:
    /// 1. User logs in successfully (onUserLoggedIn triggered)
    /// 2. App calls getAllChallenges(userID)
    /// 3. SDK triggers onCredentialsAvailableForUpdate with options (e.g., ["Password"])
    /// 4. App shows/hides menu options based on available credentials
    ///
    /// - Parameter userID: User ID of logged-in user
    /// - Returns: RDNAError indicating success or failure
    /// - Note: Triggers onCredentialsAvailableForUpdate callback
    func getAllChallenges(_ userID: String) -> RDNAError {
        print("RDNAService - Getting all challenges for user: \(userID)")

        let error = rdna.getAllChallenges(userID)

        if error.longErrorCode == 0 {
            print("RDNAService - GetAllChallenges successful, awaiting onCredentialsAvailableForUpdate")
        } else {
            print("RDNAService - GetAllChallenges failed: \(error.errorString) (code: \(error.longErrorCode))")
        }

        return error
    }





    /// Initiate Update Flow For Credential - Start credential update flow
    ///
    /// This method initiates the credential update flow for a specific credential type.
    /// It triggers getPassword callback with challengeMode=2 (RDNA_OP_UPDATE_CREDENTIALS).
    ///
    /// Workflow:
    /// 1. User selects "Update Password" from menu
    /// 2. App calls initiateUpdateFlowForCredential("Password")
    /// 3. SDK triggers getPassword with challengeMode=2
    /// 4. App navigates to UpdatePasswordScreen
    /// 5. User enters current and new passwords
    /// 6. App calls updatePassword()
    ///
    /// - Parameter credentialName: Name of credential to update (e.g., "Password")
    /// - Returns: RDNAError indicating success or failure
    /// - Note: Triggers getPassword callback with challengeMode=2
    func initiateUpdateFlowForCredential(_ credentialName: String) -> RDNAError {
        print("RDNAService - Initiating update flow for credential: \(credentialName)")

        let error = rdna.initiateUpdateFlow(forCredential: credentialName)

        if error.longErrorCode == 0 {
            print("RDNAService - InitiateUpdateFlowForCredential successful, awaiting getPassword callback")
        } else {
            print("RDNAService - InitiateUpdateFlowForCredential failed: \(error.errorString) (code: \(error.longErrorCode))")
        }

        return error
    }

    // MARK: - Forgot Password Methods (MFA-FORGOT-PASSWORD-SPECIFIC!)

    /// Forgot Password - Initiate forgot password flow
    ///
    /// This method initiates the forgot password flow when challengeMode == 0 (VERIFY) and user forgets password.
    /// It triggers a verification challenge (typically activation code/OTP) followed by password reset.
    /// Can only be used on an active device and requires user verification.
    ///
    /// Workflow:
    /// 1. User clicks "Forgot Password" on VerifyPasswordScreen
    /// 2. SDK triggers verification challenge (e.g., getActivationCode)
    /// 3. User completes challenge (enters OTP)
    /// 4. SDK validates challenge
    /// 5. SDK triggers getPassword with challengeMode=SET
    /// 6. User sets new password
    /// 7. SDK logs user in automatically
    ///
    /// - Parameter userName: Optional username for forgot password flow
    /// - Returns: RDNAError indicating success or failure
    /// - Note: Success typically triggers getActivationCode event
    /// - Note: Error Code 170 = Feature not supported
    func forgotPassword(_ userName: String? = nil) -> RDNAError {
        print("RDNAService - Initiating forgot password flow\(userName.map { " for user: \($0)" } ?? "")")

        let error: RDNAError
        if let userName = userName {
            //  userName parameter
            error = rdna.forgotPassword(userName)
        } else {
            //without parameter
            error = rdna.forgotPassword()
        }

        if error.longErrorCode == 0 {
            print("RDNAService - Forgot password initiated successfully, verification challenge will follow")
        } else {
            print("RDNAService - Forgot password failed: \(error.errorString)")
        }

        return error
    }

    // MARK: - Session Management Methods (MFA-SESSION-SPECIFIC!)

    /// Extend Session Idle Timeout
    /// Extends the current idle session timeout when session is eligible for extension.
    /// Should be called in response to onSessionTimeOutNotification when sessionCanBeExtended = 1.
    /// After calling, SDK will trigger onSessionExtensionResponse with the result.
    /// - Returns: RDNAError indicating success or failure of the request (not the extension itself)
    func extendSessionIdleTimeout() -> RDNAError {
        print("RDNAService - Extending session idle timeout")
        let error = rdna.extendSessionIdleTimeout()

        if error.longErrorCode == 0 {
            print("RDNAService - Session extension request successful, awaiting onSessionExtensionResponse")
        } else {
            print("RDNAService - Session extension request failed: \(error.errorString)")
        }

        return error
    }

    // MARK: - Additional Device Activation Methods (MFA-ADDITIONAL-DEVICE-SPECIFIC!)

    /// Perform Verify Auth - Process new device activation via REL-ID Verify
    /// This method initiates or cancels the REL-ID Verify device activation process.
    /// When called with true, verification notifications are sent to registered devices.
    /// When called with false, the verification process is cancelled.
    /// - Parameter verifyAuthStatus: true = proceed with verification, false = cancel
    /// - Returns: RDNAError indicating success or failure
    func performVerifyAuth(_ verifyAuthStatus: Bool) -> RDNAError {
        print("RDNAService - Performing verify auth with status: \(verifyAuthStatus)")
        let error = rdna.performVerifyAuth(verifyAuthStatus)

        if error.longErrorCode == 0 {
            print("RDNAService - PerformVerifyAuth successful")
        } else {
            print("RDNAService - PerformVerifyAuth failed: \(error.errorString)")
        }

        return error
    }

    /// Fallback New Device Activation Flow
    /// Provides alternative device activation when REL-ID Verify is unavailable or fails.
    /// Initiates server-configured fallback challenge flow (typically activation code).
    /// - Returns: RDNAError indicating success or failure
    func fallbackNewDeviceActivationFlow() -> RDNAError {
        print("RDNAService - Initiating fallback new device activation flow")
        let error = rdna.fallbackNewDeviceActivationFlow()

        if error.longErrorCode == 0 {
            print("RDNAService - FallbackNewDeviceActivationFlow successful")
        } else {
            print("RDNAService - FallbackNewDeviceActivationFlow failed: \(error.errorString)")
        }

        return error
    }

    // MARK: - Notification Management Methods (MFA-ADDITIONAL-DEVICE-SPECIFIC!)

    /// Get Notifications - Fetch notifications from server
    /// Retrieves notifications for the current user session.
    /// After successful call, SDK triggers onGetNotifications callback with notification data.
    /// - getNotifications(_:withEnterpriseID:withStartIndex:withStartDate:withEndDate:)
    /// - Parameters:
    ///   - recordCount: Number of records to fetch (0 = all active notifications, -1 = all)
    ///   - startIndex: Index to begin fetching from (must be >= 1)
    ///   - startDate: Optional start date filter (empty string for no filter)
    ///   - endDate: Optional end date filter (empty string for no filter)
    /// - Returns: RDNAError indicating success or failure
    func getNotifications(recordCount: Int = 0, startIndex: Int = 1, startDate: String = "", endDate: String = "") -> RDNAError {
        print("RDNAService - Fetching notifications: recordCount=\(recordCount), startIndex=\(startIndex)")
        let error = rdna.getNotifications(
            Int32(recordCount),
            withEnterpriseID: "",    // Optional enterprise ID
            withStart: Int32(startIndex),
            withStartDate: startDate,
            withEndDate: endDate
        )

        if error.longErrorCode == 0 {
            print("RDNAService - GetNotifications request successful, awaiting onGetNotifications callback")
        } else {
            print("RDNAService - GetNotifications failed: \(error.errorString)")
        }

        return error
    }

    /// Update Notification - Submit user action response for notification
    /// Updates notification with user's selected action response.
    /// After successful call, SDK triggers onUpdateNotification callback with update status.
    /// - Parameters:
    ///   - notificationID: The notification UUID to update
    ///   - response: The action response value selected by user
    /// - Returns: RDNAError indicating success or failure
    func updateNotification(_ notificationID: String, response: String) -> RDNAError {
        print("RDNAService - Updating notification: \(notificationID) with response: \(response)")
        let error = rdna.updateNotification(notificationID, withResponse: response)

        if error.longErrorCode == 0 {
            print("RDNAService - UpdateNotification request successful, awaiting onUpdateNotification callback")
        } else {
            print("RDNAService - UpdateNotification failed: \(error.errorString)")
        }

        return error
    }

    /// Get Notification History - Fetch notification history from server
    /// Retrieves historical notification data for the current user with optional filters.
    /// After successful call, SDK triggers onGetNotificationsHistory callback with history data.
    /// - Parameters:
    ///   - recordCount: Number of records to fetch (10 recommended, -1 = all)
    ///   - startIndex: Index to begin fetching from (must be >= 1)
    ///   - enterpriseID: Optional enterprise ID filter (empty string for no filter)
    ///   - startDate: Optional start date filter in YYYY-MM-DD format (empty string for no filter)
    ///   - endDate: Optional end date filter in YYYY-MM-DD format (empty string for no filter)
    ///   - notificationStatus: Optional status filter (UPDATED, EXPIRED, DISCARDED, DISMISSED, etc.)
    ///   - actionPerformed: Optional action filter (Accept, Reject, NONE, etc.)
    ///   - keywordSearch: Optional keyword search filter
    ///   - deviceID: Optional device ID filter
    /// - Returns: RDNAError indicating success or failure
    func getNotificationHistory(
        recordCount: Int = 10,
        startIndex: Int = 1,
        enterpriseID: String = "",
        startDate: String = "",
        endDate: String = "",
        notificationStatus: String = "",
        actionPerformed: String = "",
        keywordSearch: String = "",
        deviceID: String = ""
    ) -> RDNAError {
        print("RDNAService - Fetching notification history: recordCount=\(recordCount), startIndex=\(startIndex)")
        let error = rdna.getNotificationHistory(
            Int32(recordCount),
            withEnterpriseID: enterpriseID,
            withStart: Int32(startIndex),
            withStartDate: startDate,
            withEndDate: endDate,
            withNotificationStatus: notificationStatus,
            withActionPerformed: actionPerformed,
            withKeywordSearch: keywordSearch,
            withDeviceID: deviceID
        )

        if error.longErrorCode == 0 {
            print("RDNAService - GetNotificationHistory request successful, awaiting onGetNotificationsHistory callback")
        } else {
            print("RDNAService - GetNotificationHistory failed: \(error.errorString)")
        }

        return error
    }

    // MARK: - LDA Management Methods (MFA-LDA-TOGGLING-SPECIFIC!)

    /// Get Device Authentication Details - Get current LDA capabilities and status
    /// Retrieves all available authentication types and their enabled/disabled status.
    /// This is a synchronous method that returns data immediately via OUT parameter.
    /// - getDeviceAuthenticationDetails:
    /// - Returns: Tuple of (authenticationDetails array, RDNAError)
    func getDeviceAuthenticationDetails() -> ([RDNADeviceAuthenticationDetails], RDNAError) {
        print("RDNAService - Getting device authentication details")

        var authDetails: NSArray?
        let error = rdna.getDeviceAuthenticationDetails(&authDetails)

        if error.longErrorCode == 0 {
            let details = (authDetails as? [RDNADeviceAuthenticationDetails]) ?? []
            print("RDNAService - GetDeviceAuthenticationDetails successful, count: \(details.count)")
            return (details, error)
        } else {
            print("RDNAService - GetDeviceAuthenticationDetails failed: \(error.errorString)")
            return ([], error)
        }
    }

    /// Manage Device Authentication Modes - Enable or disable LDA types
    /// Initiates the process of switching authentication modes.
    /// This method may trigger SDK callbacks during the process:
    /// - challengeMode 5/15: Triggers getPassword callback (password verification to disable)
    /// - challengeMode 14: Triggers getPassword callback (password creation to enable)
    /// - challengeMode 16: Triggers getUserConsentForLDA callback (consent to enable)
    /// After authentication completes, SDK triggers onDeviceAuthManagementStatus callback with final result.
    /// - manageDeviceAuthenticationModes:withAuthenticationType:
    /// - Parameters:
    ///   - isEnabled: true to enable, false to disable the authentication type
    ///   - authenticationType: The LDA type to manage (RDNALDACapabilities enum)
    /// - Returns: RDNAError indicating success or failure
    func manageDeviceAuthenticationModes(isEnabled: Bool, authenticationType: RDNALDACapabilities) -> RDNAError {
        print("RDNAService - Managing device authentication modes: isEnabled=\(isEnabled), authType=\(authenticationType.rawValue)")

        let error = rdna.manageDeviceAuthenticationModes(isEnabled, withAuthenticationType: authenticationType)

        if error.longErrorCode == 0 {
            print("RDNAService - ManageDeviceAuthenticationModes request successful, awaiting SDK callbacks")
        } else {
            print("RDNAService - ManageDeviceAuthenticationModes failed: \(error.errorString)")
        }

        return error
    }

    // MARK: - Data Signing Methods (DATA-SIGNING-SPECIFIC)

    /// Authenticate User And Sign Data - Sign data with user authentication
    /// This method initiates a data signing operation with step-up authentication.
    ///
    /// **Flow:**
    /// 1. App calls authenticateUserAndSignData with payload and auth parameters
    /// 2. SDK triggers getPassword callback with challengeMode=12 (RDNA_OP_STEP_UP_AUTH_AND_SIGN_DATA)
    /// 3. App shows password modal, user enters password
    /// 4. App calls setPassword(password, challengeMode: 12)
    /// 5. SDK authenticates and signs data
    /// 6. SDK triggers onAuthenticateUserAndSignData callback with signature result
    ///
    /// - Parameters:
    ///   - payload: Data string to be signed
    ///   - authLevel: Authentication level (RDNAAuthLevel enum)
    ///     * RDNA_AUTH_LEVEL_1 = 1: Logging Credentials (LDA or Manual Password)
    ///     * RDNA_AUTH_LEVEL_3 = 3: Other Authenticators (Manual Password)
    ///     * RDNA_AUTH_LEVEL_4 = 4: Strong Authenticator (IDV Server Biometric) - Recommended
    ///   - authenticatorType: Authenticator type (RDNAAuthenticatorType enum)
    ///     * RDNA_AUTH_PASS = 2: Manual Password
    ///     * RDNA_AUTH_LDA = 3: Local Device Authentication
    ///     * RDNA_IDV_SERVER_BIOMETRIC = 1: IDV Server Biometric
    ///   - reason: Reason for signing (e.g., "Transaction", "Beneficiary Addition")
    /// - Returns: RDNAError indicating success or failure
    /// - Note: On success (errorCode == 0), SDK will trigger getPassword callback with challengeMode=12
    /// - Note: After authentication, SDK triggers onAuthenticateUserAndSignData with signed data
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
            print("RDNAService - AuthenticateUserAndSignData failed:")
            print("  Error: \(error.errorString)")
            print("  Code: \(error.longErrorCode)")
        }

        return error
    }

    /// Reset Authenticate User And Sign Data State - Reset data signing flow
    /// Resets the internal state of the data signing operation.
    /// Use this if you want to cancel an in-progress signing operation or restart the flow.
    ///
    /// - Returns: RDNAError indicating success or failure
    func resetAuthenticateUserAndSignDataState() -> RDNAError {
        print("RDNAService - Resetting authenticate user and sign data state")

        let error = rdna.resetAuthenticateUserAndSignDataState()

        if error.longErrorCode == 0 {
            print("RDNAService - Reset successful")
        } else {
            print("RDNAService - Reset failed: \(error.errorString)")
        }

        return error
    }

    // MARK: - Device Management Methods (DEVICE-MANAGEMENT-SPECIFIC!)

    /// Get Registered Device Details - Fetch all registered devices for user
    /// Retrieves list of devices registered to the specified user.
    /// After successful call, SDK triggers onGetRegistredDeviceDetails callback with device data.
    /// - getRegisteredDeviceDetails:
    /// - Parameter userID: User ID to fetch devices for
    /// - Returns: RDNAError indicating success or failure
    func getRegisteredDeviceDetails(userID: String) -> RDNAError {
        print("RDNAService - Getting registered device details for userID: \(userID)")

        let error = rdna.getRegisteredDeviceDetails(userID)

        if error.longErrorCode == 0 {
            print("RDNAService - GetRegisteredDeviceDetails request successful, awaiting onGetRegistredDeviceDetails callback")
        } else {
            print("RDNAService - GetRegisteredDeviceDetails failed: \(error.errorString)")
        }

        return error
    }

    /// Update Device Details - Rename or delete a device
    /// Updates device information (name) or removes device from user's registered devices.
    /// After successful call, SDK triggers onUpdateDeviceDetails callback with operation result.
    /// - updateDeviceDetails:withDevices:
    /// - Parameters:
    ///   - userID: User ID who owns the device
    ///   - devices: Array of RDNADeviceDetails with updated information
    /// - Returns: RDNAError indicating success or failure
    /// - Note: To rename device: Set device.status to "Update", modify deviceName
    /// - Note: To delete device: Set device.status to "Delete"
    func updateDeviceDetails(userID: String, devices: [RDNADeviceDetails]) -> RDNAError {
        print("RDNAService - Updating device details for userID: \(userID)")
        print("  Devices count: \(devices.count)")

        let error = rdna.updateDeviceDetails(userID, withDevices: devices)

        if error.longErrorCode == 0 {
            print("RDNAService - UpdateDeviceDetails request successful, awaiting onUpdateDeviceDetails callback")
        } else {
            print("RDNAService - UpdateDeviceDetails failed: \(error.errorString)")
        }

        return error
    }
}
