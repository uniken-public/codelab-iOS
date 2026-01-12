//
//  DashboardViewController.swift
//  relidcodelab
//
//  Transformed from: reactnative/relid-MFA/src/tutorial/screens/mfa/DashboardScreen.tsx
//  Purpose: Post-login dashboard displaying session info and logout option
//

import UIKit
import RELID

/// DashboardViewController - Post-login dashboard screen
/// Triggered by SDK's onUserLoggedIn callback
class DashboardViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var menuButton: UIButton!
    @IBOutlet weak var headerTitleLabel: UILabel!
    @IBOutlet weak var welcomeContainerView: UIView!
    @IBOutlet weak var welcomeTitleLabel: UILabel!
    @IBOutlet weak var welcomeSubtitleLabel: UILabel!
    @IBOutlet weak var userInfoLabel: UILabel!
    @IBOutlet weak var userInfoValue: UILabel!
    @IBOutlet weak var sessionContainerView: UIView!
    @IBOutlet weak var sessionTitleLabel: UILabel!
    @IBOutlet weak var sessionIDLabel: UILabel!
    @IBOutlet weak var sessionIDValue: UILabel!
    @IBOutlet weak var sessionTypeLabel: UILabel!
    @IBOutlet weak var sessionTypeValue: UILabel!
    @IBOutlet weak var loginTimeLabel: UILabel!
    @IBOutlet weak var loginTimeValue: UILabel!
    @IBOutlet weak var tokenContainerView: UIView!
    @IBOutlet weak var tokenTitleLabel: UILabel!
    @IBOutlet weak var accessTokenLabel: UILabel!
    @IBOutlet weak var accessTokenValue: UILabel!
    @IBOutlet weak var tokenTypeLabel: UILabel!
    @IBOutlet weak var tokenTypeValue: UILabel!
    @IBOutlet weak var expiresInLabel: UILabel!
    @IBOutlet weak var expiresInValue: UILabel!
    @IBOutlet weak var successContainerView: UIView!
    @IBOutlet weak var successLabel: UILabel!

    // MARK: - Properties

    private var userID: String = ""
    private var response: RDNAChallengeResponse?
    private var error: RDNAError?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupEventHandlers()
        MenuViewController.setupSideMenu(for: self)
        updateSessionInfo()
    }

    // MARK: - Event Handlers

    private func setupEventHandlers() {
        // Handle credentials available for update
        RDNADelegateManager.shared.onCredentialsAvailableForUpdate = { [weak self] userID, options, error in
            print("DashboardVC - Credentials available for update: \(options)")

            if error.longErrorCode == 0 {
                // Success - store available credentials
                CredentialUpdateManager.shared.setAvailableCredentials(options)
                print("DashboardVC - Stored credentials, menu will show Update Password option")
                // Menu will be refreshed when it's opened (viewDidLoad)
            } else {
                print("DashboardVC - Error getting credentials: \(error.errorString)")
            }
        }
    }

    // MARK: - Setup

    private func setupUI() {
        view.backgroundColor = UIColor(hex: "#f8f9fa")

        // Menu button - matches RN: 44x44, 22px radius, rgba(0,0,0,0.05)
        menuButton.setTitle("☰", for: .normal)
        menuButton.titleLabel?.font = .boldSystemFont(ofSize: 20)
        menuButton.setTitleColor(UIColor(hex: "#2c3e50"), for: .normal)
        menuButton.backgroundColor = UIColor(white: 0, alpha: 0.05)
        menuButton.layer.cornerRadius = 22

        // Header title - matches RN: fontSize 18, bold, #2c3e50
        headerTitleLabel.text = "Dashboard"
        headerTitleLabel.font = .boldSystemFont(ofSize: 18)
        headerTitleLabel.textColor = UIColor(hex: "#2c3e50")

        // Welcome container - matches RN: #e8f5e8 bg, 12px radius, #27ae60 left border
        welcomeContainerView.backgroundColor = UIColor(hex: "#e8f5e8")
        welcomeContainerView.layer.cornerRadius = 12
        let welcomeLeftBorder = CALayer()
        welcomeLeftBorder.backgroundColor = UIColor(hex: "#27ae60")?.cgColor
        welcomeLeftBorder.frame = CGRect(x: 0, y: 0, width: 4, height: welcomeContainerView.frame.height)
        welcomeLeftBorder.name = "welcomeLeftBorder"
        welcomeContainerView.layer.addSublayer(welcomeLeftBorder)

        // Welcome title - matches RN: fontSize 28, bold, #27ae60
        welcomeTitleLabel.text = "Welcome!"
        welcomeTitleLabel.font = .boldSystemFont(ofSize: 28)
        welcomeTitleLabel.textColor = UIColor(hex: "#27ae60")
        welcomeTitleLabel.textAlignment = .center

        // Welcome subtitle - matches RN: fontSize 16, #2c3e50
        welcomeSubtitleLabel.text = "You have successfully logged in"
        welcomeSubtitleLabel.font = .systemFont(ofSize: 16)
        welcomeSubtitleLabel.textColor = UIColor(hex: "#2c3e50")
        welcomeSubtitleLabel.textAlignment = .center

        // User info label - matches RN: fontSize 16, bold, #2c3e50
        userInfoLabel.text = "User:"
        userInfoLabel.font = .boldSystemFont(ofSize: 16)
        userInfoLabel.textColor = UIColor(hex: "#2c3e50")

        // User info value - matches RN: fontSize 18, bold, #27ae60
        userInfoValue.font = .boldSystemFont(ofSize: 18)
        userInfoValue.textColor = UIColor(hex: "#27ae60")

        // Session container - matches RN: white bg, 12px radius, shadow
        sessionContainerView.backgroundColor = .white
        sessionContainerView.layer.cornerRadius = 12
        sessionContainerView.layer.shadowColor = UIColor.black.cgColor
        sessionContainerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        sessionContainerView.layer.shadowOpacity = 0.1
        sessionContainerView.layer.shadowRadius = 4
        sessionContainerView.layer.masksToBounds = false

        // Session title - matches RN: fontSize 18, bold, #2c3e50, bottom border
        sessionTitleLabel.text = "Session Information"
        sessionTitleLabel.font = .boldSystemFont(ofSize: 18)
        sessionTitleLabel.textColor = UIColor(hex: "#2c3e50")

        // Info labels (left side) - matches RN: fontSize 14, #7f8c8d, weight 500
        [sessionIDLabel, sessionTypeLabel, loginTimeLabel].forEach { label in
            label?.font = .systemFont(ofSize: 14, weight: .medium)
            label?.textColor = UIColor(hex: "#7f8c8d")
        }
        sessionIDLabel.text = "Session ID:"
        sessionTypeLabel.text = "Session Type:"
        loginTimeLabel.text = "Login Time:"

        // Info values (right side) - matches RN: fontSize 14, bold, #2c3e50
        [sessionIDValue, sessionTypeValue, loginTimeValue].forEach { label in
            label?.font = .boldSystemFont(ofSize: 14)
            label?.textColor = UIColor(hex: "#2c3e50")
            label?.textAlignment = .right
        }

        // Token container - matches RN: white bg, 12px radius, shadow
        tokenContainerView.backgroundColor = .white
        tokenContainerView.layer.cornerRadius = 12
        tokenContainerView.layer.shadowColor = UIColor.black.cgColor
        tokenContainerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        tokenContainerView.layer.shadowOpacity = 0.1
        tokenContainerView.layer.shadowRadius = 4
        tokenContainerView.layer.masksToBounds = false

        // Token title - matches RN: fontSize 18, bold, #2c3e50
        tokenTitleLabel.text = "Authentication Tokens"
        tokenTitleLabel.font = .boldSystemFont(ofSize: 18)
        tokenTitleLabel.textColor = UIColor(hex: "#2c3e50")

        // Token labels (left side)
        [accessTokenLabel, tokenTypeLabel, expiresInLabel].forEach { label in
            label?.font = .systemFont(ofSize: 14, weight: .medium)
            label?.textColor = UIColor(hex: "#7f8c8d")
        }
        accessTokenLabel.text = "Access Token:"
        tokenTypeLabel.text = "Token Type:"
        expiresInLabel.text = "Expires In:"

        // Token values (right side)
        [accessTokenValue, tokenTypeValue, expiresInValue].forEach { label in
            label?.font = .boldSystemFont(ofSize: 14)
            label?.textColor = UIColor(hex: "#2c3e50")
            label?.textAlignment = .right
        }

        // Success container - matches RN: #e8f4f8 bg, 12px radius, #3498db left border
        successContainerView.backgroundColor = UIColor(hex: "#e8f4f8")
        successContainerView.layer.cornerRadius = 12
        let successLeftBorder = CALayer()
        successLeftBorder.backgroundColor = UIColor(hex: "#3498db")?.cgColor
        successLeftBorder.frame = CGRect(x: 0, y: 0, width: 4, height: successContainerView.frame.height)
        successLeftBorder.name = "successLeftBorder"
        successContainerView.layer.addSublayer(successLeftBorder)

        // Success label - matches RN: fontSize 16, #2c3e50, centered
        successLabel.text = "Authentication completed successfully! Your session is now active and you can access all application features."
        successLabel.font = .systemFont(ofSize: 16)
        successLabel.textColor = UIColor(hex: "#2c3e50")
        successLabel.textAlignment = .center
        successLabel.numberOfLines = 0
    }

    private func updateSessionInfo() {
        // Update user info value
        userInfoValue.text = userID

        // Update session info from response
        if let response = response {
            // Session ID and Type (non-optional properties)
            let sessionInfo = response.sessionInfo
            sessionIDValue.text = sessionInfo.sessionID

            let sessionTypeName = getSessionTypeName(sessionInfo.sessionType)
            sessionTypeValue.text = sessionTypeName

            // Login time (current time)
            let dateFormatter = DateFormatter()
            dateFormatter.dateStyle = .medium
            dateFormatter.timeStyle = .medium
            loginTimeValue.text = dateFormatter.string(from: Date())

            // Token info (placeholder since we don't have actual JWT parsing)
            accessTokenValue.text = "Present"
            tokenTypeValue.text = "Bearer"
            expiresInValue.text = "3600 seconds"
        } else {
            // No response available
            sessionIDValue.text = "Not available"
            sessionTypeValue.text = "Not available"
            loginTimeValue.text = "N/A"
            accessTokenValue.text = "N/A"
            tokenTypeValue.text = "N/A"
            expiresInValue.text = "N/A"
        }
    }

    // MARK: - Public Methods

    /// Configure the view controller with login data
    /// - Parameters:
    ///   - userID: User ID that logged in
    ///   - response: Challenge response from SDK
    ///   - error: Error object from SDK
    func configure(userID: String, response: RDNAChallengeResponse, error: RDNAError) {
        self.userID = userID
        self.response = response
        self.error = error

        // After successful login, call getAllChallenges to check for credential updates
        print("DashboardVC - Calling getAllChallenges for user: \(userID)")
        let getAllError = RDNAService.shared.getAllChallenges(userID)
        if getAllError.longErrorCode == 0 {
            print("DashboardVC - GetAllChallenges successful, waiting for onCredentialsAvailableForUpdate")
        } else {
            print("DashboardVC - GetAllChallenges failed: \(getAllError.errorString)")
        }
    }

    /// Navigate to Notifications screen with session data
    func navigateToNotifications() {
        print("DashboardViewController - navigateToNotifications called")

        guard let response = response else {
            print("DashboardViewController - Cannot navigate: No response data")
            return
        }

        print("DashboardViewController - Response available, getting session info")
        let sessionInfo = response.sessionInfo

        print("DashboardViewController - Calling AppCoordinator.showGetNotifications")
        print("  userID: \(userID)")
        print("  sessionID: \(sessionInfo.sessionID)")
        print("  sessionType: \(sessionInfo.sessionType.rawValue)")

        AppCoordinator.shared.showGetNotifications(
            userID: userID,
            sessionID: sessionInfo.sessionID,
            sessionType: Int(sessionInfo.sessionType.rawValue),
            jwtToken: ""  // JWT token not available in RDNASession
        )
    }

    /// Navigate to Notification History screen with session data
    func navigateToNotificationHistory() {
        print("DashboardViewController - navigateToNotificationHistory called")

        guard let response = response else {
            print("DashboardViewController - Cannot navigate: No response data")
            return
        }

        print("DashboardViewController - Response available, getting session info")
        let sessionInfo = response.sessionInfo

        print("DashboardViewController - Calling AppCoordinator.showNotificationHistory")
        print("  userID: \(userID)")
        print("  sessionID: \(sessionInfo.sessionID)")
        print("  sessionType: \(sessionInfo.sessionType.rawValue)")

        AppCoordinator.shared.showNotificationHistory(
            userID: userID,
            sessionID: sessionInfo.sessionID,
            sessionType: Int(sessionInfo.sessionType.rawValue),
            jwtToken: ""  // JWT token not available in RDNASession
        )
    }

    /// Navigate to LDA Toggling screen with session data
    func navigateToLDAToggling() {
        print("DashboardViewController - navigateToLDAToggling called")

        guard let response = response else {
            print("DashboardViewController - Cannot navigate: No response data")
            return
        }

        print("DashboardViewController - Response available, getting session info")
        let sessionInfo = response.sessionInfo

        print("DashboardViewController - Calling AppCoordinator.showLDAToggling")
        print("  userID: \(userID)")
        print("  sessionID: \(sessionInfo.sessionID)")
        print("  sessionType: \(sessionInfo.sessionType.rawValue)")

        AppCoordinator.shared.showLDAToggling(
            userID: userID,
            sessionID: sessionInfo.sessionID,
            sessionType: Int(sessionInfo.sessionType.rawValue),
            jwtToken: response.additionalInfo.jwtJsonTokenInfo ?? ""
        )
    }

    /// Navigate to Device Management screen with session data
    func navigateToDeviceManagement() {
        print("DashboardViewController - navigateToDeviceManagement called")

        guard let response = response else {
            print("DashboardViewController - Cannot navigate: No response data")
            return
        }

        print("DashboardViewController - Response available, getting session info")
        let sessionInfo = response.sessionInfo

        print("DashboardViewController - Calling AppCoordinator.showDeviceManagement")
        print("  userID: \(userID)")
        print("  sessionID: \(sessionInfo.sessionID)")
        print("  sessionType: \(sessionInfo.sessionType.rawValue)")

        AppCoordinator.shared.showDeviceManagement(
            userID: userID,
            sessionID: sessionInfo.sessionID,
            sessionType: Int(sessionInfo.sessionType.rawValue),
            jwtToken: response.additionalInfo.jwtJsonTokenInfo ?? ""
        )
    }

    /// Get the current user ID
    /// - Returns: User ID string
    func getUserID() -> String? {
        return userID.isEmpty ? nil : userID
    }

    /// Get the current session data
    /// - Returns: RDNAChallengeResponse with session info
    func getSessionData() -> RDNAChallengeResponse? {
        return response
    }

    // MARK: - Actions

    @IBAction func menuTapped(_ sender: UIButton) {
        // Present side menu drawer
        print("DashboardViewController - Menu button tapped")
        MenuViewController.presentMenu(from: self)
    }

    // MARK: - Helper Methods

    private func confirmLogout() {
        let alert = UIAlertController(
            title: "Log Off",
            message: "Are you sure you want to log off from the application?",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Log Off", style: .destructive) { [weak self] _ in
            self?.performLogout()
        })

        present(alert, animated: true)
    }

    private func performLogout() {
        // Call SDK logOff method
        let error = RDNAService.shared.logOff(userID)

        if error.longErrorCode != 0 {
            // Error occurred
            showError(error.errorString ?? "Failed to logout")
        }
        // Success case will trigger SDK onUserLoggedOff callback
        // and navigate back to home automatically
    }

    private func getSessionTypeName(_ type: RDNASessionType) -> String {
        switch type {
        case .APP_SESSION:
            return "App Session"
        case .USER_SESSION:
            return "User Session"
        case .INVALID_SESSION:
            return "Invalid Session"
        @unknown default:
            return "Unknown"
        }
    }

    private func showError(_ message: String) {
        let alert = UIAlertController(
            title: "Logout Error",
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
