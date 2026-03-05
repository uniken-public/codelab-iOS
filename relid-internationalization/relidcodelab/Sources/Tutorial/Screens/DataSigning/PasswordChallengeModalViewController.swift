//
//  PasswordChallengeModalViewController.swift
//  relidcodelab
//
//  Transformed from: relid-codelab-react-native/relid-data-signing/src/tutorial/screens/dataSigning/components/PasswordChallengeModal.tsx
//  Purpose: Modal for step-up authentication (challengeMode=12)
//  Architecture: Modal presentation with password input
//

import UIKit
import RELID

/// PasswordChallengeModalViewController - Modal for step-up authentication
/// Maps RN PasswordChallengeModal component to iOS UIViewController
/// Used specifically for data signing authentication (challengeMode=12)
class PasswordChallengeModalViewController: UIViewController {

    // MARK: - IBOutlets (from RN UI elements)

    // Modal container
    @IBOutlet weak var modalContentView: UIView!

    // Header
    @IBOutlet weak var securityIconLabel: UILabel!
    @IBOutlet weak var modalTitleLabel: UILabel!
    @IBOutlet weak var modalSubtitleLabel: UILabel!

    // Body
    @IBOutlet weak var inputLabel: UILabel!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var attemptsLabel: UILabel!
    @IBOutlet weak var alternativeAuthView: UIView!
    @IBOutlet weak var alternativeAuthLabel: UILabel!

    // Buttons
    @IBOutlet weak var cancelButton: UIButton!
    @IBOutlet weak var authenticateButton: UIButton!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!

    // Security info (footer)
    @IBOutlet weak var securityInfoView: UIView!
    @IBOutlet weak var securityInfoLabel: UILabel!

    // MARK: - Properties

    // Modal data (passed from caller - from getPassword callback)
    var userID: String!
    var attemptsLeft: Int32 = 3
    // Use rawValue: 12 = RDNA_OP_STEP_UP_AUTH_AND_SIGN_DATA
    var challengeMode: RDNAChallengeOpMode = RDNAChallengeOpMode(rawValue: 12)!
    var response: RDNAChallengeResponse!
    var getPasswordError: RDNAError!

    // State
    private var password: String = ""
    private var isSubmitting: Bool = false {
        didSet {
            updateSubmittingState()
        }
    }

    // Completion handler (called when cancelled)
    var onCancelled: (() -> Void)?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
        setupKeyboard()
        updateAttemptsText()

