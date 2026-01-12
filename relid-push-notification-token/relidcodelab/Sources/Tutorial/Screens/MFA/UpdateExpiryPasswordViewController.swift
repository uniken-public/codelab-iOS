//
//  UpdateExpiryPasswordViewController.swift
//  relidcodelab
//
//  Transformed from: reactnative/relid-MFA-password-expiry/src/tutorial/screens/mfa/UpdateExpiryPasswordScreen.tsx
//  Purpose: Handle password expiry flow (challengeMode=4 - RDNA_OP_UPDATE_ON_EXPIRY)
//
//  Key Features:
//  - Current password, new password, and confirm password inputs with validation
//  - Password policy parsing and validation
//  - Real-time error handling and loading states
//  - Success/error feedback
//  - Password policy display
//  - Challenge mode 4 handling for password expiry
//

import UIKit
import RELID

/// UpdateExpiryPasswordViewController - Handles password expiry update flow
/// Transformed from: UpdateExpiryPasswordScreen.tsx
class UpdateExpiryPasswordViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var contentView: UIView!

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!

    // User info section
    @IBOutlet weak var userContainer: UIView!
    @IBOutlet weak var welcomeLabel: UILabel!
    @IBOutlet weak var userNameLabel: UILabel!

    // Password policy section
    @IBOutlet weak var policyContainer: UIView!
    @IBOutlet weak var policyTitleLabel: UILabel!
    @IBOutlet weak var policyTextLabel: UILabel!

    // Error banner
    @IBOutlet weak var errorBannerView: UIView!
    @IBOutlet weak var errorLabel: UILabel!

    // Password inputs
    @IBOutlet weak var currentPasswordTextField: UITextField!
    @IBOutlet weak var newPasswordTextField: UITextField!
    @IBOutlet weak var confirmPasswordTextField: UITextField!

    // Button and loading
    @IBOutlet weak var updateButton: UIButton!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!

    // Help section
    @IBOutlet weak var helpContainer: UIView!
    @IBOutlet weak var helpTextLabel: UILabel!

    // MARK: - Properties

    var titleText: String = "Update Expired Password"
    var subtitleText: String = "Your password has expired. Please update it to continue."

    private var userID: String = ""
    private var challengeMode: RDNAChallengeOpMode = RDNAChallengeOpMode(rawValue: 4) ?? .OP_UPDATE_ON_EXPIRY
    private var attemptsLeft: Int = 0
    private var response: RDNAChallengeResponse?
    private var error: RDNAError?
    private var passwordPolicyMessage: String = ""
    private var isSubmitting: Bool = false

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        print("UpdateExpiryPasswordViewController - viewDidLoad called")

        setupUI()
        setupTextFields()
    }

    // MARK: - Setup

    private func setupUI() {
        // Background color (RN: #f8f9fa)
        view.backgroundColor = UIColor(hex: "#f8f9fa")

        // Title (RN: fontSize 28, fontWeight bold, color #2c3e50)
        titleLabel.text = titleText
        titleLabel.font = UIFont.boldSystemFont(ofSize: 28)
        titleLabel.textColor = UIColor(hex: "#2c3e50")
        titleLabel.textAlignment = .center

        // Subtitle (RN: fontSize 16, color #7f8c8d)
        subtitleLabel.text = subtitleText
        subtitleLabel.font = UIFont.systemFont(ofSize: 16)
        subtitleLabel.textColor = UIColor(hex: "#7f8c8d")
        subtitleLabel.textAlignment = .center

        // User welcome section (RN: fontSize 18, 20)
        welcomeLabel.font = UIFont.systemFont(ofSize: 18)
        welcomeLabel.textColor = UIColor(hex: "#2c3e50")
        welcomeLabel.text = "Welcome"

        userNameLabel.font = UIFont.boldSystemFont(ofSize: 20)
        userNameLabel.textColor = UIColor(hex: "#3498db")

        // Password policy container (RN: background #f0f8ff, borderLeft #3498db)
        policyContainer.backgroundColor = UIColor(hex: "#f0f8ff")
        policyContainer.layer.cornerRadius = 8
        policyContainer.layer.borderColor = UIColor(hex: "#3498db")?.cgColor
        policyContainer.layer.borderWidth = 0
        // Add left border using CALayer
        let leftBorder = CALayer()
        leftBorder.backgroundColor = UIColor(hex: "#3498db")?.cgColor
        leftBorder.frame = CGRect(x: 0, y: 0, width: 4, height: policyContainer.bounds.height)
        policyContainer.layer.addSublayer(leftBorder)

        policyTitleLabel.font = UIFont.boldSystemFont(ofSize: 16)
        policyTitleLabel.textColor = UIColor(hex: "#2c3e50")
        policyTitleLabel.text = "Password Requirements"

        policyTextLabel.font = UIFont.systemFont(ofSize: 14)
        policyTextLabel.textColor = UIColor(hex: "#2c3e50")
        policyTextLabel.numberOfLines = 0

        // Error banner (hidden by default)
        errorBannerView.isHidden = true
        errorBannerView.backgroundColor = UIColor(hex: "#ffeeee")
        errorBannerView.layer.cornerRadius = 8
        errorBannerView.layer.borderColor = UIColor(hex: "#e74c3c")?.cgColor
        errorBannerView.layer.borderWidth = 1

        errorLabel.font = UIFont.systemFont(ofSize: 14)
        errorLabel.textColor = UIColor(hex: "#c0392b")
        errorLabel.numberOfLines = 0

        // Text fields styling
        [currentPasswordTextField, newPasswordTextField, confirmPasswordTextField].forEach { textField in
            textField?.borderStyle = .roundedRect
            textField?.font = UIFont.systemFont(ofSize: 16)
            textField?.isSecureTextEntry = true
        }

        // Update button (RN: disabled state styling)
        updateButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        updateButton.layer.cornerRadius = 8
        updateButton.setTitleColor(.white, for: .normal)
        updateButton.setTitleColor(.white, for: .disabled)
        updateButtonState()

        // Help container (RN: background #e8f4f8)
        helpContainer.backgroundColor = UIColor(hex: "#e8f4f8")
        helpContainer.layer.cornerRadius = 8

        helpTextLabel.font = UIFont.systemFont(ofSize: 14)
        helpTextLabel.textColor = UIColor(hex: "#2c3e50")
        helpTextLabel.numberOfLines = 0
        helpTextLabel.textAlignment = .center
        helpTextLabel.text = "Update your password. Your new password must be different from your current password."

        // Activity indicator
        activityIndicator.hidesWhenStopped = true
        activityIndicator.color = .white

        // Close button
        closeButton.setTitle("✕", for: .normal)
        closeButton.titleLabel?.font = UIFont.systemFont(ofSize: 24)
        closeButton.setTitleColor(UIColor(hex: "#2c3e50"), for: .normal)
    }

    private func setupTextFields() {
        currentPasswordTextField.delegate = self
        newPasswordTextField.delegate = self
        confirmPasswordTextField.delegate = self

        currentPasswordTextField.placeholder = "Enter current password"
        newPasswordTextField.placeholder = "Enter new password"
        confirmPasswordTextField.placeholder = "Confirm new password"

        currentPasswordTextField.returnKeyType = .next
        newPasswordTextField.returnKeyType = .next
        confirmPasswordTextField.returnKeyType = .done

        // Add targets for text changes
        currentPasswordTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        newPasswordTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        confirmPasswordTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)

        // Auto-focus first field
        currentPasswordTextField.becomeFirstResponder()
    }

    // MARK: - Configuration

    /// Configure screen with password expiry data (first time)
    /// - Parameters:
    ///   - userID: User identifier
    ///   - challengeMode: Challenge operation mode (should be 4 for expiry)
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

    /// Reconfigure with new data (called when SDK calls onGetPassword again while screen is visible)
    /// - Parameters:
    ///   - userID: User identifier
    ///   - challengeMode: Challenge operation mode
    ///   - attemptsLeft: Number of attempts remaining
    ///   - response: Challenge response from SDK (contains password policy)
    ///   - error: Error object from SDK
    func reconfigure(userID: String, challengeMode: RDNAChallengeOpMode, attemptsLeft: Int, response: RDNAChallengeResponse, error: RDNAError) {
        print("UpdateExpiryPasswordViewController - Reconfigure called (isSubmitting=\(isSubmitting))")

        // If we were submitting and SDK calls onGetPassword again, it means update failed
        // Stop loading and show the error
        if isSubmitting {
            print("UpdateExpiryPasswordViewController - SDK called onGetPassword again while submitting - stopping loader")
            isSubmitting = false
            activityIndicator.stopAnimating()
        }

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

    // MARK: - Private Helpers

    /// Extract password policy from challenge response
    private func extractPasswordPolicy() {
        guard let response = response else { return }

        if let policyJsonString = getChallengeValue(from: response, key: "RELID_PASSWORD_POLICY") {
            passwordPolicyMessage = PasswordPolicyHelper.parseAndGeneratePolicyMessage(from: policyJsonString)
            print("UpdateExpiryPasswordViewController - Password policy extracted: \(passwordPolicyMessage)")
        } else {
            passwordPolicyMessage = ""
        }
    }

    /// Update info labels with current data
    private func updateInfoLabels() {
        // Show/hide user info based on userID
        userContainer?.isHidden = userID.isEmpty
        userNameLabel?.text = userID

        // Show/hide password policy
        policyContainer?.isHidden = passwordPolicyMessage.isEmpty
        policyTextLabel?.text = passwordPolicyMessage

        print("UpdateExpiryPasswordViewController - Updated UI:")
        print("  UserID: \(userID)")
        print("  ChallengeMode: \(challengeMode.rawValue)")
        print("  Password Policy: \(passwordPolicyMessage.isEmpty ? "Not found" : "Found")")
    }

    /// Check for errors and display them
    private func checkAndDisplayErrors() {
        // Check for API errors
        if let error = error, error.longErrorCode != 0 {
            showError(error.errorString)
            resetInputs()
            updateButtonState()
            return
        }

        // Check for status errors (status is non-optional in SDK, statusCode is Int32)
        if let response = response, response.status.statusCode != 0 {
            showError(response.status.statusMessage)
            resetInputs()
            updateButtonState()
            return
        }
    }

    // MARK: - Helper Methods

    private func getChallengeValue(from response: RDNAChallengeResponse, key: String) -> String? {
        // response.info is non-optional array in SDK
        let infoArray = response.info

        for info in infoArray {
            if info.infoKey == key {
                return info.infoMessage
            }
        }
        return nil
    }

    private func showError(_ message: String) {
        errorLabel.text = message
        errorBannerView.isHidden = false

        // Clear password fields on error
        currentPasswordTextField.text = ""
        newPasswordTextField.text = ""
        confirmPasswordTextField.text = ""
        currentPasswordTextField.becomeFirstResponder()
    }

    private func hideError() {
        errorBannerView.isHidden = true
    }

    private func updateButtonState() {
        let isValid = isFormValid()
        updateButton.isEnabled = isValid && !isSubmitting

        // Set title based on actual state
        if isSubmitting {
            updateButton.setTitle("Updating Password...", for: .normal)
            updateButton.backgroundColor = UIColor(hex: "#3498db")
        } else {
            updateButton.setTitle("Update Password", for: .normal)
            updateButton.backgroundColor = isValid ? UIColor(hex: "#3498db") : UIColor(hex: "#95a5a6")
        }
    }

    private func isFormValid() -> Bool {
        let currentText = currentPasswordTextField.text?.trimmingCharacters(in: .whitespaces) ?? ""
        let newText = newPasswordTextField.text?.trimmingCharacters(in: .whitespaces) ?? ""
        let confirmText = confirmPasswordTextField.text?.trimmingCharacters(in: .whitespaces) ?? ""

        return !currentText.isEmpty && !newText.isEmpty && !confirmText.isEmpty
    }

    private func resetInputs() {
        currentPasswordTextField.text = ""
        newPasswordTextField.text = ""
        confirmPasswordTextField.text = ""
        currentPasswordTextField.becomeFirstResponder()
    }

    // MARK: - Actions

    @IBAction func closeButtonTapped(_ sender: UIButton) {
        print("UpdateExpiryPasswordViewController - Close button tapped, calling resetAuthState")

        let error = RDNAService.shared.resetAuthState()
        if error.longErrorCode == 0 {
            print("UpdateExpiryPasswordViewController - ResetAuthState successful")
        } else {
            print("UpdateExpiryPasswordViewController - ResetAuthState error: \(error.errorString)")
        }
    }

    @IBAction func updatePasswordTapped(_ sender: UIButton) {
        guard !isSubmitting else { return }

        let currentPassword = currentPasswordTextField.text?.trimmingCharacters(in: .whitespaces) ?? ""
        let newPassword = newPasswordTextField.text?.trimmingCharacters(in: .whitespaces) ?? ""
        let confirmPassword = confirmPasswordTextField.text?.trimmingCharacters(in: .whitespaces) ?? ""

        // Basic validation
        if currentPassword.isEmpty {
            showError("Please enter your current password")
            currentPasswordTextField.becomeFirstResponder()
            return
        }

        if newPassword.isEmpty {
            showError("Please enter a new password")
            newPasswordTextField.becomeFirstResponder()
            return
        }

        if confirmPassword.isEmpty {
            showError("Please confirm your new password")
            confirmPasswordTextField.becomeFirstResponder()
            return
        }

        // Check password match
        if newPassword != confirmPassword {
            showError("New password and confirm password do not match")

            let alert = UIAlertController(
                title: "Password Mismatch",
                message: "New password and confirm password do not match",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
                self?.newPasswordTextField.text = ""
                self?.confirmPasswordTextField.text = ""
                self?.newPasswordTextField.becomeFirstResponder()
                self?.updateButtonState()
            })
            present(alert, animated: true)
            return
        }

        // Check if new password is same as current password
        if currentPassword == newPassword {
            showError("New password must be different from current password")

            let alert = UIAlertController(
                title: "Invalid New Password",
                message: "Your new password must be different from your current password",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
                self?.newPasswordTextField.text = ""
                self?.confirmPasswordTextField.text = ""
                self?.newPasswordTextField.becomeFirstResponder()
                self?.updateButtonState()
            })
            present(alert, animated: true)
            return
        }

        // Start submission
        isSubmitting = true
        hideError()
        updateButtonState()
        activityIndicator.startAnimating()
        view.endEditing(true)

        print("UpdateExpiryPasswordViewController - Updating password with challengeMode: \(challengeMode.rawValue)")

        // Call SDK updatePassword method
        let error = RDNAService.shared.updatePassword(
            currentPassword,
            withNewPassword: newPassword,
            challengeMode: challengeMode
        )

        // Handle synchronous response
        if error.longErrorCode == 0 {
            print("UpdateExpiryPasswordViewController - UpdatePassword sync response successful")
            print("UpdateExpiryPasswordViewController - Waiting for onUpdateCredentialResponse and onUserLoggedIn events")
            // Success - event handlers in AppCoordinator will handle navigation
        } else {
            // Error occurred
            print("UpdateExpiryPasswordViewController - UpdatePassword sync error: \(error.errorString)")

            isSubmitting = false
            activityIndicator.stopAnimating()
            showError(error.errorString)
            resetInputs()
            updateButtonState()
        }
    }

    @objc private func textFieldDidChange() {
        hideError()
        updateButtonState()
    }
}

// MARK: - UITextFieldDelegate

extension UpdateExpiryPasswordViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == currentPasswordTextField {
            newPasswordTextField.becomeFirstResponder()
        } else if textField == newPasswordTextField {
            confirmPasswordTextField.becomeFirstResponder()
        } else if textField == confirmPasswordTextField {
            textField.resignFirstResponder()
            if isFormValid() {
                updatePasswordTapped(updateButton)
            }
        }
        return true
    }
}
