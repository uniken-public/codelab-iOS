//
//  AppCoordinator.swift
//  relidcodelab
//
//  Purpose: Simple navigation coordinator for tutorial screens
//  Architecture: Singleton pattern, closure-based navigation (simple, no Combine)
//

import UIKit
import RELID

/// AppCoordinator - Simple navigation coordinator
/// Mirrors: AppNavigator.tsx + NavigationService.ts functionality
class AppCoordinator {

    // MARK: - Singleton

    static let shared = AppCoordinator()

    // MARK: - Properties

    private weak var navigationController: UINavigationController?
    private let storyboard = UIStoryboard(name: "Main", bundle: nil)

    private init() {}

    // MARK: - Configuration

    /// Configure coordinator with navigation controller
    /// Should be called from SceneDelegate
    /// - Parameter navigationController: Root navigation controller
    func configure(with navigationController: UINavigationController) {
        self.navigationController = navigationController
        setupGlobalCallbackNavigation()
    }

    /// Start navigation flow - Default to TutorialHome
    /// Note: Dashboard requires authentication first
    func start() {
        // For codelab: Start with TutorialHome to begin auth flow
        // After successful auth, user will reach Dashboard
        showTutorialHome()
    }

    // MARK: - Navigation Methods

    /// Navigate to TutorialHome screen
    func showTutorialHome() {
        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "TutorialHomeViewController"
        ) as? TutorialHomeViewController else {
            print("AppCoordinator: Failed to instantiate TutorialHomeViewController")
            return
        }

