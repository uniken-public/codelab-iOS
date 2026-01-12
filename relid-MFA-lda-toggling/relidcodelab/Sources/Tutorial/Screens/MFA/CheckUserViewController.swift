//
//  CheckUserViewController.swift
//  relidcodelab
//
//  Transformed from: reactnative/relid-MFA/src/tutorial/screens/mfa/CheckUserScreen.tsx
//  Purpose: Username input screen for MFA authentication flow
//

import UIKit
import RELID

/// CheckUserViewController - Username input screen
/// Triggered by SDK's getUser callback
class CheckUserViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var resultContainerView: UIView!
    @IBOutlet weak var resultLabel: UILabel!
    @IBOutlet weak var inputLabel: UILabel!
    @IBOutlet weak var usernameTextField: UITextField!
    @IBOutlet weak var submitButton: UIButton!
    @IBOutlet weak var helpContainerView: UIView!
    @IBOutlet weak var helpLabel: UILabel!

    // MARK: - Properties

    private var userNames: [String] = []
    private var recentlyLoggedInUser: String = ""
    private var response: RDNAChallengeResponse?
    private var error: RDNAError?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTextField()

        // Pre-fill with recently logged in user if available
        if !recentlyLoggedInUser.isEmpty {
            usernameTextField.text = recentlyLoggedInUser
        }

        // Check and display errors/success message
        checkAndDisplayErrors()
    }

    // MARK: - Setup

    private func setupUI() {
        // Background color - matches RN StyleSheet
        view.backgroundColor = UIColor(hex: "#f8f9fa")

        // Title - matches RN: fontSize: 28, fontWeight: 'bold', color: '#2c3e50'
        titleLabel.text = "Enter Username"
        titleLabel.font = .boldSystemFont(ofSize: 28)
        titleLabel.textColor = UIColor(hex: "#2c3e50")
        titleLabel.textAlignment = .center

        // Subtitle - matches RN: fontSize: 16, color: '#7f8c8d'
        subtitleLabel.text = "Please enter your username to continue"
        subtitleLabel.font = .systemFont(ofSize: 16)
        subtitleLabel.textColor = UIColor(hex: "#7f8c8d")
        subtitleLabel.textAlignment = .center

        // Result container (StatusBanner equivalent) - hidden by default
        resultContainerView.layer.cornerRadius = 8
        resultContainerView.layer.borderWidth = 0
        resultContainerView.layer.borderColor = UIColor.clear.cgColor
        resultContainerView.isHidden = true

        // Result label
        resultLabel.font = .systemFont(ofSize: 14, weight: .medium)
        resultLabel.textAlignment = .center
        resultLabel.numberOfLines = 0

        // Input label - matches RN Input component: fontSize: 16, fontWeight: 'bold'
        inputLabel.text = "Username"
        inputLabel.font = .boldSystemFont(ofSize: 16)
        inputLabel.textColor = UIColor(hex: "#2c3e50")

        // Username text field - matches RN Input component styles
        usernameTextField.placeholder = "Username"
        usernameTextField.borderStyle = .none
        usernameTextField.font = .systemFont(ofSize: 16)
        usernameTextField.autocapitalizationType = .none
        usernameTextField.autocorrectionType = .no
        usernameTextField.backgroundColor = .white  // Force white background
        usernameTextField.textColor = UIColor(hex: "#2c3e50")
        usernameTextField.tintColor = UIColor(hex: "#3498db")  // Cursor color only
        usernameTextField.layer.backgroundColor = UIColor.white.cgColor  // Force layer background
        usernameTextField.layer.borderWidth = 1
        usernameTextField.layer.borderColor = UIColor(hex: "#ddd")?.cgColor
        usernameTextField.layer.cornerRadius = 8
        usernameTextField.layer.masksToBounds = true
        // Add padding to text field
        usernameTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        usernameTextField.leftViewMode = .always
        usernameTextField.rightView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        usernameTextField.rightViewMode = .always

        // Submit button - matches RN Button primary variant
        submitButton.setTitle("Continue", for: .normal)
        submitButton.titleLabel?.font = .boldSystemFont(ofSize: 16)
        submitButton.backgroundColor = UIColor(hex: "#3498db")
        submitButton.setTitleColor(.white, for: .normal)
        submitButton.layer.cornerRadius = 8
        submitButton.contentEdgeInsets = UIEdgeInsets(top: 16, left: 0, bottom: 16, right: 0)

        // Help container - matches RN styles: backgroundColor: '#ecf0f1'
        helpContainerView.backgroundColor = UIColor(hex: "#ecf0f1")
        helpContainerView.layer.cornerRadius = 8

        // Help label
        helpLabel.text = "Enter your username to set the user for the SDK session."
        helpLabel.font = .systemFont(ofSize: 14)
        helpLabel.textColor = UIColor(hex: "#7f8c8d")
        helpLabel.textAlignment = .center
        helpLabel.numberOfLines = 0
    }

    private func setupTextField() {
        usernameTextField.delegate = self
        usernameTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
    }

    // MARK: - Public Methods

    /// Configure the view controller with callback data
    /// - Parameters:
    ///   - userNames: List of previously logged in users
    ///   - recentlyLoggedInUser: Most recently logged in user
    ///   - response: Challenge response from SDK
    ///   - error: Error object from SDK
    func configure(userNames: [String], recentlyLoggedInUser: String, response: RDNAChallengeResponse, error: RDNAError) {
        self.userNames = userNames
        self.recentlyLoggedInUser = recentlyLoggedInUser
        self.response = response
        self.error = error

        // Update UI if view is loaded
        if isViewLoaded {
            // Pre-fill with recently logged in user if available
            if !recentlyLoggedInUser.isEmpty {
                usernameTextField.text = recentlyLoggedInUser
            }

            // Check and display errors
            checkAndDisplayErrors()
        }
    }

    /// Reconfigure with new data (called when SDK calls getUser again for retry)
    /// - Parameters:
    ///   - userNames: List of previously logged in users
    ///   - recentlyLoggedInUser: Most recently logged in user
    ///   - response: Challenge response from SDK
    ///   - error: Error object from SDK
    func reconfigure(userNames: [String], recentlyLoggedInUser: String, response: RDNAChallengeResponse, error: RDNAError) {
        self.userNames = userNames
        self.recentlyLoggedInUser = recentlyLoggedInUser
        self.response = response
        self.error = error

        // Check and display errors
        checkAndDisplayErrors()
    }

    // MARK: - Actions

    @IBAction func submitTapped(_ sender: UIButton) {
        guard let username = usernameTextField.text?.trimmingCharacters(in: .whitespaces),
              !username.isEmpty else {
            showResult("Please enter a username", isSuccess: false)
            return
        }

        hideResult()

        // Call SDK setUser method
        let error = RDNAService.shared.setUser(username)

        if error.longErrorCode != 0 {
            // Error occurred
            showResult(error.errorString ?? "Failed to submit username", isSuccess: false)
        }
        // Success case will trigger SDK callback and navigate automatically
    }

    // MARK: - Helper Methods

    /// Check for API and status errors, display if found
    /// Error handling pattern from RN: Check API error first, then show success
    /// RN equivalent: RDNAEventUtils.hasApiError() then success message
    /// Note: For getUser callback, we only check API errors, not status codes
    private func checkAndDisplayErrors() {
        guard let error = error else { return }

        // 1. Check API error first
        if error.longErrorCode != 0 {
            let errorMessage = error.errorString ?? "Invalid username. Please try again."
            showResult(errorMessage, isSuccess: false)
            return
        }

        // 2. Check status error (statusCode 100 = success)
        if response?.status.statusCode != 100 {
            let errorMessage = response?.status.statusMessage ?? "Invalid error message. Please try again."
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
            // Add left border using CALayer
            let leftBorder = CALayer()
            leftBorder.backgroundColor = UIColor(hex: "#27ae60")?.cgColor
            leftBorder.frame = CGRect(x: 0, y: 0, width: 4, height: resultContainerView.frame.height)
            leftBorder.name = "leftBorder"
            // Remove existing border if any
            resultContainerView.layer.sublayers?.removeAll(where: { $0.name == "leftBorder" })
            resultContainerView.layer.addSublayer(leftBorder)
            resultLabel.textColor = UIColor(hex: "#27ae60")
        } else {
            // Error - matches RN StatusBanner error styles
            resultContainerView.backgroundColor = UIColor(hex: "#fff0f0")
            let leftBorder = CALayer()
            leftBorder.backgroundColor = UIColor(hex: "#e74c3c")?.cgColor
            leftBorder.frame = CGRect(x: 0, y: 0, width: 4, height: resultContainerView.frame.height)
            leftBorder.name = "leftBorder"
            resultContainerView.layer.sublayers?.removeAll(where: { $0.name == "leftBorder" })
            resultContainerView.layer.addSublayer(leftBorder)
            resultLabel.textColor = UIColor(hex: "#e74c3c")

            // Add shake animation to text field for errors
            usernameTextField.shake()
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

extension CheckUserViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        submitTapped(submitButton)
        return true
    }
}

// Note: UIView shake() extension is in Sources/Tutorial/Utils/UIExtensions.swift