        // Auto-focus password field
        passwordTextField.becomeFirstResponder()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        // Display error/status alert after view is fully presented
        displayGetPasswordError()
    }

    private func displayGetPasswordError() {
        // Display error or status from getPassword callback
        // This handles retry scenarios (wrong password, authentication failures)

        // Check error first (priority over status)
        if getPasswordError.longErrorCode != 0 {
            print("PasswordChallengeModalViewController - Displaying error alert")
            print("  Error Code: \(getPasswordError.longErrorCode)")
            print("  Error Message: \(getPasswordError.errorString ?? "N/A")")

            let errorMessage = "\(getPasswordError.errorString ?? "Authentication failed") (Code: \(getPasswordError.longErrorCode))"
            showAlert(title: "Authentication Error", message: errorMessage)
            return
        }

        // No error - check status from response
        if let status = response?.status {
            if status.statusCode != 100 {
                print("PasswordChallengeModalViewController - Displaying status alert")
                print("  Status Code: \(status.statusCode)")
                print("  Status Message: \(status.statusMessage ?? "N/A")")

                let statusMessage = status.statusMessage ?? "Authentication failed with status code \(status.statusCode)"
                showAlert(title: "Authentication Failed", message: statusMessage)
            }
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        // Register keyboard notifications
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)

        // Unregister keyboard notifications
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    // MARK: - Setup

    private func setupUI() {
        // Apply RN styles from StyleSheet

        // Background overlay (semi-transparent)
        view.backgroundColor = UIColor(white: 0, alpha: 0.6)

        // Modal content (backgroundColor: #fff, borderRadius: 16)
        modalContentView.backgroundColor = .white
        modalContentView.layer.cornerRadius = 16
        modalContentView.layer.shadowColor = UIColor.black.cgColor
        modalContentView.layer.shadowOffset = CGSize(width: 0, height: 10)
        modalContentView.layer.shadowOpacity = 0.3
        modalContentView.layer.shadowRadius = 20

        // Security icon (60x60 circle, #f0f8ff background, fontSize: 30)
        securityIconLabel.text = "🔐"
        securityIconLabel.font = UIFont.systemFont(ofSize: 30)
        securityIconLabel.backgroundColor = UIColor(hex: "#f0f8ff")
        securityIconLabel.layer.cornerRadius = 30
        securityIconLabel.clipsToBounds = true
        securityIconLabel.textAlignment = .center

        // Modal title (fontSize: 20, fontWeight: 700)
        modalTitleLabel.text = "Authentication Required"
        modalTitleLabel.font = UIFont.boldSystemFont(ofSize: 20)
        modalTitleLabel.textColor = UIColor(hex: "#1a1a1a")
        modalTitleLabel.textAlignment = .center

        // Modal subtitle (fontSize: 14, color: #666)
        modalSubtitleLabel.text = "Enter your password to complete data signing"
        modalSubtitleLabel.font = UIFont.systemFont(ofSize: 14)
        modalSubtitleLabel.textColor = UIColor(hex: "#666")
        modalSubtitleLabel.textAlignment = .center
        modalSubtitleLabel.numberOfLines = 0

        // Input label (fontSize: 16, fontWeight: 600)
        inputLabel.text = "Password"
        inputLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        inputLabel.textColor = UIColor(hex: "#1a1a1a")

        // Password text field (borderRadius: 12, borderWidth: 2, borderColor: #e0e0e0)
        passwordTextField.placeholder = "Enter your password"
        passwordTextField.isSecureTextEntry = true
        passwordTextField.autocorrectionType = .no
        passwordTextField.autocapitalizationType = .none
        passwordTextField.font = UIFont.systemFont(ofSize: 16)
        passwordTextField.textColor = UIColor(hex: "#1a1a1a")
        passwordTextField.backgroundColor = .white
        passwordTextField.layer.cornerRadius = 12
        passwordTextField.layer.borderWidth = 2
        passwordTextField.layer.borderColor = (UIColor(hex: "#e0e0e0") ?? UIColor.lightGray).cgColor
        passwordTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 40))
        passwordTextField.leftViewMode = .always
        passwordTextField.rightView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 40))
        passwordTextField.rightViewMode = .always
        passwordTextField.delegate = self
        passwordTextField.addTarget(self, action: #selector(passwordTextChanged), for: .editingChanged)

        // Attempts label (fontSize: 14, dynamic color)
        attemptsLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)

        // Alternative auth view (hidden for now - could be shown if alternative methods are available)
        alternativeAuthView.isHidden = true
        alternativeAuthView.backgroundColor = UIColor(hex: "#f8f9fa")
        alternativeAuthView.layer.cornerRadius = 8
        alternativeAuthLabel.text = "Alternative authentication methods available"
        alternativeAuthLabel.font = UIFont.italicSystemFont(ofSize: 12)
        alternativeAuthLabel.textColor = UIColor(hex: "#666")
        alternativeAuthLabel.numberOfLines = 0

        // Cancel button (backgroundColor: #f8f9fa, borderColor: #ddd, borderRadius: 12)
        cancelButton.setTitle("Cancel", for: .normal)
        cancelButton.setTitleColor(UIColor(hex: "#666"), for: .normal)
        cancelButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        cancelButton.backgroundColor = UIColor(hex: "#f8f9fa")
        cancelButton.layer.cornerRadius = 12
        cancelButton.layer.borderWidth = 1
        cancelButton.layer.borderColor = (UIColor(hex: "#ddd") ?? UIColor.lightGray).cgColor

        // Authenticate button (backgroundColor: #007AFF, borderRadius: 12)
        authenticateButton.setTitle("Authenticate", for: .normal)
        authenticateButton.setTitleColor(.white, for: .normal)
        authenticateButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        authenticateButton.backgroundColor = UIColor(hex: "#007AFF")
        authenticateButton.layer.cornerRadius = 12
        authenticateButton.layer.shadowColor = (UIColor(hex: "#007AFF") ?? UIColor.systemBlue).cgColor
        authenticateButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        authenticateButton.layer.shadowOpacity = 0.2
        authenticateButton.layer.shadowRadius = 4

        // Activity indicator
        activityIndicator.color = .white
        activityIndicator.hidesWhenStopped = true

        // Security info (footer - backgroundColor: #f8f9fa, borderRadius bottom: 16)
        securityInfoView.backgroundColor = UIColor(hex: "#f8f9fa")
        securityInfoLabel.text = "🛡️ Your password is securely processed and never stored"
        securityInfoLabel.font = UIFont.italicSystemFont(ofSize: 12)
        securityInfoLabel.textColor = UIColor(hex: "#666")
        securityInfoLabel.numberOfLines = 0
        securityInfoLabel.textAlignment = .center
    }

    private func setupKeyboard() {
        // Dismiss keyboard on tap
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }

    private func updateAttemptsText() {
        let attemptsText: String
        let attemptsColor: UIColor

        // Dynamic color logic (from RN getAttemptsColor)
        if attemptsLeft <= 1 {
            attemptsText = "⚠️ Last attempt remaining"
            attemptsColor = UIColor(hex: "#ff3b30") ?? UIColor.systemRed  // Red
        } else if attemptsLeft <= 2 {
            attemptsText = "\(attemptsLeft) attempts remaining"
            attemptsColor = UIColor(hex: "#ff9500") ?? UIColor.systemOrange  // Orange
        } else {
            attemptsText = "\(attemptsLeft) attempts remaining"
            attemptsColor = UIColor(hex: "#666") ?? UIColor.darkGray  // Gray
        }

        attemptsLabel.text = attemptsText
        attemptsLabel.textColor = attemptsColor
    }

    private func updateSubmittingState() {
        if isSubmitting {
            authenticateButton.setTitle("Authenticating...", for: .normal)
            authenticateButton.backgroundColor = UIColor(hex: "#ccc")
            authenticateButton.isEnabled = false
            cancelButton.isEnabled = false
            activityIndicator.startAnimating()
        } else {
            authenticateButton.setTitle("Authenticate", for: .normal)
            authenticateButton.backgroundColor = UIColor(hex: "#007AFF")
            authenticateButton.isEnabled = !password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            cancelButton.isEnabled = true
            activityIndicator.stopAnimating()
        }
    }

    // MARK: - Actions

    @IBAction func cancelButtonTapped(_ sender: UIButton) {
        print("PasswordChallengeModalViewController - Cancel button tapped")

        // Reset data signing state in SDK (matches RN DataSigningService.resetState())
        let error = RDNAService.shared.resetAuthenticateUserAndSignDataState()

        if error.longErrorCode != 0 {
            print("PasswordChallengeModalViewController - Warning: Failed to reset state: \(error.errorString)")
        } else {
            print("PasswordChallengeModalViewController - State reset successfully")
        }

        // Dismiss modal without authenticating
        passwordTextField.resignFirstResponder()
        dismiss(animated: true) {
            self.onCancelled?()
        }
    }

    @IBAction func authenticateButtonTapped(_ sender: UIButton) {
        // Validate password
        let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPassword.isEmpty else {
            showAlert(title: "Invalid Input", message: "Please enter your password")
            return
        }

        // Set loading state
        isSubmitting = true
        passwordTextField.resignFirstResponder()

        // Call SDK setPassword with challengeMode=12
        let error = RDNAService.shared.setPassword(trimmedPassword, challengeMode: challengeMode)

        if error.longErrorCode != 0 {
            // SDK call failed immediately
            isSubmitting = false
            showAlert(title: "Error", message: "Failed to submit password: \(error.errorString)")
        } else {
            // Success - SDK will trigger onAuthenticateUserAndSignData callback
            // Dismiss modal (no callback needed - parent will receive SDK result)
            dismiss(animated: true)
        }
    }

    @objc private func passwordTextChanged() {
        password = passwordTextField.text ?? ""
        updateSubmittingState()
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    @objc private func keyboardWillShow(notification: NSNotification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {
            return
        }

        let keyboardHeight = keyboardFrame.height

        // Adjust modal position if needed
        UIView.animate(withDuration: 0.3) {
            self.view.frame.origin.y = -keyboardHeight / 4
        }
    }

    @objc private func keyboardWillHide(notification: NSNotification) {
        UIView.animate(withDuration: 0.3) {
            self.view.frame.origin.y = 0
        }
    }

    // MARK: - Helpers

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    // MARK: - Static Factory Method

    /// Shows the password challenge modal from Storyboard (like LDA toggling pattern)
    /// - Parameters:
    ///   - parentViewController: View controller to present from
    ///   - userID: User ID for authentication
    ///   - attemptsLeft: Remaining authentication attempts
    ///   - response: Challenge response from getPassword callback
    ///   - error: Error from getPassword callback
    ///   - onCancelled: Closure called when modal is cancelled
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
            print("PasswordChallengeModalViewController - Failed to instantiate from storyboard")
            return
        }

        // Configure BEFORE presenting
        vc.userID = userID
        vc.attemptsLeft = attemptsLeft
        vc.challengeMode = RDNAChallengeOpMode(rawValue: 12)!  // RDNA_OP_STEP_UP_AUTH_AND_SIGN_DATA
        vc.response = response
        vc.getPasswordError = error
        vc.onCancelled = onCancelled

        // Present modally
        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve

        parentViewController.present(vc, animated: true)
    }
}

// MARK: - UITextFieldDelegate

extension PasswordChallengeModalViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if !password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            authenticateButtonTapped(authenticateButton)
        }
        return true
    }
}
