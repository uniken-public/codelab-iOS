//
//  UserLDAConsentViewController.swift
//  relidcodelab
//
//  Transformed from: reactnative/relid-MFA/src/tutorial/screens/mfa/UserLDAConsentScreen.tsx
//  Purpose: Biometric (LDA) consent screen for MFA authentication flow
//

import UIKit
import RELID

/// UserLDAConsentViewController - Biometric authentication consent screen
/// Triggered by SDK's getUserConsentForLDA callback
class UserLDAConsentViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var resultContainerView: UIView!
    @IBOutlet weak var resultLabel: UILabel!
    @IBOutlet weak var messageContainerView: UIView!
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var infoContainerView: UIView!
    @IBOutlet weak var userInfoLabel: UILabel!
    @IBOutlet weak var userInfoValue: UILabel!
    @IBOutlet weak var authTypeInfoLabel: UILabel!
    @IBOutlet weak var authTypeInfoValue: UILabel!
    @IBOutlet weak var approveButton: UIButton!
    @IBOutlet weak var rejectButton: UIButton!
    @IBOutlet weak var helpContainerView: UIView!
    @IBOutlet weak var helpLabel: UILabel!
    @IBOutlet weak var closeButton: UIButton!

    // MARK: - Properties

    private var userID: String = ""
    private var challengeMode: RDNAChallengeOpMode = .CHALLENGE_OP_SET
    private var authenticationType: RDNALDACapabilities = .RDNA_LDA_INVALID
    private var response: RDNAChallengeResponse?
    private var error: RDNAError?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        updateInfoLabels()

        // Check and display errors/success message
        checkAndDisplayErrors()
    }

    // MARK: - Setup

    private func setupUI() {
        // Background color - matches RN
        view.backgroundColor = UIColor(hex: "#f8f9fa")

        // Title - matches RN: fontSize: 28, fontWeight: 'bold', color: '#2c3e50'
        titleLabel.font = .boldSystemFont(ofSize: 28)
        titleLabel.textColor = UIColor(hex: "#2c3e50")
        titleLabel.textAlignment = .center

        // Subtitle - matches RN: fontSize: 16, color: '#7f8c8d'
        subtitleLabel.font = .systemFont(ofSize: 16)
        subtitleLabel.textColor = UIColor(hex: "#7f8c8d")
        subtitleLabel.numberOfLines = 0
        subtitleLabel.textAlignment = .center

        // Result container (StatusBanner equivalent) - hidden by default
        resultContainerView.layer.cornerRadius = 8
        resultContainerView.isHidden = true

        // Result label
        resultLabel.font = .systemFont(ofSize: 14, weight: .medium)
        resultLabel.textAlignment = .center
        resultLabel.numberOfLines = 0

        // Message container - matches RN: white bg, 12px radius, shadow
        messageContainerView.backgroundColor = .white
        messageContainerView.layer.cornerRadius = 12
        messageContainerView.layer.shadowColor = UIColor.black.cgColor
        messageContainerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        messageContainerView.layer.shadowOpacity = 0.1
        messageContainerView.layer.shadowRadius = 4
        messageContainerView.layer.masksToBounds = false

        // Message label - matches RN: fontSize 16, color #2c3e50, centered
        messageLabel.font = .systemFont(ofSize: 16)
        messageLabel.textColor = UIColor(hex: "#2c3e50")
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0

        // Info container - matches RN: #ecf0f1 bg, 8px radius
        infoContainerView.backgroundColor = UIColor(hex: "#ecf0f1")
        infoContainerView.layer.cornerRadius = 8

        // Info labels - matches RN: fontSize 14, bold, #7f8c8d
        userInfoLabel.text = "User:"
        userInfoLabel.font = .boldSystemFont(ofSize: 14)
        userInfoLabel.textColor = UIColor(hex: "#7f8c8d")

        authTypeInfoLabel.text = "Authentication Type:"
        authTypeInfoLabel.font = .boldSystemFont(ofSize: 14)
        authTypeInfoLabel.textColor = UIColor(hex: "#7f8c8d")

        // Info values - matches RN: fontSize 16, #2c3e50
        userInfoValue.font = .systemFont(ofSize: 16)
        userInfoValue.textColor = UIColor(hex: "#2c3e50")

        authTypeInfoValue.font = .systemFont(ofSize: 16)
        authTypeInfoValue.textColor = UIColor(hex: "#2c3e50")

        // Approve button - matches RN success button: #27ae60 bg
        approveButton.setTitle("Approve", for: .normal)
        approveButton.titleLabel?.font = .boldSystemFont(ofSize: 16)
        approveButton.backgroundColor = UIColor(hex: "#27ae60")
        approveButton.setTitleColor(.white, for: .normal)
        approveButton.layer.cornerRadius = 8
        approveButton.contentEdgeInsets = UIEdgeInsets(top: 16, left: 0, bottom: 16, right: 0)

        // Reject button - matches RN danger button: #e74c3c bg
        rejectButton.setTitle("Reject", for: .normal)
        rejectButton.titleLabel?.font = .boldSystemFont(ofSize: 16)
        rejectButton.backgroundColor = UIColor(hex: "#e74c3c")
        rejectButton.setTitleColor(.white, for: .normal)
        rejectButton.layer.cornerRadius = 8
        rejectButton.contentEdgeInsets = UIEdgeInsets(top: 16, left: 0, bottom: 16, right: 0)

        // Help container - matches RN: #e8f4f8 bg, 8px radius
        helpContainerView.backgroundColor = UIColor(hex: "#e8f4f8")
        helpContainerView.layer.cornerRadius = 8

        // Help label - matches RN: fontSize 14, #2c3e50, centered
        helpLabel.font = .systemFont(ofSize: 14)
        helpLabel.textColor = UIColor(hex: "#2c3e50")
        helpLabel.textAlignment = .center
        helpLabel.numberOfLines = 0

        // Close button - matches RN CloseButton
        closeButton.setTitle("✕", for: .normal)
        closeButton.titleLabel?.font = .boldSystemFont(ofSize: 18)
        closeButton.setTitleColor(UIColor(hex: "#666"), for: .normal)
        closeButton.backgroundColor = UIColor(white: 0, alpha: 0.1)
        closeButton.layer.cornerRadius = 20 // 40x40 circle
        closeButton.layer.borderWidth = 1
        closeButton.layer.borderColor = UIColor(white: 0, alpha: 0.2).cgColor
    }

    private func updateInfoLabels() {
        // Get authentication type name
        let authTypeName = getAuthenticationTypeName(authenticationType)

        // Update title dynamically
        titleLabel.text = "\(authTypeName) Consent"

        // Update info values
        userInfoValue.text = userID
        authTypeInfoValue.text = authTypeName

        // Update message based on auth type
        let message: String
        switch authenticationType {
        case .RDNA_LDA_FINGERPRINT:
            message = "Do you want to enable Touch ID for faster and more secure access to this application?"
        case .RDNA_LDA_FACE:
            message = "Do you want to enable Face ID for faster and more secure access to this application?"
        case .RDNA_LDA_PATTERN:
            message = "Do you want to enable Pattern authentication for faster and more secure access to this application?"
        case .RDNA_LDA_DEVICE_PASSCODE:
            message = "Do you want to enable Device Passcode for faster and more secure access to this application?"
        case .RDNA_LDA_BIOMETRIC:
            message = "Do you want to enable Device Biometric for faster and more secure access to this application?"
        default:
            message = "Do you want to enable Local Device Authentication for faster and more secure access to this application?"
        }
        messageLabel.text = message

        // Update help text
        helpLabel.text = "By approving, you enable \(authTypeName) for this application, providing faster and more secure access to your account."
    }

    // MARK: - Public Methods

    /// Configure the view controller with callback data
    /// - Parameters:
    ///   - userID: User ID requesting LDA consent
    ///   - challengeMode: Challenge operation mode
    ///   - authenticationType: Type of LDA (fingerprint, face, pattern, etc.)
    ///   - response: Challenge response from SDK
    ///   - error: Error object from SDK
    func configure(userID: String, challengeMode: RDNAChallengeOpMode, authenticationType: RDNALDACapabilities, response: RDNAChallengeResponse, error: RDNAError) {
        self.userID = userID
        self.challengeMode = challengeMode
        self.authenticationType = authenticationType
        self.response = response
        self.error = error

        // Update UI if view is loaded
        if isViewLoaded {
            updateInfoLabels()
            checkAndDisplayErrors()
        }
    }

    /// Reconfigure with new data (called when SDK calls getUserConsentForLDA again for retry)
    /// - Parameters:
    ///   - userID: User ID requesting LDA consent
    ///   - challengeMode: Challenge operation mode
    ///   - authenticationType: Type of LDA (fingerprint, face, pattern, etc.)
    ///   - response: Challenge response from SDK
    ///   - error: Error object from SDK
    func reconfigure(userID: String, challengeMode: RDNAChallengeOpMode, authenticationType: RDNALDACapabilities, response: RDNAChallengeResponse, error: RDNAError) {
        self.userID = userID
        self.challengeMode = challengeMode
        self.authenticationType = authenticationType
        self.response = response
        self.error = error

        // Update UI
        updateInfoLabels()
        checkAndDisplayErrors()
    }

    // MARK: - Actions

    @IBAction func approveTapped(_ sender: UIButton) {
        submitConsent(shouldEnrollLDA: true)
    }

    @IBAction func rejectTapped(_ sender: UIButton) {
        submitConsent(shouldEnrollLDA: false)
    }

    @IBAction func closeTapped(_ sender: UIButton) {
        // Reset auth state
        // Note: resetAuthState() triggers SDK getUser callback which handles navigation
        let error = RDNAService.shared.resetAuthState()

        if error.longErrorCode != 0 {
            // Error occurred - show error
            showAlert(title: "Error", message: error.errorString ?? "Failed to reset auth state")
            return
        }

        // Success - SDK will trigger getUser callback for navigation
    }

    // MARK: - Helper Methods

    /// Check for API and status errors, display if found
    /// Error handling pattern from RN: Check API error first, then status error
    /// RN equivalent: RDNAEventUtils.hasApiError() then RDNAEventUtils.hasStatusError()
    private func checkAndDisplayErrors() {
        guard let response = response, let error = error else { return }

        // 1. Check API error first
        if error.longErrorCode != 0 {
            let errorMessage = error.errorString ?? "Failed to get LDA consent. Please try again."
            showResult(errorMessage, isSuccess: false)
            return
        }

        // 2. Check status error (statusCode 100 = success)
        if response.status.statusCode != 100 {
            let errorMessage = response.status.statusMessage
            showResult(errorMessage, isSuccess: false)
            return
        }
    }

    private func submitConsent(shouldEnrollLDA: Bool) {
        // Call SDK setUserConsentForLDA method
        let error = RDNAService.shared.setUserConsentForLDA(
            shouldEnrollLDA: shouldEnrollLDA,
            challengeMode: challengeMode,
            authenticationType: authenticationType
        )

        if error.longErrorCode != 0 {
            // Error occurred
            showAlert(title: "Error", message: error.errorString ?? "Failed to submit consent")
        }
        // Success case will trigger SDK callback and navigate automatically
    }

    private func getAuthenticationTypeName(_ type: RDNALDACapabilities) -> String {
        switch type {
        case .RDNA_LDA_FINGERPRINT:
            return "Touch ID"
        case .RDNA_LDA_FACE:
            return "Face ID"
        case .RDNA_LDA_PATTERN:
            return "Pattern"
        case .RDNA_LDA_SSKB_PASSWORD:
            return "Password"
        case .RDNA_SEC_QA:
            return "Security Questions"
        case .RDNA_LDA_DEVICE_PASSCODE:
            return "Device Passcode"
        case .RDNA_DEVICE_LDA:
            return "Device Biometric"
        case .RDNA_LDA_BIOMETRIC:
            return "Biometric"
        default:
            return "Unknown"
        }
    }

    /// Show result banner (StatusBanner equivalent)
    private func showResult(_ message: String, isSuccess: Bool) {
        resultLabel.text = message

        if isSuccess {
            // Success - matches RN StatusBanner success styles
            resultContainerView.backgroundColor = UIColor(hex: "#f0f8f0")
            let leftBorder = CALayer()
            leftBorder.backgroundColor = UIColor(hex: "#27ae60")?.cgColor
            leftBorder.frame = CGRect(x: 0, y: 0, width: 4, height: resultContainerView.frame.height)
            leftBorder.name = "resultLeftBorder"
            resultContainerView.layer.sublayers?.removeAll(where: { $0.name == "resultLeftBorder" })
            resultContainerView.layer.addSublayer(leftBorder)
            resultLabel.textColor = UIColor(hex: "#27ae60")
        } else {
            // Error - matches RN StatusBanner error styles
            resultContainerView.backgroundColor = UIColor(hex: "#fff0f0")
            let leftBorder = CALayer()
            leftBorder.backgroundColor = UIColor(hex: "#e74c3c")?.cgColor
            leftBorder.frame = CGRect(x: 0, y: 0, width: 4, height: resultContainerView.frame.height)
            leftBorder.name = "resultLeftBorder"
            resultContainerView.layer.sublayers?.removeAll(where: { $0.name == "resultLeftBorder" })
            resultContainerView.layer.addSublayer(leftBorder)
            resultLabel.textColor = UIColor(hex: "#e74c3c")
        }

        resultContainerView.isHidden = false
    }

    private func hideResult() {
        resultContainerView.isHidden = true
        resultLabel.text = ""
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
