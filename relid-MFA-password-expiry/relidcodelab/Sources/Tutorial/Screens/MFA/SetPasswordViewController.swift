//
//  SetPasswordViewController.swift
//  relidcodelab
//
//  Transformed from: reactnative/relid-MFA/src/tutorial/screens/mfa/SetPasswordScreen.tsx
//  Purpose: Password creation screen with policy validation for MFA authentication flow
//

import UIKit
import RELID

/// SetPasswordViewController - Password creation screen
/// Triggered by SDK's getPassword callback with challengeMode = .CHALLENGE_OP_SET
class SetPasswordViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var welcomeLabel: UILabel!
    @IBOutlet weak var userNameLabel: UILabel!
    @IBOutlet weak var policyContainerView: UIView!
    @IBOutlet weak var policyTitleLabel: UILabel!
    @IBOutlet weak var policyTextLabel: UILabel!
    @IBOutlet weak var resultContainerView: UIView!
    @IBOutlet weak var resultLabel: UILabel!
    @IBOutlet weak var passwordInputLabel: UILabel!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var passwordToggleButton: UIButton!
    @IBOutlet weak var confirmPasswordInputLabel: UILabel!
    @IBOutlet weak var confirmPasswordTextField: UITextField!
    @IBOutlet weak var confirmPasswordToggleButton: UIButton!
    @IBOutlet weak var submitButton: UIButton!
    @IBOutlet weak var helpContainerView: UIView!
    @IBOutlet weak var helpLabel: UILabel!
    @IBOutlet weak var closeButton: UIButton!

    // MARK: - Properties

    private var userID: String = ""
    private var challengeMode: RDNAChallengeOpMode = .CHALLENGE_OP_SET
    private var attemptsLeft: Int = 0
    private var response: RDNAChallengeResponse?
    private var error: RDNAError?
    private var passwordPolicyMessage: String?

    private var isPasswordVisible = false
    private var isConfirmPasswordVisible = false

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTextFields()
        // Password policy will be extracted in configure() when response is available
        updateInfoLabels()

        // Check and display errors/success message
        checkAndDisplayErrors()
    }

    // MARK: - Setup

    private func setupUI() {
        // Background color - matches RN
        view.backgroundColor = UIColor(hex: "#f8f9fa")

        // Title - matches RN: fontSize: 28, fontWeight: 'bold', color: '#2c3e50'
        titleLabel.text = "Create Password"
        titleLabel.font = .boldSystemFont(ofSize: 28)
        titleLabel.textColor = UIColor(hex: "#2c3e50")
        titleLabel.textAlignment = .center

        // Subtitle - matches RN: fontSize: 16, color: '#7f8c8d'
        subtitleLabel.text = "Please create a secure password"
        subtitleLabel.font = .systemFont(ofSize: 16)
        subtitleLabel.textColor = UIColor(hex: "#7f8c8d")
        subtitleLabel.textAlignment = .center

        // Welcome label - matches RN userContainer
        welcomeLabel.text = "Welcome"
        welcomeLabel.font = .systemFont(ofSize: 18)
        welcomeLabel.textColor = UIColor(hex: "#2c3e50")
        welcomeLabel.textAlignment = .center

        // User name label - matches RN: fontWeight: 'bold', color: '#3498db'
        userNameLabel.font = .boldSystemFont(ofSize: 20)
        userNameLabel.textColor = UIColor(hex: "#3498db")
        userNameLabel.textAlignment = .center

        // Password policy container - matches RN policyContainer
        policyContainerView.backgroundColor = UIColor(hex: "#f0f8ff")
        policyContainerView.layer.cornerRadius = 8
        // Add left border
        let policyLeftBorder = CALayer()
        policyLeftBorder.backgroundColor = UIColor(hex: "#3498db")?.cgColor
        policyLeftBorder.frame = CGRect(x: 0, y: 0, width: 4, height: policyContainerView.frame.height)
        policyLeftBorder.name = "policyLeftBorder"
        policyContainerView.layer.addSublayer(policyLeftBorder)

        // Policy title
        policyTitleLabel.text = "Password Requirements"
        policyTitleLabel.font = .boldSystemFont(ofSize: 16)
        policyTitleLabel.textColor = UIColor(hex: "#2c3e50")

        // Policy text
        policyTextLabel.font = .systemFont(ofSize: 14)
        policyTextLabel.textColor = UIColor(hex: "#2c3e50")
        policyTextLabel.numberOfLines = 0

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
        passwordTextField.placeholder = "Enter password"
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

        // Confirm password input label
        confirmPasswordInputLabel.text = "Confirm Password"
        confirmPasswordInputLabel.font = .boldSystemFont(ofSize: 16)
        confirmPasswordInputLabel.textColor = UIColor(hex: "#2c3e50")

        // Confirm password text field
        confirmPasswordTextField.placeholder = "Confirm password"
        confirmPasswordTextField.borderStyle = .none
        confirmPasswordTextField.font = .systemFont(ofSize: 16)
        confirmPasswordTextField.isSecureTextEntry = true
        confirmPasswordTextField.autocapitalizationType = .none
        confirmPasswordTextField.autocorrectionType = .no
        confirmPasswordTextField.backgroundColor = .white  // Force white background
        confirmPasswordTextField.textColor = UIColor(hex: "#2c3e50")
        confirmPasswordTextField.tintColor = UIColor(hex: "#3498db")  // Cursor color only
        confirmPasswordTextField.layer.backgroundColor = UIColor.white.cgColor  // Force layer background
        confirmPasswordTextField.layer.borderWidth = 1
        confirmPasswordTextField.layer.borderColor = UIColor(hex: "#ddd")?.cgColor
        confirmPasswordTextField.layer.cornerRadius = 8
        confirmPasswordTextField.layer.masksToBounds = true
        // Add padding
        confirmPasswordTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        confirmPasswordTextField.leftViewMode = .always
        confirmPasswordTextField.rightView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        confirmPasswordTextField.rightViewMode = .always

        // Confirm password toggle button
        confirmPasswordToggleButton.setTitle("👁", for: .normal)
        confirmPasswordToggleButton.titleLabel?.font = .systemFont(ofSize: 20)
        confirmPasswordToggleButton.backgroundColor = .clear

        // Submit button - matches RN Button primary
        submitButton.setTitle("Submit", for: .normal)
        submitButton.titleLabel?.font = .boldSystemFont(ofSize: 16)
        submitButton.backgroundColor = UIColor(hex: "#3498db")
        submitButton.setTitleColor(.white, for: .normal)
        submitButton.layer.cornerRadius = 8
        submitButton.contentEdgeInsets = UIEdgeInsets(top: 16, left: 0, bottom: 16, right: 0)

        // Help container - matches RN: backgroundColor: '#e8f4f8'
        helpContainerView.backgroundColor = UIColor(hex: "#e8f4f8")
        helpContainerView.layer.cornerRadius = 8

        // Help label
        helpLabel.text = "Create a secure password. Your password will be used to authenticate your account."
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

    private func setupTextFields() {
        passwordTextField.delegate = self
        confirmPasswordTextField.delegate = self

        passwordTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        confirmPasswordTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
    }

    private func extractPasswordPolicy() {
        // Extract password policy from challenge response
        if let response = response,
           let policyMessage = PasswordPolicyHelper.extractPasswordPolicy(from: response.info) {
            passwordPolicyMessage = policyMessage
        }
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

        // Display password policy if available
        if let policyMessage = passwordPolicyMessage {
            policyTextLabel.text = policyMessage
            policyContainerView.isHidden = false
        } else {
            policyTextLabel.text = "Please create a secure password"
            policyContainerView.isHidden = false
        }
    }

    // MARK: - Public Methods

    /// Configure the view controller with callback data
    /// - Parameters:
    ///   - userID: User ID creating password
    ///   - challengeMode: Challenge operation mode (.CHALLENGE_OP_SET for creation)
    ///   - attemptsLeft: Number of attempts remaining
    ///   - response: Challenge response from SDK (contains password policy)
    ///   - error: Error object from SDK
    func configure(userID: String, challengeMode: RDNAChallengeOpMode, attemptsLeft: Int, response: RDNAChallengeResponse, error: RDNAError) {
        self.userID = userID
        self.challengeMode = challengeMode
        self.attemptsLeft = attemptsLeft
        self.response = response
        self.error = error

        // Extract password policy from response
        extractPasswordPolicy()

        // Update UI if view is loaded
        if isViewLoaded {
            updateInfoLabels()
            checkAndDisplayErrors()
        }
    }

    /// Reconfigure with new data (called when SDK calls getPassword again for retry)
    /// - Parameters:
    ///   - userID: User ID creating password
    ///   - challengeMode: Challenge operation mode (.CHALLENGE_OP_SET for creation)
    ///   - attemptsLeft: Number of attempts remaining
    ///   - response: Challenge response from SDK (contains password policy)
    ///   - error: Error object from SDK
    func reconfigure(userID: String, challengeMode: RDNAChallengeOpMode, attemptsLeft: Int, response: RDNAChallengeResponse, error: RDNAError) {
        self.userID = userID
        self.challengeMode = challengeMode
        self.attemptsLeft = attemptsLeft
        self.response = response
        self.error = error

        // Extract password policy from response (may have changed on retry)
        extractPasswordPolicy()

        // Update UI
        updateInfoLabels()
        checkAndDisplayErrors()
    }

    // MARK: - Actions

    @IBAction func submitTapped(_ sender: UIButton) {
        guard let password = passwordTextField.text, !password.isEmpty else {
            showResult("Please enter a password", isSuccess: false)
            return
        }

        guard let confirmPassword = confirmPasswordTextField.text, !confirmPassword.isEmpty else {
            showResult("Please confirm your password", isSuccess: false)
            return
        }

        guard password == confirmPassword else {
            showResult("Passwords do not match", isSuccess: false)
            confirmPasswordTextField.shake()
            return
        }

        hideResult()

        // Call SDK setPassword method
        let error = RDNAService.shared.setPassword(password, challengeMode: challengeMode)

        if error.longErrorCode != 0 {
            // Error occurred
            showResult(error.errorString ?? "Failed to set password", isSuccess: false)
        }
        // Success case will trigger SDK callback and navigate automatically
    }

    @IBAction func passwordToggleTapped(_ sender: UIButton) {
        isPasswordVisible.toggle()
        passwordTextField.isSecureTextEntry = !isPasswordVisible
        passwordToggleButton.setTitle(isPasswordVisible ? "👁‍🗨" : "👁", for: .normal)
    }

    @IBAction func confirmPasswordToggleTapped(_ sender: UIButton) {
        isConfirmPasswordVisible.toggle()
        confirmPasswordTextField.isSecureTextEntry = !isConfirmPasswordVisible
        confirmPasswordToggleButton.setTitle(isConfirmPasswordVisible ? "👁‍🗨" : "👁", for: .normal)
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
            let errorMessage = error.errorString ?? "Password does not meet requirements. Please try again."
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
        }

        resultContainerView.isHidden = false
        view.layoutIfNeeded()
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

extension SetPasswordViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == passwordTextField {
            confirmPasswordTextField.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
            submitTapped(submitButton)
        }
        return true
    }
}
