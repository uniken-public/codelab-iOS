//
//  ActivationCodeViewController.swift
//  relidcodelab
//
//  Transformed from: reactnative/relid-MFA/src/tutorial/screens/mfa/ActivationCodeScreen.tsx
//  Purpose: Activation code (OTP) input screen for MFA authentication flow
//

import UIKit
import RELID

/// ActivationCodeViewController - Activation code/OTP input screen
/// Triggered by SDK's getActivationCode callback
class ActivationCodeViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var attemptsContainerView: UIView!
    @IBOutlet weak var attemptsLabel: UILabel!
    @IBOutlet weak var resultContainerView: UIView!
    @IBOutlet weak var resultLabel: UILabel!
    @IBOutlet weak var inputLabel: UILabel!
    @IBOutlet weak var activationCodeTextField: UITextField!
    @IBOutlet weak var submitButton: UIButton!
    @IBOutlet weak var resendButton: UIButton!
    @IBOutlet weak var helpContainerView: UIView!
    @IBOutlet weak var helpLabel: UILabel!
    @IBOutlet weak var closeButton: UIButton!

    // MARK: - Properties

    private var userID: String = ""
    private var verificationKey: String = ""
    private var attemptsLeft: Int = 0
    private var response: RDNAChallengeResponse?
    private var error: RDNAError?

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
        // Background color - matches RN StyleSheet
        view.backgroundColor = UIColor(hex: "#f8f9fa")

        // Title - matches RN: fontSize: 28, fontWeight: 'bold', color: '#2c3e50'
        titleLabel.text = "Enter Activation Code"
        titleLabel.font = .boldSystemFont(ofSize: 28)
        titleLabel.textColor = UIColor(hex: "#2c3e50")
        titleLabel.textAlignment = .center

        // Subtitle - matches RN: fontSize: 16, color: '#7f8c8d'
        subtitleLabel.text = "Please enter the activation code sent to you"
        subtitleLabel.font = .systemFont(ofSize: 16)
        subtitleLabel.textColor = UIColor(hex: "#7f8c8d")
        subtitleLabel.textAlignment = .center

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

        // Input label - matches RN Input component
        inputLabel.text = "Activation Code"
        inputLabel.font = .boldSystemFont(ofSize: 16)
        inputLabel.textColor = UIColor(hex: "#2c3e50")

        // Activation code text field - matches RN Input component
        activationCodeTextField.placeholder = "Enter activation code"
        activationCodeTextField.borderStyle = .none
        activationCodeTextField.font = .systemFont(ofSize: 16)
        activationCodeTextField.keyboardType = .default
        activationCodeTextField.autocapitalizationType = .none
        activationCodeTextField.autocorrectionType = .no
        activationCodeTextField.backgroundColor = .white  // Force white background
        activationCodeTextField.textColor = UIColor(hex: "#2c3e50")
        activationCodeTextField.tintColor = UIColor(hex: "#3498db")  // Cursor color only
        activationCodeTextField.layer.backgroundColor = UIColor.white.cgColor  // Force layer background
        activationCodeTextField.layer.borderWidth = 1
        activationCodeTextField.layer.borderColor = UIColor(hex: "#ddd")?.cgColor
        activationCodeTextField.layer.cornerRadius = 8
        activationCodeTextField.layer.masksToBounds = true
        // Add padding
        activationCodeTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        activationCodeTextField.leftViewMode = .always
        activationCodeTextField.rightView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        activationCodeTextField.rightViewMode = .always

        // Submit button - matches RN Button primary variant
        submitButton.setTitle("Submit Code", for: .normal)
        submitButton.titleLabel?.font = .boldSystemFont(ofSize: 16)
        submitButton.backgroundColor = UIColor(hex: "#3498db")
        submitButton.setTitleColor(.white, for: .normal)
        submitButton.layer.cornerRadius = 8
        submitButton.contentEdgeInsets = UIEdgeInsets(top: 16, left: 0, bottom: 16, right: 0)

        // Resend button - matches RN Button secondary variant
        resendButton.setTitle("Resend Activation Code", for: .normal)
        resendButton.titleLabel?.font = .boldSystemFont(ofSize: 16)
        resendButton.backgroundColor = .clear
        resendButton.setTitleColor(UIColor(hex: "#3498db"), for: .normal)
        resendButton.layer.borderWidth = 2
        resendButton.layer.borderColor = UIColor(hex: "#3498db")?.cgColor
        resendButton.layer.cornerRadius = 8
        resendButton.contentEdgeInsets = UIEdgeInsets(top: 16, left: 0, bottom: 16, right: 0)

        // Help container - matches RN styles
        helpContainerView.backgroundColor = UIColor(hex: "#ecf0f1")
        helpContainerView.layer.cornerRadius = 8

        // Help label
        helpLabel.text = "Enter the activation code you received to verify your identity. If you haven't received it, click \"Resend Activation Code\" to get a new one."
        helpLabel.font = .systemFont(ofSize: 14)
        helpLabel.textColor = UIColor(hex: "#7f8c8d")
        helpLabel.textAlignment = .center
        helpLabel.numberOfLines = 0

        // Close button - matches RN CloseButton component
        closeButton.setTitle("✕", for: .normal)
        closeButton.titleLabel?.font = .boldSystemFont(ofSize: 18)
        closeButton.setTitleColor(UIColor(hex: "#666"), for: .normal)
        closeButton.backgroundColor = UIColor(white: 0, alpha: 0.1)
        closeButton.layer.cornerRadius = 20 // 40x40 circle
        closeButton.layer.borderWidth = 1
        closeButton.layer.borderColor = UIColor(white: 0, alpha: 0.2).cgColor
    }

    private func setupTextField() {
        activationCodeTextField.delegate = self
        activationCodeTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
    }

    private func updateInfoLabels() {
        // Update attempts left warning banner
        if attemptsLeft > 0 {
            attemptsLabel.text = "Attempts remaining: \(attemptsLeft)"
            attemptsContainerView.isHidden = false
        } else {
            attemptsContainerView.isHidden = true
        }
    }

    // MARK: - Public Methods

    /// Configure the view controller with callback data
    /// - Parameters:
    ///   - userID: User ID requesting activation
    ///   - verificationKey: Verification key for the activation code
    ///   - attemptsLeft: Number of attempts remaining
    ///   - response: Challenge response from SDK
    ///   - error: Error object from SDK
    func configure(userID: String, verificationKey: String, attemptsLeft: Int, response: RDNAChallengeResponse, error: RDNAError) {
        self.userID = userID
        self.verificationKey = verificationKey
        self.attemptsLeft = attemptsLeft
        self.response = response
        self.error = error

        // Update UI if view is loaded
        if isViewLoaded {
            updateInfoLabels()
            checkAndDisplayErrors()
        }
    }

    /// Reconfigure with new data (called when SDK calls getActivationCode again for retry)
    /// - Parameters:
    ///   - userID: User ID requesting activation
    ///   - verificationKey: Verification key for the activation code
    ///   - attemptsLeft: Number of attempts remaining
    ///   - response: Challenge response from SDK
    ///   - error: Error object from SDK
    func reconfigure(userID: String, verificationKey: String, attemptsLeft: Int, response: RDNAChallengeResponse, error: RDNAError) {
        self.userID = userID
        self.verificationKey = verificationKey
        self.attemptsLeft = attemptsLeft
        self.response = response
        self.error = error

        // Update UI labels
        updateInfoLabels()
        checkAndDisplayErrors()
    }

    // MARK: - Actions

    @IBAction func submitTapped(_ sender: UIButton) {
        guard let code = activationCodeTextField.text?.trimmingCharacters(in: .whitespaces),
              !code.isEmpty else {
            showResult("Please enter the activation code", isSuccess: false)
            return
        }

        hideResult()

        // Call SDK setActivationCode method
        let error = RDNAService.shared.setActivationCode(code)

        if error.longErrorCode != 0 {
            // Error occurred
            showResult(error.errorString ?? "Failed to submit activation code", isSuccess: false)
        }
        // Success case will trigger SDK callback and navigate automatically
    }

    @IBAction func resendTapped(_ sender: UIButton) {
        hideResult()

        // Disable button temporarily to prevent multiple requests
        resendButton.isEnabled = false
        resendButton.alpha = 0.5

        // Call SDK resendActivationCode method
        let error = RDNAService.shared.resendActivationCode()

        if error.longErrorCode != 0 {
            // Error occurred
            showResult(error.errorString ?? "Failed to resend activation code", isSuccess: false)
            resendButton.isEnabled = true
            resendButton.alpha = 1.0
        } else {
            // Success
            showResult("Activation code resent successfully", isSuccess: true)

            // Re-enable button after 3 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
                self?.resendButton.isEnabled = true
                self?.resendButton.alpha = 1.0
            }
        }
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
            let errorMessage = error.errorString ?? "Invalid activation code. Please try again."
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
    /// - Parameters:
    ///   - message: Message to display
    ///   - isSuccess: true for success (green), false for error (red)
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

            // Add shake animation for errors
            activationCodeTextField.shake()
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

extension ActivationCodeViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        submitTapped(submitButton)
        return true
    }
}
