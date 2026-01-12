//
//  UpdatePasswordViewController.swift
//  relidcodelab
//
//  Transformed from: reactnative/relid-MFA-update-password/src/tutorial/screens/updatePassword/UpdatePasswordScreen.tsx
//  Purpose: Password update via credential update flow (challengeMode=2)
//

import UIKit
import RELID

/// UpdatePasswordViewController - Password Update Screen
/// Handles credential update flow where users can update their password
class UpdatePasswordViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var menuButton: UIButton!
    @IBOutlet weak var headerTitleLabel: UILabel!
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var contentView: UIView!
    @IBOutlet weak var userContainerView: UIView!
    @IBOutlet weak var welcomeLabel: UILabel!
    @IBOutlet weak var userNameLabel: UILabel!
    @IBOutlet weak var attemptsContainerView: UIView!
    @IBOutlet weak var attemptsLabel: UILabel!
    @IBOutlet weak var policyContainerView: UIView!
    @IBOutlet weak var policyTitleLabel: UILabel!
    @IBOutlet weak var policyTextLabel: UILabel!
    @IBOutlet weak var errorContainerView: UIView!
    @IBOutlet weak var errorLabel: UILabel!
    @IBOutlet weak var currentPasswordContainerView: UIView!
    @IBOutlet weak var currentPasswordLabel: UILabel!
    @IBOutlet weak var currentPasswordTextField: UITextField!
    @IBOutlet weak var newPasswordContainerView: UIView!
    @IBOutlet weak var newPasswordLabel: UILabel!
    @IBOutlet weak var newPasswordTextField: UITextField!
    @IBOutlet weak var confirmPasswordContainerView: UIView!
    @IBOutlet weak var confirmPasswordLabel: UILabel!
    @IBOutlet weak var confirmPasswordTextField: UITextField!
    @IBOutlet weak var updateButton: UIButton!
    @IBOutlet weak var helpContainerView: UIView!
    @IBOutlet weak var helpLabel: UILabel!

    // MARK: - Properties

    private var userName: String = ""
    private var challengeMode: RDNAChallengeOpMode = .OP_UPDATE_CREDENTIALS
    private var attemptsLeft: Int = 3
    private var passwordPolicyMessage: String = ""
    private var isSubmitting: Bool = false
    private var response: RDNAChallengeResponse?
    private var error: RDNAError?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTextFields()
        setupEventHandlers()
        updateUI()  // Update UI with configured data after outlets are loaded
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        clearPasswordFieldsAndError()
    }

    // MARK: - Setup

    private func setupUI() {
        view.backgroundColor = UIColor(hex: "#f8f9fa")

        // Menu button
        menuButton.setTitle("☰", for: .normal)
        menuButton.titleLabel?.font = .boldSystemFont(ofSize: 20)
        menuButton.setTitleColor(UIColor(hex: "#3498db"), for: .normal)

        // Header title
        headerTitleLabel.text = "Update Password"
        headerTitleLabel.font = .boldSystemFont(ofSize: 18)
        headerTitleLabel.textColor = UIColor(hex: "#2c3e50")

        // User container
        userContainerView.backgroundColor = .white
        userContainerView.layer.cornerRadius = 12
        userContainerView.layer.shadowColor = UIColor.black.cgColor
        userContainerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        userContainerView.layer.shadowOpacity = 0.1
        userContainerView.layer.shadowRadius = 4

        welcomeLabel.text = "User"
        welcomeLabel.font = .systemFont(ofSize: 18)
        welcomeLabel.textColor = UIColor(hex: "#2c3e50")

        userNameLabel.font = .boldSystemFont(ofSize: 20)
        userNameLabel.textColor = UIColor(hex: "#3498db")

        // Attempts container
        attemptsContainerView.backgroundColor = UIColor(hex: "#fff3cd")
        attemptsContainerView.layer.cornerRadius = 8
        let attemptsLeftBorder = CALayer()
        attemptsLeftBorder.backgroundColor = UIColor(hex: "#ffc107")?.cgColor
        attemptsLeftBorder.frame = CGRect(x: 0, y: 0, width: 4, height: attemptsContainerView.frame.height)
        attemptsLeftBorder.name = "attemptsLeftBorder"
        attemptsContainerView.layer.addSublayer(attemptsLeftBorder)

        attemptsLabel.font = .boldSystemFont(ofSize: 14)
        attemptsLabel.textColor = UIColor(hex: "#856404")

        // Policy container
        policyContainerView.backgroundColor = UIColor(hex: "#f0f8ff")
        policyContainerView.layer.cornerRadius = 8
        let policyLeftBorder = CALayer()
        policyLeftBorder.backgroundColor = UIColor(hex: "#3498db")?.cgColor
        policyLeftBorder.frame = CGRect(x: 0, y: 0, width: 4, height: policyContainerView.frame.height)
        policyLeftBorder.name = "policyLeftBorder"
        policyContainerView.layer.addSublayer(policyLeftBorder)

        policyTitleLabel.text = "Password Requirements"
        policyTitleLabel.font = .boldSystemFont(ofSize: 16)
        policyTitleLabel.textColor = UIColor(hex: "#2c3e50")

        policyTextLabel.font = .systemFont(ofSize: 14)
        policyTextLabel.textColor = UIColor(hex: "#2c3e50")
        policyTextLabel.numberOfLines = 0

        // Error container
        errorContainerView.backgroundColor = UIColor(hex: "#f8d7da")
        errorContainerView.layer.cornerRadius = 8
        let errorLeftBorder = CALayer()
        errorLeftBorder.backgroundColor = UIColor(hex: "#dc3545")?.cgColor
        errorLeftBorder.frame = CGRect(x: 0, y: 0, width: 4, height: errorContainerView.frame.height)
        errorLeftBorder.name = "errorLeftBorder"
        errorContainerView.layer.addSublayer(errorLeftBorder)
        errorContainerView.isHidden = true

        errorLabel.font = .systemFont(ofSize: 14)
        errorLabel.textColor = UIColor(hex: "#721c24")
        errorLabel.numberOfLines = 0

        // Input containers
        [currentPasswordContainerView, newPasswordContainerView, confirmPasswordContainerView].forEach { container in
            container?.backgroundColor = .white
            container?.layer.cornerRadius = 8
            container?.layer.borderWidth = 1
            container?.layer.borderColor = UIColor(hex: "#ddd")?.cgColor
        }

        // Input labels
        currentPasswordLabel.text = "Current Password"
        currentPasswordLabel.font = .boldSystemFont(ofSize: 14)
        currentPasswordLabel.textColor = UIColor(hex: "#2c3e50")

        newPasswordLabel.text = "New Password"
        newPasswordLabel.font = .boldSystemFont(ofSize: 14)
        newPasswordLabel.textColor = UIColor(hex: "#2c3e50")

        confirmPasswordLabel.text = "Confirm New Password"
        confirmPasswordLabel.font = .boldSystemFont(ofSize: 14)
        confirmPasswordLabel.textColor = UIColor(hex: "#2c3e50")

        // Text fields
        [currentPasswordTextField, newPasswordTextField, confirmPasswordTextField].forEach { textField in
            textField?.isSecureTextEntry = true
            textField?.font = .systemFont(ofSize: 16)
            textField?.textColor = UIColor(hex: "#2c3e50")
            textField?.tintColor = UIColor(hex: "#3498db")
        }

        currentPasswordTextField.placeholder = "Enter current password"
        newPasswordTextField.placeholder = "Enter new password"
        confirmPasswordTextField.placeholder = "Confirm new password"

        // Update button
        updateButton.setTitle("Update Password", for: .normal)
        updateButton.titleLabel?.font = .boldSystemFont(ofSize: 16)
        updateButton.backgroundColor = UIColor(hex: "#3498db")
        updateButton.setTitleColor(.white, for: .normal)
        updateButton.layer.cornerRadius = 8

        // Help container
        helpContainerView.backgroundColor = UIColor(hex: "#e8f4f8")
        helpContainerView.layer.cornerRadius = 8

        helpLabel.text = "Update your password. Your new password must be different from your current password and meet all policy requirements."
        helpLabel.font = .systemFont(ofSize: 14)
        helpLabel.textColor = UIColor(hex: "#2c3e50")
        helpLabel.numberOfLines = 0
        helpLabel.textAlignment = .center
    }

    private func setupTextFields() {
        currentPasswordTextField.delegate = self
        newPasswordTextField.delegate = self
        confirmPasswordTextField.delegate = self

        currentPasswordTextField.returnKeyType = .next
        newPasswordTextField.returnKeyType = .next
        confirmPasswordTextField.returnKeyType = .done
    }

    private func setupEventHandlers() {
        // Register closure for update credential response
        RDNADelegateManager.shared.onUpdateCredentialResponse = { [weak self] userID, credType, status, error in
            self?.handleUpdateCredentialResponse(userID: userID, credType: credType, status: status, error: error)
        }
    }

    // MARK: - Configuration

    /// Configure the view controller with callback data (first time)
    func configure(userID: String, challengeMode: RDNAChallengeOpMode, attemptsLeft: Int, response: RDNAChallengeResponse, error: RDNAError) {
        self.userName = userID
        self.challengeMode = challengeMode
        self.attemptsLeft = attemptsLeft
        self.response = response
        self.error = error

        // Extract password policy from response
        extractPasswordPolicy()

        // Update UI if view is loaded
        if isViewLoaded {
            updateUI()
            checkAndDisplayErrors()
        }
    }

    /// Reconfigure with new data (called when SDK calls getPassword again for retry)
    func reconfigure(userID: String, challengeMode: RDNAChallengeOpMode, attemptsLeft: Int, response: RDNAChallengeResponse, error: RDNAError) {
        print("UpdatePasswordVC - Reconfigure called (retry scenario)")
        print("  Attempts left: \(attemptsLeft)")

        self.userName = userID
        self.challengeMode = challengeMode
        self.attemptsLeft = attemptsLeft
        self.response = response
        self.error = error

        // Extract password policy (may have changed)
        extractPasswordPolicy()

        // Clear fields for retry
        clearPasswordFields()

        // Reset submitting state
        isSubmitting = false
        updateButton.isEnabled = true
        updateButton.setTitle("Update Password", for: .normal)

        // Update UI
        updateUI()
        checkAndDisplayErrors()
    }

    private func extractPasswordPolicy() {
        // Extract password policy from challenge response
        if let response = response,
           let policyMessage = PasswordPolicyHelper.extractPasswordPolicy(from: response.info) {
            passwordPolicyMessage = policyMessage
        }
    }

    private func checkAndDisplayErrors() {
        guard let response = response, let error = error else { return }

        // 1. Check API error first
        if error.longErrorCode != 0 {
            let errorMessage = error.errorString ?? "Failed to update password. Please try again."
            showError(errorMessage)
            return
        }

        // 2. Check status error (statusCode 100 = success)
        if response.status.statusCode != 100 && response.status.statusCode != 0 {
            let errorMessage = response.status.statusMessage ?? "Password update failed. Please try again."
            showError(errorMessage)
            return
        }
    }

    private func updateUI() {
        userNameLabel.text = userName

        // Update attempts
        attemptsLabel.text = "Attempts remaining: \(attemptsLeft)"
        attemptsContainerView.isHidden = attemptsLeft > 3

        if attemptsLeft == 1 {
            attemptsContainerView.backgroundColor = UIColor(hex: "#f8d7da")
            if let layer = attemptsContainerView.layer.sublayers?.first(where: { $0.name == "attemptsLeftBorder" }) {
                layer.backgroundColor = UIColor(hex: "#dc3545")?.cgColor
            }
            attemptsLabel.textColor = UIColor(hex: "#721c24")
        }

        // Update policy
        policyTextLabel.text = passwordPolicyMessage
        policyContainerView.isHidden = passwordPolicyMessage.isEmpty
    }

    private func clearPasswordFields() {
        currentPasswordTextField.text = ""
        newPasswordTextField.text = ""
        confirmPasswordTextField.text = ""
        // Don't hide error here - let caller decide
    }

    private func clearPasswordFieldsAndError() {
        currentPasswordTextField.text = ""
        newPasswordTextField.text = ""
        confirmPasswordTextField.text = ""
        hideError()
    }

    private func showError(_ message: String) {
        print("UpdatePasswordVC - Showing error: \(message)")
        errorLabel.text = message
        errorContainerView.isHidden = false
        UIView.animate(withDuration: 0.3) {
            self.view.layoutIfNeeded()
        }
    }

    private func hideError() {
        errorContainerView.isHidden = true
    }

    // MARK: - Actions

    @IBAction func menuButtonTapped(_ sender: UIButton) {
        print("UpdatePasswordVC - Menu button tapped")
        MenuViewController.presentMenu(from: self)
    }

    @IBAction func updateButtonTapped(_ sender: UIButton) {
        handleUpdatePassword()
    }

    // MARK: - Update Password

    private func handleUpdatePassword() {
        guard !isSubmitting else { return }

        let currentPassword = currentPasswordTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let newPassword = newPasswordTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let confirmPassword = confirmPasswordTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        // Validate inputs
        guard !currentPassword.isEmpty else {
            showError("Please enter your current password")
            currentPasswordTextField.becomeFirstResponder()
            return
        }

        guard !newPassword.isEmpty else {
            showError("Please enter a new password")
            newPasswordTextField.becomeFirstResponder()
            return
        }

        guard !confirmPassword.isEmpty else {
            showError("Please confirm your new password")
            confirmPasswordTextField.becomeFirstResponder()
            return
        }

        guard newPassword == confirmPassword else {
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
            })
            present(alert, animated: true)
            return
        }

        guard currentPassword != newPassword else {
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
            })
            present(alert, animated: true)
            return
        }

        // Call SDK
        isSubmitting = true
        hideError()
        updateButton.isEnabled = false
        updateButton.setTitle("Updating Password...", for: .normal)

        let error = RDNAService.shared.updatePassword(currentPassword, withNewPassword: newPassword, challengeMode: challengeMode)

        print("UpdatePasswordVC - updatePassword sync response: \(error.errorCode.rawValue)")

        // If sync call fails
        if error.errorCode != .ERR_NONE {
            isSubmitting = false
            updateButton.isEnabled = true
            updateButton.setTitle("Update Password", for: .normal)
            showError(error.errorString ?? "Failed to update password")
            clearPasswordFields()  // Clear fields but keep error visible
            currentPasswordTextField.becomeFirstResponder()
        }

        // Success case: Wait for onUpdateCredentialResponse callback
    }

    // MARK: - Event Handlers

    private func handleUpdateCredentialResponse(userID: String, credType: String, status: RDNARequestStatus, error: RDNAError) {
        print("UpdatePasswordVC - Update credential response received")
        print("  User ID: \(userID)")
        print("  Cred Type: \(credType)")
        print("  Status Code: \(status.statusCode)")
        print("  Status Message: \(status.statusMessage ?? "")")
        print("  Error Code: \(error.errorCode.rawValue)")
        print("  Error Long Code: \(error.longErrorCode)")

        isSubmitting = false
        updateButton.isEnabled = true
        updateButton.setTitle("Update Password", for: .normal)

        // 1. Check API error first (like React Native)
        if error.longErrorCode != 0 {
            print("UpdatePasswordVC - API Error detected: \(error.errorString ?? "")")

            clearPasswordFields()
            showError(error.errorString ?? "Failed to update password")

            let alert = UIAlertController(
                title: "Update Failed",
                message: error.errorString ?? "Failed to update password",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
                self?.currentPasswordTextField.becomeFirstResponder()
            })

            print("UpdatePasswordVC - Presenting API error alert")
            present(alert, animated: true)
            return
        }

        // 2. Check status code (like React Native)
        // BOTH success AND errors navigate back to Dashboard
        if status.statusCode == 100 || status.statusCode == 0 {
            // ✅ SUCCESS - Navigate back to Dashboard
            print("UpdatePasswordVC - Password update successful!")
            hideError()

            let alert = UIAlertController(
                title: "Success",
                message: status.statusMessage ?? "Password updated successfully",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
                // Navigate back to dashboard
                self?.navigationController?.popViewController(animated: true)
            })
            present(alert, animated: true)
        } else {
            // Critical status cases that trigger logout
            // statusCode 110: Password has expired
            // statusCode 153: Attempts exhausted, user/device blocked
            // statusCode 190: Password does not meet policy standards
            // ❌ Status - Show error, then navigate back to Dashboard
            print("UpdatePasswordVC - Status error: \(status.statusCode) - \(status.statusMessage ?? "")")

            // Clear password fields
            clearPasswordFields()

            // Show error banner
            showError(status.statusMessage ?? "Update failed")

            // Show alert dialog
            let alert = UIAlertController(
                title: "Update Failed",
                message: status.statusMessage ?? "Update failed",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
                // Navigate back to dashboard even on error
                self?.navigationController?.popViewController(animated: true)
            })

            print("UpdatePasswordVC - Presenting error alert, will navigate to dashboard on OK")
            present(alert, animated: true)
        }
    }

    deinit {
        // Cleanup event handler when screen is deallocated
        RDNADelegateManager.shared.onUpdateCredentialResponse = nil
        print("UpdatePasswordVC - Cleaned up event handler")
    }
}

// MARK: - UITextFieldDelegate

extension UpdatePasswordViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == currentPasswordTextField {
            newPasswordTextField.becomeFirstResponder()
        } else if textField == newPasswordTextField {
            confirmPasswordTextField.becomeFirstResponder()
        } else if textField == confirmPasswordTextField {
            textField.resignFirstResponder()
            handleUpdatePassword()
        }
        return true
    }

    func textFieldDidBeginEditing(_ textField: UITextField) {
        hideError()
    }
}
