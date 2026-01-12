//
//  VerifyPasswordViewController.swift
//  relidcodelab
//
//  Transformed from: reactnative/relid-MFA/src/tutorial/screens/mfa/VerifyPasswordScreen.tsx
//  Purpose: Password verification screen for MFA authentication flow (login)
//

import UIKit
import RELID

/// VerifyPasswordViewController - Password verification screen
/// Triggered by SDK's getPassword callback with challengeMode = .CHALLENGE_OP_VERIFY
class VerifyPasswordViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var welcomeLabel: UILabel!
    @IBOutlet weak var userNameLabel: UILabel!
    @IBOutlet weak var attemptsContainerView: UIView!
    @IBOutlet weak var attemptsLabel: UILabel!
    @IBOutlet weak var resultContainerView: UIView!
    @IBOutlet weak var resultLabel: UILabel!
    @IBOutlet weak var passwordInputLabel: UILabel!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var passwordToggleButton: UIButton!
    @IBOutlet weak var submitButton: UIButton!
    @IBOutlet weak var helpContainerView: UIView!
    @IBOutlet weak var helpLabel: UILabel!
    @IBOutlet weak var forgotPasswordButton: UIButton!  // ⭐ FORGOT PASSWORD - KEY FEATURE
    @IBOutlet weak var closeButton: UIButton!

    // MARK: - Properties

    private var userID: String = ""
    private var challengeMode: RDNAChallengeOpMode = .CHALLENGE_OP_VERIFY
    private var attemptsLeft: Int = 0
    private var response: RDNAChallengeResponse?
    private var error: RDNAError?

    private var isPasswordVisible = false

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTextField()
        updateInfoLabels()

        // Check and display errors/success message
        checkAndDisplayErrors()
    }

    // MARK: - Setup

    private func setupUI() {
        // Background color - matches RN
        view.backgroundColor = UIColor(hex: "#f8f9fa")

        // Title - matches RN: fontSize: 28, fontWeight: 'bold', color: '#2c3e50'
        titleLabel.text = "Enter Password"
        titleLabel.font = .boldSystemFont(ofSize: 28)
        titleLabel.textColor = UIColor(hex: "#2c3e50")
        titleLabel.textAlignment = .center

        // Subtitle - matches RN: fontSize: 16, color: '#7f8c8d'
        subtitleLabel.text = "Please enter your password to continue"
        subtitleLabel.font = .systemFont(ofSize: 16)
        subtitleLabel.textColor = UIColor(hex: "#7f8c8d")
        subtitleLabel.textAlignment = .center

        // Welcome label - matches RN userContainer
        welcomeLabel.text = "Welcome back"
        welcomeLabel.font = .systemFont(ofSize: 18)
        welcomeLabel.textColor = UIColor(hex: "#2c3e50")
        welcomeLabel.textAlignment = .center

        // User name label - matches RN: fontWeight: 'bold', color: '#3498db'
        userNameLabel.font = .boldSystemFont(ofSize: 20)
        userNameLabel.textColor = UIColor(hex: "#3498db")
        userNameLabel.textAlignment = .center

        // Attempts container - matches RN StatusBanner warning type
        attemptsContainerView.backgroundColor = UIColor(hex: "#fff3cd")
        attemptsContainerView.layer.cornerRadius = 8
        attemptsContainerView.isHidden = true // Show only when attemptsLeft > 0
        // Add left border
        let attemptsLeftBorder = CALayer()
        attemptsLeftBorder.backgroundColor = UIColor(hex: "#ffc107")?.cgColor
        attemptsLeftBorder.frame = CGRect(x: 0, y: 0, width: 4, height: attemptsContainerView.frame.height)
        attemptsLeftBorder.name = "leftBorder"
        attemptsContainerView.layer.addSublayer(attemptsLeftBorder)

        // Attempts label - matches RN warning text style
        attemptsLabel.font = .systemFont(ofSize: 14, weight: .medium)
        attemptsLabel.textColor = UIColor(hex: "#856404")
        attemptsLabel.textAlignment = .center

        // Result container (StatusBanner equivalent) - hidden by default
        resultContainerView.layer.cornerRadius = 8
        resultContainerView.isHidden = true

        // Result label
        resultLabel.font = .systemFont(ofSize: 14, weight: .medium)
        resultLabel.textAlignment = .center
        resultLabel.numberOfLines = 0

        // Password input label - matches RN Input component
        passwordInputLabel.text = "Password"
        passwordInputLabel.font = .boldSystemFont(ofSize: 16)
        passwordInputLabel.textColor = UIColor(hex: "#2c3e50")

        // Password text field - matches RN Input
        passwordTextField.placeholder = "Enter your password"
        passwordTextField.borderStyle = .none
        passwordTextField.font = .systemFont(ofSize: 16)
        passwordTextField.isSecureTextEntry = true
        passwordTextField.autocapitalizationType = .none
        passwordTextField.autocorrectionType = .no
        passwordTextField.backgroundColor = .white  // Force white background
        passwordTextField.textColor = UIColor(hex: "#2c3e50")
        passwordTextField.tintColor = UIColor(hex: "#3498db")  // Cursor color only
        passwordTextField.layer.backgroundColor = UIColor.white.cgColor  // Force layer background
        passwordTextField.layer.borderWidth = 1
        passwordTextField.layer.borderColor = UIColor(hex: "#ddd")?.cgColor
        passwordTextField.layer.cornerRadius = 8
        passwordTextField.layer.masksToBounds = true
        // Add padding
        passwordTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        passwordTextField.leftViewMode = .always
        passwordTextField.rightView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        passwordTextField.rightViewMode = .always

        // Password toggle button
        passwordToggleButton.setTitle("👁", for: .normal)
        passwordToggleButton.titleLabel?.font = .systemFont(ofSize: 20)
        passwordToggleButton.backgroundColor = .clear

        // Submit button - matches RN Button primary
        submitButton.setTitle("Verify Password", for: .normal)
        submitButton.titleLabel?.font = .boldSystemFont(ofSize: 16)
        submitButton.backgroundColor = UIColor(hex: "#3498db")
        submitButton.setTitleColor(.white, for: .normal)
        submitButton.layer.cornerRadius = 8
        submitButton.contentEdgeInsets = UIEdgeInsets(top: 16, left: 0, bottom: 16, right: 0)

        // Help container - matches RN: backgroundColor: '#e8f4f8'
        helpContainerView.backgroundColor = UIColor(hex: "#e8f4f8")
        helpContainerView.layer.cornerRadius = 8

        // Help label
        helpLabel.text = "Enter your password to verify your identity and continue."
        helpLabel.font = .systemFont(ofSize: 14)
        helpLabel.textColor = UIColor(hex: "#2c3e50")
        helpLabel.textAlignment = .center
        helpLabel.numberOfLines = 0

        // ⭐ FORGOT PASSWORD BUTTON - KEY FEATURE OF THIS CODELAB
        // Matches RN TouchableOpacity with underlined text link style
        forgotPasswordButton.setTitle("Forgot Password?", for: .normal)
        forgotPasswordButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        forgotPasswordButton.setTitleColor(UIColor(hex: "#3498db"), for: .normal)
        forgotPasswordButton.setTitleColor(UIColor(hex: "#2980b9"), for: .highlighted)
        forgotPasswordButton.backgroundColor = .clear
        forgotPasswordButton.contentHorizontalAlignment = .center
        // Add underline
        if let title = forgotPasswordButton.titleLabel?.text {
            let attributedString = NSMutableAttributedString(string: title)
            attributedString.addAttribute(.underlineStyle, value: NSUnderlineStyle.single.rawValue, range: NSRange(location: 0, length: title.count))
            forgotPasswordButton.setAttributedTitle(attributedString, for: .normal)
        }

        // Close button - matches RN CloseButton
        closeButton.setTitle("✕", for: .normal)
        closeButton.titleLabel?.font = .boldSystemFont(ofSize: 18)
        closeButton.setTitleColor(UIColor(hex: "#666"), for: .normal)
        closeButton.backgroundColor = UIColor(white: 0, alpha: 0.1)
        closeButton.layer.cornerRadius = 20 // 40x40 circle
        closeButton.layer.borderWidth = 1
        closeButton.layer.borderColor = UIColor(white: 0, alpha: 0.2).cgColor
    }

    private func setupTextField() {
        passwordTextField.delegate = self
        passwordTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
    }

    private func updateInfoLabels() {
        // Update welcome section - matches RN userContainer
        if !userID.isEmpty {
            userNameLabel.text = userID
            welcomeLabel.isHidden = false
            userNameLabel.isHidden = false
        } else {
            welcomeLabel.isHidden = true
            userNameLabel.isHidden = true
        }

        // Update attempts left warning banner
        if attemptsLeft > 0 {
            attemptsLabel.text = "\(attemptsLeft) attempt\(attemptsLeft != 1 ? "s" : "") remaining"
            attemptsContainerView.isHidden = false
        } else {
            attemptsContainerView.isHidden = true
        }

        // ⭐ Update Forgot Password button visibility (Configuration-Driven)
        // Matches RN: isForgotPasswordEnabled() logic
        forgotPasswordButton.isHidden = !isForgotPasswordEnabled()
    }

    /// Check if forgot password is enabled from challenge info
    /// Matches RN: RDNAEventUtils.getChallengeValue(responseData, 'ENABLE_FORGOT_PASSWORD')
    /// According to documentation: Show "Forgot Password" only when:
    /// - challengeMode is .CHALLENGE_OP_VERIFY (0)
    /// - ENABLE_FORGOT_PASSWORD is true in challenge info
    /// - Returns: true if forgot password should be shown, false otherwise
    private func isForgotPasswordEnabled() -> Bool {
        // First check: Must be VERIFY mode (challengeMode = 0)
        if challengeMode != .CHALLENGE_OP_VERIFY {
            return false
        }

        // Second check: Look for ENABLE_FORGOT_PASSWORD in challenge info
        // Check response.info array for RDNAChallengeInfo with infoKey = "ENABLE_FORGOT_PASSWORD"
        if let response = response,
           let challengeInfo = response.info.first(where: { $0.infoKey == "ENABLE_FORGOT_PASSWORD" }) {
            // Check if infoMessage is "true"
            return challengeInfo.infoMessage.lowercased() == "true"
        }

        // Default: Show forgot password for VERIFY mode (challengeMode = 0)
        // This matches RN behavior when ENABLE_FORGOT_PASSWORD is not explicitly configured
        return true
    }

    // MARK: - Public Methods

    /// Configure the view controller with callback data
    /// - Parameters:
    ///   - userID: User ID verifying password
    ///   - challengeMode: Challenge operation mode (.CHALLENGE_OP_VERIFY for verification)
    ///   - attemptsLeft: Number of attempts remaining
    ///   - response: Challenge response from SDK
    ///   - error: Error object from SDK
    func configure(userID: String, challengeMode: RDNAChallengeOpMode, attemptsLeft: Int, response: RDNAChallengeResponse, error: RDNAError) {
        self.userID = userID
        self.challengeMode = challengeMode
        self.attemptsLeft = attemptsLeft
        self.response = response
        self.error = error

        // Update UI if view is loaded
        if isViewLoaded {
            updateInfoLabels()
            checkAndDisplayErrors()
        }
    }

    /// Reconfigure with new data (called when SDK calls getPassword again for retry)
    /// - Parameters:
    ///   - userID: User ID verifying password
    ///   - challengeMode: Challenge operation mode (.CHALLENGE_OP_VERIFY for verification)
    ///   - attemptsLeft: Number of attempts remaining
    ///   - response: Challenge response from SDK
    ///   - error: Error object from SDK
    func reconfigure(userID: String, challengeMode: RDNAChallengeOpMode, attemptsLeft: Int, response: RDNAChallengeResponse, error: RDNAError) {
        self.userID = userID
        self.challengeMode = challengeMode
        self.attemptsLeft = attemptsLeft
        self.response = response
        self.error = error

        // Update UI
        updateInfoLabels()
        checkAndDisplayErrors()
    }

    // MARK: - Actions

    @IBAction func submitTapped(_ sender: UIButton) {
        guard let password = passwordTextField.text, !password.isEmpty else {
            showResult("Please enter your password", isSuccess: false)
            return
        }

        hideResult()

        // Call SDK setPassword method
        let error = RDNAService.shared.setPassword(password, challengeMode: challengeMode)

        if error.longErrorCode != 0 {
            // Error occurred
            let errorMessage = error.errorString ?? "Failed to verify password"
            showResult(errorMessage, isSuccess: false)

            // Decrement attempts and update UI
            if attemptsLeft > 0 {
                attemptsLeft -= 1
                attemptsLabel.text = "\(attemptsLeft) attempt\(attemptsLeft != 1 ? "s" : "") remaining"

                if attemptsLeft == 0 {
                    attemptsLabel.text = "No attempts remaining - account may be locked"
                    submitButton.isEnabled = false
                    submitButton.backgroundColor = UIColor(hex: "#bdc3c7")
                }
            }
        }
        // Success case will trigger SDK callback and navigate automatically
    }

    @IBAction func passwordToggleTapped(_ sender: UIButton) {
        isPasswordVisible.toggle()
        passwordTextField.isSecureTextEntry = !isPasswordVisible
        passwordToggleButton.setTitle(isPasswordVisible ? "👁‍🗨" : "👁", for: .normal)
    }

    // ⭐ FORGOT PASSWORD ACTION - KEY FEATURE OF THIS CODELAB
    @IBAction func forgotPasswordTapped(_ sender: UIButton) {
        print("VerifyPasswordViewController - Forgot Password button tapped")

        // Clear any existing result messages
        hideResult()

        // Call SDK forgotPassword method
        // This will trigger a verification challenge (usually getActivationCode)
        // followed by getPassword with challengeMode = SET for password reset
        let error = RDNAService.shared.forgotPassword(userID)

        if error.longErrorCode != 0 {
            // Error occurred - show error message
            if error.errorCode == .ERR_FEATURE_OR_OPERATION_NOT_SUPPORTED {
                showResult("Forgot Password feature is not enabled on this server. Please contact your administrator.", isSuccess: false)
            } else {
                showResult(error.errorString ?? "Failed to initiate forgot password flow", isSuccess: false)
            }
            print("VerifyPasswordViewController - Forgot password error: \(error.errorString ?? "Unknown error")")
            return
        }

        // Success - SDK will trigger verification challenge (usually getActivationCode)
        // AppCoordinator will handle navigation based on SDK callbacks
        print("VerifyPasswordViewController - Forgot password initiated successfully, awaiting verification challenge")
        showResult("Password reset initiated. Please complete the verification challenge.", isSuccess: true)
    }

    @IBAction func closeTapped(_ sender: UIButton) {
        // Reset auth state
        // Note: resetAuthState() triggers SDK getUser callback which handles navigation
        let error = RDNAService.shared.resetAuthState()

        if error.longErrorCode != 0 {
            // Error occurred - show error
            showResult(error.errorString ?? "Failed to reset auth state", isSuccess: false)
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
            let errorMessage = error.errorString ?? "Incorrect password. Please try again."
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

            // Add shake animation and clear for errors
            passwordTextField.shake()
            passwordTextField.text = ""
        }

        resultContainerView.isHidden = false
    }

    private func hideResult() {
        resultContainerView.isHidden = true
        resultLabel.text = ""
    }

    @objc private func textFieldDidChange() {
        hideResult()
    }
}

// MARK: - UITextFieldDelegate

extension VerifyPasswordViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        submitTapped(submitButton)
        return true
    }
}