        // Reset to home (RN: initialRouteName)
        navigationController?.setViewControllers([vc], animated: false)
    }

    /// Navigate to TutorialError screen
    /// - Parameters:
    ///   - shortErrorCode: Short error code
    ///   - longErrorCode: Long error code
    ///   - errorString: Error message
    func showTutorialError(shortErrorCode: Int, longErrorCode: Int, errorString: String) {
        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "TutorialErrorViewController"
        ) as? TutorialErrorViewController else {
            print("AppCoordinator: Failed to instantiate TutorialErrorViewController")
            return
        }

        // Pass parameters (RN: route.params)
        vc.shortErrorCode = shortErrorCode
        vc.longErrorCode = longErrorCode
        vc.errorString = errorString

        // Push to stack (RN: navigation.navigate)
        navigationController?.pushViewController(vc, animated: true)
    }

    /// Navigate to TutorialSuccess screen
    /// - Parameters:
    ///   - statusCode: Response status code
    ///   - statusMessage: Response status message
    ///   - sessionId: Session ID
    ///   - sessionType: Session type
    func showTutorialSuccess(statusCode: Int, statusMessage: String, sessionId: String, sessionType: Int) {
        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "TutorialSuccessViewController"
        ) as? TutorialSuccessViewController else {
            print("AppCoordinator: Failed to instantiate TutorialSuccessViewController")
            return
        }

        // Pass parameters (RN: route.params)
        vc.statusCode = statusCode
        vc.statusMessage = statusMessage
        vc.sessionId = sessionId
        vc.sessionType = sessionType

        // Push to stack (RN: navigation.navigate)
        navigationController?.pushViewController(vc, animated: true)
    }

    /// Navigate to SecurityExit screen (MTD-SPECIFIC!)
    /// iOS-compliant exit screen for critical security threats
    /// RN equivalent: NavigationService.reset('SecurityExit')
    func showSecurityExit() {
        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "SecurityExitViewController"
        ) as? SecurityExitViewController else {
            print("AppCoordinator: Failed to instantiate SecurityExitViewController")
            return
        }

        // Reset stack to SecurityExit only (RN: navigation.reset)
        // Cannot go back from this screen
        navigationController?.setViewControllers([vc], animated: true)
    }

    // MARK: - MFA Navigation Methods

    /// Navigate to CheckUser screen (MFA-SPECIFIC!)
    /// - Parameters:
    ///   - userNames: List of previously logged in users
    ///   - recentlyLoggedInUser: Most recently logged in user
    ///   - response: Challenge response from SDK
    ///   - error: Error object from SDK
    func showCheckUser(userNames: [String], recentlyLoggedInUser: String, response: RDNAChallengeResponse, error: RDNAError) {
        // Check if CheckUserViewController is already on top (happens when SDK calls getUser again for retry)
        if let existingVC = navigationController?.topViewController as? CheckUserViewController {
            print("AppCoordinator: CheckUserViewController already visible, reconfiguring...")
            existingVC.reconfigure(userNames: userNames, recentlyLoggedInUser: recentlyLoggedInUser, response: response, error: error)
            return
        }

        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "CheckUserViewController"
        ) as? CheckUserViewController else {
            print("AppCoordinator: Failed to instantiate CheckUserViewController")
            return
        }

        vc.configure(userNames: userNames, recentlyLoggedInUser: recentlyLoggedInUser, response: response, error: error)
        navigationController?.pushViewController(vc, animated: true)
    }

    /// Navigate to ActivationCode screen (MFA-SPECIFIC!)
    /// - Parameters:
    ///   - userID: User ID requesting activation
    ///   - verificationKey: Verification key for activation code
    ///   - attemptsLeft: Number of attempts remaining
    ///   - response: Challenge response from SDK
    ///   - error: Error object from SDK
    func showActivationCode(userID: String, verificationKey: String, attemptsLeft: Int, response: RDNAChallengeResponse, error: RDNAError) {
        // Check if ActivationCodeViewController is already on top (happens when SDK calls getActivationCode again for retry)
        if let existingVC = navigationController?.topViewController as? ActivationCodeViewController {
            print("AppCoordinator: ActivationCodeViewController already visible, reconfiguring...")
            existingVC.reconfigure(userID: userID, verificationKey: verificationKey, attemptsLeft: attemptsLeft, response: response, error: error)
            return
        }

        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "ActivationCodeViewController"
        ) as? ActivationCodeViewController else {
            print("AppCoordinator: Failed to instantiate ActivationCodeViewController")
            return
        }

        vc.configure(userID: userID, verificationKey: verificationKey, attemptsLeft: attemptsLeft, response: response, error: error)
        navigationController?.pushViewController(vc, animated: true)
    }

    /// Navigate to UserLDAConsent screen (MFA-SPECIFIC!)
    /// - Parameters:
    ///   - userID: User ID requesting LDA consent
    ///   - challengeMode: Challenge operation mode
    ///   - authenticationType: Type of LDA (fingerprint, face, etc.)
    ///   - response: Challenge response from SDK
    ///   - error: Error object from SDK
    func showUserLDAConsent(userID: String, challengeMode: RDNAChallengeOpMode, authenticationType: RDNALDACapabilities, response: RDNAChallengeResponse, error: RDNAError) {
        // Check if UserLDAConsentViewController is already on top (happens when SDK calls getUserConsentForLDA again for retry)
        if let existingVC = navigationController?.topViewController as? UserLDAConsentViewController {
            print("AppCoordinator: UserLDAConsentViewController already visible, reconfiguring...")
            existingVC.reconfigure(userID: userID, challengeMode: challengeMode, authenticationType: authenticationType, response: response, error: error)
            return
        }

        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "UserLDAConsentViewController"
        ) as? UserLDAConsentViewController else {
            print("AppCoordinator: Failed to instantiate UserLDAConsentViewController")
            return
        }

        vc.configure(userID: userID, challengeMode: challengeMode, authenticationType: authenticationType, response: response, error: error)
        navigationController?.pushViewController(vc, animated: true)
    }

    /// Navigate to SetPassword, VerifyPassword, or UpdateExpiryPassword screen (MFA-SPECIFIC!)
    /// - Parameters:
    ///   - userID: User ID setting/verifying password
    ///   - challengeMode: .CHALLENGE_OP_SET (creation), .CHALLENGE_OP_VERIFY (verification), or .OP_UPDATE_ON_EXPIRY (password expiry)
    ///   - attemptsLeft: Number of attempts remaining
    ///   - response: Challenge response from SDK
    ///   - error: Error object from SDK
    func showPasswordScreen(userID: String, challengeMode: RDNAChallengeOpMode, attemptsLeft: Int, response: RDNAChallengeResponse, error: RDNAError) {
        // ⭐ PASSWORD EXPIRY CHECK - challengeMode=4 (RDNA_OP_UPDATE_ON_EXPIRY)
        // When password is expired, SDK triggers getPassword with challengeMode=4
        // Route to UpdateExpiryPasswordViewController instead of SetPassword/VerifyPassword
        if challengeMode == .OP_UPDATE_ON_EXPIRY {
            print("AppCoordinator: Password expiry detected (challengeMode=4), routing to UpdateExpiryPasswordViewController")
            self.showUpdateExpiryPassword(userID: userID, challengeMode: challengeMode, attemptsLeft: attemptsLeft, response: response, error: error)
            return
        }

        // ⭐ PASSWORD UPDATE CHECK - challengeMode=2 (RDNA_OP_UPDATE_CREDENTIALS)
        // When user initiates password update from menu, SDK triggers getPassword with challengeMode=2
        // Route to UpdatePasswordViewController
        if challengeMode == .OP_UPDATE_CREDENTIALS {
            print("AppCoordinator: Password update flow detected (challengeMode=2), routing to UpdatePasswordViewController")
            self.showUpdatePassword(userID: userID, challengeMode: challengeMode, attemptsLeft: attemptsLeft, response: response, error: error)
            return
        }

        let isSetMode = (challengeMode == .CHALLENGE_OP_SET)

        // Check if the correct password screen is already on top (happens when SDK calls getPassword again for retry)
        if isSetMode, let existingVC = navigationController?.topViewController as? SetPasswordViewController {
            print("AppCoordinator: SetPasswordViewController already visible, reconfiguring...")
            existingVC.reconfigure(userID: userID, challengeMode: challengeMode, attemptsLeft: attemptsLeft, response: response, error: error)
            return
        } else if !isSetMode, let existingVC = navigationController?.topViewController as? VerifyPasswordViewController {
            print("AppCoordinator: VerifyPasswordViewController already visible, reconfiguring...")
            existingVC.reconfigure(userID: userID, challengeMode: challengeMode, attemptsLeft: attemptsLeft, response: response, error: error)
            return
        }

        let viewControllerID: String
        if isSetMode {
            viewControllerID = "SetPasswordViewController"
        } else {
            viewControllerID = "VerifyPasswordViewController"
        }

        guard let vc = storyboard.instantiateViewController(withIdentifier: viewControllerID) as? UIViewController else {
            print("AppCoordinator: Failed to instantiate \(viewControllerID)")
            return
        }

        // Configure based on type
        if let setPasswordVC = vc as? SetPasswordViewController {
            setPasswordVC.configure(userID: userID, challengeMode: challengeMode, attemptsLeft: attemptsLeft, response: response, error: error)
        } else if let verifyPasswordVC = vc as? VerifyPasswordViewController {
            verifyPasswordVC.configure(userID: userID, challengeMode: challengeMode, attemptsLeft: attemptsLeft, response: response, error: error)
        }

        navigationController?.pushViewController(vc, animated: true)
    }

    /// Navigate to UpdateExpiryPassword screen (PASSWORD-EXPIRY-SPECIFIC!) ⭐
    /// Triggered by getPassword SDK event when challengeMode=4 (RDNA_OP_UPDATE_ON_EXPIRY)
    /// - Parameters:
    ///   - userID: User ID updating expired password
    ///   - challengeMode: Should be .OP_UPDATE_ON_EXPIRY (value 4)
    ///   - attemptsLeft: Number of attempts remaining
    ///   - response: Challenge response from SDK
    ///   - error: Error object from SDK
    func showUpdateExpiryPassword(userID: String, challengeMode: RDNAChallengeOpMode, attemptsLeft: Int, response: RDNAChallengeResponse, error: RDNAError) {
        // Check if UpdateExpiryPasswordViewController is already on top (happens when SDK re-triggers for retry)
        if let existingVC = navigationController?.topViewController as? UpdateExpiryPasswordViewController {
            print("AppCoordinator: UpdateExpiryPasswordViewController already visible, reconfiguring...")
            existingVC.reconfigure(
                userID: userID,
                challengeMode: challengeMode,
                attemptsLeft: attemptsLeft,
                response: response,
                error: error
            )
            return
        }

        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "UpdateExpiryPasswordViewController"
        ) as? UpdateExpiryPasswordViewController else {
            print("AppCoordinator: Failed to instantiate UpdateExpiryPasswordViewController")
            return
        }

        // Configure with data (RN: route.params)
        vc.titleText = "Update Expired Password"
        vc.subtitleText = "Your password has expired. Please update it to continue."
        vc.configure(
            userID: userID,
            challengeMode: challengeMode,
            attemptsLeft: attemptsLeft,
            response: response,
            error: error
        )

        // Push to stack (RN: navigation.navigate)
        navigationController?.pushViewController(vc, animated: true)
    }

    /// Navigate to UpdatePassword screen (UPDATE-PASSWORD-SPECIFIC!)
    /// Triggered by getPassword SDK event when challengeMode=2 (RDNA_OP_UPDATE_CREDENTIALS)
    /// - Parameters:
    ///   - userID: User ID updating password
    ///   - challengeMode: Should be .OP_UPDATE_CREDENTIALS (value 2)
    ///   - attemptsLeft: Number of attempts remaining
    ///   - response: Challenge response from SDK
    ///   - error: Error object from SDK
    func showUpdatePassword(userID: String, challengeMode: RDNAChallengeOpMode, attemptsLeft: Int, response: RDNAChallengeResponse, error: RDNAError) {
        // Check if UpdatePasswordViewController is already on top (happens when SDK re-triggers for retry)
        if let existingVC = navigationController?.topViewController as? UpdatePasswordViewController {
            print("AppCoordinator: UpdatePasswordViewController already visible, reconfiguring...")
            existingVC.reconfigure(
                userID: userID,
                challengeMode: challengeMode,
                attemptsLeft: attemptsLeft,
                response: response,
                error: error
            )
            return
        }

        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "UpdatePasswordViewController"
        ) as? UpdatePasswordViewController else {
            print("AppCoordinator: Failed to instantiate UpdatePasswordViewController")
            return
        }

        // Configure with data (RN: route.params)
        vc.configure(
            userID: userID,
            challengeMode: challengeMode,
            attemptsLeft: attemptsLeft,
            response: response,
            error: error
        )

        // Push to stack (RN: navigation.navigate)
        navigationController?.pushViewController(vc, animated: true)
    }

    /// Extract password policy from challenge response
    private func extractPasswordPolicy(from response: RDNAChallengeResponse) -> String? {
        // Look for RELID_PASSWORD_POLICY in response info
        let infoArray = response.info

        for info in infoArray {
            if info.infoKey == "RELID_PASSWORD_POLICY" {
                return info.infoMessage
            }
        }

        return nil
    }

    /// Navigate to Dashboard screen (MFA-SPECIFIC!)
    /// - Parameters:
    ///   - userID: User ID that logged in
    ///   - response: Challenge response from SDK
    ///   - error: Error object from SDK
    func showDashboard(userID: String, response: RDNAChallengeResponse, error: RDNAError) {
        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "DashboardViewController"
        ) as? DashboardViewController else {
            print("AppCoordinator: Failed to instantiate DashboardViewController")
            return
        }

        vc.configure(userID: userID, response: response, error: error)
        navigationController?.pushViewController(vc, animated: true)
    }

    /// Pop back to Dashboard screen
    /// Used after successful password update or other operations
    private func popToDashboard() {
        print("AppCoordinator - Popping to Dashboard")

        // Find DashboardViewController in stack
        if let navController = navigationController {
            for viewController in navController.viewControllers {
                if viewController is DashboardViewController {
                    navController.popToViewController(viewController, animated: true)
                    return
                }
            }
        }

        // If not found, pop to root
        navigationController?.popToRootViewController(animated: true)
    }

    // MARK: - Additional Device Activation Navigation Methods (MFA-ADDITIONAL-DEVICE-SPECIFIC!)

    /// Navigate to VerifyAuth screen (ADDITIONAL-DEVICE-SPECIFIC!)
    /// Triggered by addNewDeviceOptions SDK event for REL-ID Verify activation
    /// - Parameters:
    ///   - userID: User ID attempting device activation
    ///   - options: Device activation options (typically ["REL-ID Verify"])
    ///   - info: Challenge info configured in backend
    func showVerifyAuth(userID: String, options: [String], info: [RDNAChallengeInfo]) {
        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "VerifyAuthViewController"
        ) as? VerifyAuthViewController else {
            print("AppCoordinator: Failed to instantiate VerifyAuthViewController")
            return
        }

        // Pass parameters (RN: route.params)
        vc.responseData = (userID: userID, options: options, info: info)
        vc.screenTitle = "Additional Device Activation"
        vc.screenSubtitle = "Activate this device for secure access"

        // Push to stack (RN: navigation.navigate)
        navigationController?.pushViewController(vc, animated: true)
    }

    /// Navigate to GetNotifications screen (ADDITIONAL-DEVICE-SPECIFIC!)
    /// Displays server notifications with action handling
    /// Typically accessed from Dashboard drawer menu
    /// - Parameters:
    ///   - userID: Current user ID
    ///   - sessionID: Current session ID
    ///   - sessionType: Session type (0 = app, 1 = user)
    ///   - jwtToken: JWT token string
    func showGetNotifications(userID: String, sessionID: String, sessionType: Int, jwtToken: String) {
        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "GetNotificationsViewController"
        ) as? GetNotificationsViewController else {
            print("AppCoordinator: Failed to instantiate GetNotificationsViewController")
            return
        }

        // Pass parameters (RN: route.params)
        vc.userID = userID
        vc.sessionID = sessionID
        vc.sessionType = sessionType
        vc.jwtToken = jwtToken

        // Push to stack (RN: navigation.navigate)
        navigationController?.pushViewController(vc, animated: true)
    }

    /// Navigate to NotificationHistory screen (NOTIFICATION-HISTORY-SPECIFIC!)
    /// Displays notification history with filtering and details
    /// Typically accessed from Dashboard drawer menu
    /// - Parameters:
    ///   - userID: Current user ID
    ///   - sessionID: Current session ID
    ///   - sessionType: Session type (0 = app, 1 = user)
    ///   - jwtToken: JWT token string
    func showNotificationHistory(userID: String, sessionID: String, sessionType: Int, jwtToken: String) {
        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "NotificationHistoryViewController"
        ) as? NotificationHistoryViewController else {
            print("AppCoordinator: Failed to instantiate NotificationHistoryViewController")
            return
        }

        // Pass parameters (RN: route.params)
        vc.userID = userID
        vc.sessionID = sessionID
        vc.sessionType = sessionType
        vc.jwtToken = jwtToken

        // Push to stack (RN: navigation.navigate)
        navigationController?.pushViewController(vc, animated: true)
    }

    /// Navigate to LDA Toggling screen (MFA-LDA-TOGGLING-SPECIFIC!)
    /// Displays authentication capabilities with toggle switches
    /// Typically accessed from Dashboard drawer menu
    /// - Parameters:
    ///   - userID: Current user ID
    ///   - sessionID: Current session ID
    ///   - sessionType: Session type (0 = app, 1 = user)
    ///   - jwtToken: JWT token string
    func showLDAToggling(userID: String, sessionID: String, sessionType: Int, jwtToken: String) {
        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "LDATogglingViewController"
        ) as? LDATogglingViewController else {
            print("AppCoordinator: Failed to instantiate LDATogglingViewController")
            return
        }

        // Pass parameters (RN: route.params)
        vc.userID = userID
        vc.sessionID = sessionID
        vc.jwtToken = jwtToken

        // Push to stack (RN: navigation.navigate)
        navigationController?.pushViewController(vc, animated: true)
    }

    // MARK: - Data Signing Navigation Methods (DATA-SIGNING-SPECIFIC!)

    /// Navigate to Data Signing Input screen
    /// Displays form for entering payload and authentication parameters
    /// Typically accessed from Dashboard drawer menu
    func showDataSigningInput() {
        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "DataSigningInputViewController"
        ) as? DataSigningInputViewController else {
            print("AppCoordinator: Failed to instantiate DataSigningInputViewController")
            return
        }

        // Push to stack (RN: navigation.navigate('DataSigningInput'))
        navigationController?.pushViewController(vc, animated: true)
    }

    /// Navigate to Data Signing Result screen
    /// Displays signed data with signature details
    /// - Parameter dataSigningDetails: Signed data details from SDK
    func showDataSigningResult(dataSigningDetails: RDNADataSigningDetails) {
        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "DataSigningResultViewController"
        ) as? DataSigningResultViewController else {
            print("AppCoordinator: Failed to instantiate DataSigningResultViewController")
            return
        }

        // Pass parameters (RN: route.params)
        vc.dataSigningDetails = dataSigningDetails

        // Push to stack (RN: navigation.navigate('DataSigningResult', { dataSigningDetails }))
        navigationController?.pushViewController(vc, animated: true)
    }

    // Note: Password challenge modal for data signing (challengeMode=12) is handled at screen level
    // See PasswordChallengeModalViewController.show() - same pattern as LDA toggling

    // MARK: - Device Management Navigation Methods (DEVICE-MANAGEMENT-SPECIFIC!)

    /// Navigate to Device Management screen
    /// Displays list of registered devices for the user
    /// Typically accessed from Dashboard drawer menu
    /// - Parameters:
    ///   - userID: Current logged in user ID
    ///   - sessionID: Current session ID
    ///   - sessionType: Current session type
    ///   - jwtToken: Current JWT token
    func showDeviceManagement(userID: String, sessionID: String, sessionType: Int, jwtToken: String) {
        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "DeviceManagementViewController"
        ) as? DeviceManagementViewController else {
            print("AppCoordinator: Failed to instantiate DeviceManagementViewController")
            return
        }

        // Pass parameters (RN: route.params)
        vc.userID = userID

        // Push to stack (RN: navigation.navigate('DeviceManagement', { userID }))
        navigationController?.pushViewController(vc, animated: true)
    }

    /// Navigate to Device Detail screen
    /// Displays detailed information about a specific device with rename/delete actions
    /// - Parameters:
    ///   - device: Device to display details for
    ///   - userID: Current logged in user ID
    ///   - isCoolingPeriodActive: Whether cooling period is active
    ///   - coolingPeriodEndTimestamp: Cooling period end timestamp
    ///   - from: Source view controller
    func showDeviceDetail(device: RDNADeviceDetails, userID: String, isCoolingPeriodActive: Bool, coolingPeriodEndTimestamp: TimeInterval, from viewController: UIViewController) {
        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "DeviceDetailViewController"
        ) as? DeviceDetailViewController else {
            print("AppCoordinator: Failed to instantiate DeviceDetailViewController")
            return
        }

        // Pass parameters (RN: route.params)
        vc.device = device
        vc.userID = userID
        vc.isCoolingPeriodActive = isCoolingPeriodActive
        vc.coolingPeriodEndTimestamp = coolingPeriodEndTimestamp

        // Push to stack (RN: navigation.navigate('DeviceDetailScreen', { device, userID, ... }))
        viewController.navigationController?.pushViewController(vc, animated: true)
    }

    // MARK: - Global Callback Navigation

    /// Setup global SDK callback navigation (MFA-COMPLETE!)
    /// Registers all SDK event handlers for automatic event-driven navigation
    /// This mirrors the SDKEventProvider.tsx functionality from React Native
    private func setupGlobalCallbackNavigation() {

        // MARK: Initialize Handlers (from relid-initialize)

        // RDNADelegateManager.shared.onInitializeProgress handled in TutorialHomeViewController
        // RDNADelegateManager.shared.onInitializeError handled in TutorialHomeViewController

        RDNADelegateManager.shared.onInitialized = { [weak self] response in
            print("AppCoordinator - onInitialized called")

            // INTERNATIONALIZATION: Sync LanguageManager with SDK languages
            let additionalInfo = response.additionalInfo
            if let supportedLanguages = additionalInfo.supportedLanguage as? [RDNASupportedLanguage] {
                let selectedLanguage = additionalInfo.selectedLanguage
                print("AppCoordinator - Syncing LanguageManager with SDK languages")
                print("  SDK Languages count: \(supportedLanguages.count)")
                print("  SDK Selected language: \(selectedLanguage)")

                // Update LanguageManager with SDK's language data
                LanguageManager.shared.updateFromSDKInitialization(
                    sdkLanguages: supportedLanguages,
                    selectedLanguageCode: selectedLanguage
                )
            }

            // For MFA codelab, onInitialized does NOT navigate to success screen
            // Instead, it triggers the MFA flow via getUser callback
            // The success screen is only shown for relid-initialize codelab
            print("App session created - waiting for MFA flow to begin")
        }

        // MARK: MFA Flow Handlers (Event-Driven Navigation)

        RDNADelegateManager.shared.onGetUser = { [weak self] userNames, recentlyLoggedInUser, response, error in
            print("AppCoordinator - onGetUser called")
            self?.showCheckUser(
                userNames: userNames,
                recentlyLoggedInUser: recentlyLoggedInUser,
                response: response,
                error: error
            )
        }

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

        RDNADelegateManager.shared.onGetPassword = { [weak self] userID, challengeMode, attemptsLeft, response, error in
            print("AppCoordinator - onGetPassword called (mode: \(challengeMode.rawValue))")
            self?.showPasswordScreen(
                userID: userID,
                challengeMode: challengeMode,
                attemptsLeft: attemptsLeft,
                response: response,
                error: error
            )
        }


        RDNADelegateManager.shared.onUserLoggedIn = { [weak self] userID, response, error in
            print("AppCoordinator - onUserLoggedIn called")
            self?.showDashboard(userID: userID, response: response, error: error)
        }

        RDNADelegateManager.shared.onUserLoggedOff = { [weak self] response, error in
            print("AppCoordinator - onUserLoggedOff called")
            // Navigate back to home
            //self?.showTutorialHome()
        }

        RDNADelegateManager.shared.onCredentialsAvailableForUpdate = { [weak self] userID, options, error in
            print("AppCoordinator - Credentials available for update: \(options)")

            if error.longErrorCode == 0 {
                // Success - store available credentials
                CredentialUpdateManager.shared.setAvailableCredentials(options)
                print("AppCoordinator - Stored credentials, menu will show Update Password option")
            } else {
                print("AppCoordinator - Error getting credentials: \(error.errorString)")
            }
        }

        // Note: onUpdateCredentialResponse is handled in UpdatePasswordViewController

        // MARK: Additional Device Activation Handlers (MFA-ADDITIONAL-DEVICE-SPECIFIC!)

        RDNADelegateManager.shared.onAddNewDeviceOptions = { [weak self] userID, options, info in
            print("AppCoordinator - onAddNewDeviceOptions called (REL-ID Verify)")
            print("  User: \(userID)")
            print("  Options: \(options)")
            self?.showVerifyAuth(userID: userID, options: options, info: info)
        }

        // MARK: MTD Handlers

        RDNADelegateManager.shared.onTerminateWithThreats = { [weak self] threats in
            print("AppCoordinator - onTerminateWithThreats called (critical threats)")
            // Navigate to security exit screen
            self?.showSecurityExit()
        }

        // onUserConsentThreats handled via ThreatDetectionViewController modal
    }

    // MARK: - Utility Methods

    /// Check if navigation is ready
    func isReady() -> Bool {
        return navigationController != nil
    }

    /// Get current view controller
    /// RN equivalent: navigationRef.getCurrentRoute()
    func getCurrentViewController() -> UIViewController? {
        return navigationController?.topViewController
    }
}
