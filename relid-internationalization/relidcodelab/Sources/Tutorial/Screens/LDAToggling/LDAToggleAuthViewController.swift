//
//  LDAToggleAuthViewController.swift
//  relidcodelab
//
//  Reference: flutter/relid-MFA-lda-toggling/lib/tutorial/screens/lda_toggling/lda_toggle_auth_dialog.dart
//  Purpose: Unified modal for ALL authentication challenges during LDA toggling
//  UI: Storyboard-based (Main.storyboard) with show/hide based on challengeMode
//
//  Challenge Modes:
//  - Mode 5: Password verification (single field) - to disable LDA
//  - Mode 14: Password creation (two fields + policy) - to enable LDA
//  - Mode 15: Password verification (single field) - to disable LDA
//  - Mode 16: LDA consent (no password, consent UI) - to enable LDA
//

import UIKit
import RELID

/// Authentication Type Mapping (same as LDATogglingViewController)
private let authTypeNames: [Int: String] = [
    0: "None",
    1: "Biometric Authentication",  // RDNA_LDA_FINGERPRINT
    2: "Face ID",                    // RDNA_LDA_FACE
    3: "Pattern Authentication",     // RDNA_LDA_PATTERN
    4: "Biometric Authentication",   // RDNA_LDA_SSKB_PASSWORD
    9: "Biometric Authentication",   // RDNA_DEVICE_LDA
]

/// Dialog Mode enum
enum LDAToggleDialogMode {
    case password           // ChallengeMode 5, 15 - Password verification
    case passwordCreate     // ChallengeMode 14 - Password creation
    case consent            // ChallengeMode 16 - LDA consent
}

class LDAToggleAuthViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var userLabel: UILabel!
    @IBOutlet weak var attemptsLabel: UILabel!
    @IBOutlet weak var authTypeCard: UIView!
    @IBOutlet weak var authTypeNameLabel: UILabel!
    @IBOutlet weak var errorContainer: UIView!
    @IBOutlet weak var errorLabel: UILabel!
    @IBOutlet weak var infoContainer: UIView!
    @IBOutlet weak var infoLabel: UILabel!
    @IBOutlet weak var passwordFieldContainer: UIView!
    @IBOutlet weak var passwordField: UITextField!
    @IBOutlet weak var confirmPasswordContainer: UIView!
    @IBOutlet weak var confirmPasswordField: UITextField!
    @IBOutlet weak var submitButton: UIButton!
    @IBOutlet weak var cancelButton: UIButton!

    // Height constraints for collapsible sections
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var contentView: UIView!

    // MARK: - Height Constraint Outlets
    @IBOutlet weak var attemptsLabelHeight: NSLayoutConstraint!
    @IBOutlet weak var errorContainerHeight: NSLayoutConstraint!
    @IBOutlet weak var infoContainerHeight: NSLayoutConstraint!
    @IBOutlet weak var authTypeCardHeight: NSLayoutConstraint!
    @IBOutlet weak var passwordFieldContainerHeight: NSLayoutConstraint!
    @IBOutlet weak var confirmPasswordContainerHeight: NSLayoutConstraint!

    // MARK: - Properties

    private var challengeMode: Int = 5
    private var userID: String = ""
    private var attemptsLeft: Int = 3
    private var passwordData: (RDNAChallengeResponse, RDNAError)?
    private var consentData: (RDNALDACapabilities, RDNAChallengeResponse, RDNAError)?
    private var onCancelled: (() -> Void)?

    private var mode: LDAToggleDialogMode = .password
    private var errorMessage: String?
    private var isSubmitting = false
    private var passwordPolicyMessage: String?
    private var ldaAuthType: RDNALDACapabilities?
    private var ldaAuthTypeName: String?

    // Password visibility toggles (Flutter pattern)
    private var passwordVisible = false
    private var confirmPasswordVisible = false

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupPasswordVisibilityToggles()
        setupModalShadow()
        configureUI()

        // Auto-focus password field
        if mode != .consent {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                self?.passwordField.becomeFirstResponder()
            }
        }
    }


    // MARK: - Setup

    /// Setup password visibility toggle buttons (Flutter pattern: suffixIcon)
    private func setupPasswordVisibilityToggles() {
        // Password field toggle
        let passwordToggle = UIButton(type: .custom)
        passwordToggle.setImage(UIImage(systemName: "eye.slash.fill"), for: .normal)
        passwordToggle.tintColor = UIColor(hex: "#7f8c8d")
        passwordToggle.frame = CGRect(x: 0, y: 0, width: 44, height: 44)
        passwordToggle.addTarget(self, action: #selector(togglePasswordVisibility), for: .touchUpInside)
        passwordField.rightView = passwordToggle
        passwordField.rightViewMode = .always

        // Confirm password field toggle
        let confirmToggle = UIButton(type: .custom)
        confirmToggle.setImage(UIImage(systemName: "eye.slash.fill"), for: .normal)
        confirmToggle.tintColor = UIColor(hex: "#7f8c8d")
        confirmToggle.frame = CGRect(x: 0, y: 0, width: 44, height: 44)
        confirmToggle.addTarget(self, action: #selector(toggleConfirmPasswordVisibility), for: .touchUpInside)
        confirmPasswordField.rightView = confirmToggle
        confirmPasswordField.rightViewMode = .always

        // Add border styling to match Flutter OutlineInputBorder
        setupTextFieldBorder(passwordField)
        setupTextFieldBorder(confirmPasswordField)
    }

    /// Setup text field border styling to match Flutter OutlineInputBorder
    private func setupTextFieldBorder(_ textField: UITextField) {
        textField.borderStyle = .none
        textField.layer.borderWidth = 1
        textField.layer.borderColor = UIColor(hex: "#cccccc")?.cgColor
        textField.layer.cornerRadius = 4

        // Add padding
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: textField.frame.height))
        textField.leftView = paddingView
        textField.leftViewMode = .always
    }

    /// Setup modal shadow for better visual polish
    private func setupModalShadow() {
        // Add shadow to scrollView (which contains the white content view)
        scrollView.layer.shadowColor = UIColor.black.cgColor
        scrollView.layer.shadowOffset = CGSize(width: 0, height: 2)
        scrollView.layer.shadowRadius = 12
        scrollView.layer.shadowOpacity = 0.2
        scrollView.layer.masksToBounds = false

        // Ensure contentView keeps its rounded corners
        contentView.layer.masksToBounds = true
    }

    @objc private func togglePasswordVisibility() {
        passwordVisible.toggle()
        passwordField.isSecureTextEntry = !passwordVisible

        // Update icon
        let iconName = passwordVisible ? "eye.fill" : "eye.slash.fill"
        if let button = passwordField.rightView as? UIButton {
            button.setImage(UIImage(systemName: iconName), for: .normal)
        }
    }

    @objc private func toggleConfirmPasswordVisibility() {
        confirmPasswordVisible.toggle()
        confirmPasswordField.isSecureTextEntry = !confirmPasswordVisible

        // Update icon
        let iconName = confirmPasswordVisible ? "eye.fill" : "eye.slash.fill"
        if let button = confirmPasswordField.rightView as? UIButton {
            button.setImage(UIImage(systemName: iconName), for: .normal)
        }
    }

    // MARK: - Configuration

    func configure(challengeMode: Int, userID: String, attemptsLeft: Int, passwordData: (RDNAChallengeResponse, RDNAError)? = nil, consentData: (RDNALDACapabilities, RDNAChallengeResponse, RDNAError)? = nil, onCancelled: (() -> Void)? = nil) {
        print("LDAToggleAuthViewController - configure() called")
        print("  ChallengeMode: \(challengeMode), UserID: \(userID), AttemptsLeft: \(attemptsLeft)")

        self.challengeMode = challengeMode
        self.userID = userID
        self.attemptsLeft = attemptsLeft
        self.passwordData = passwordData
        self.consentData = consentData
        self.onCancelled = onCancelled

        // Determine mode based on challengeMode
        if challengeMode == 16 {
            mode = .consent
            ldaAuthType = consentData?.0
            ldaAuthTypeName = authTypeNames[Int(consentData?.0.rawValue ?? 1)] ?? "Biometric Authentication"
            print("  Mode: CONSENT (LDA consent)")
        } else if challengeMode == 14 {
            mode = .passwordCreate
            print("  Mode: PASSWORD CREATE")
        } else {
            mode = .password
            print("  Mode: PASSWORD VERIFY")
        }

        // Process errors
        processResponseData()

        // Parse password policy for mode 14
        if mode == .passwordCreate {
            parsePasswordPolicy()
        }
    }

    private func configureUI() {
        // Configure UI based on mode
        switch mode {
        case .password:
            configurePasswordMode()
        case .passwordCreate:
            configurePasswordCreateMode()
        case .consent:
            configureConsentMode()
        }

        // Update user label
        let attributedText = NSMutableAttributedString()
        attributedText.append(NSAttributedString(string: "User: ", attributes: [
            .font: UIFont.systemFont(ofSize: 14),
            .foregroundColor: UIColor(hex: "#7f8c8d") ?? .gray
        ]))
        attributedText.append(NSAttributedString(string: userID, attributes: [
            .font: UIFont.boldSystemFont(ofSize: 14),
            .foregroundColor: UIColor(hex: "#2c3e50") ?? .black
        ]))
        userLabel.attributedText = attributedText

        // Show/hide error container (Flutter pattern: if statement)
        if let error = errorMessage {
            errorContainer.isHidden = false
            errorLabel.text = error
            errorContainerHeight.constant = 80  // Visible (supports multi-line text)
        } else {
            errorContainer.isHidden = true
            errorContainerHeight.constant = 0  // Collapsed
        }
    }

    private func configurePasswordMode() {
        titleLabel.text = "Verify Your Password"
        subtitleLabel.text = "Enter your password to disable LDA authentication"
        submitButton.setTitle("Verify", for: .normal)

        // Show: attempts label, password field
        // Hide: auth type card, confirm password, info (will be shown if policy exists)
        attemptsLabel.isHidden = false
        passwordFieldContainer.isHidden = false
        authTypeCard.isHidden = true
        confirmPasswordContainer.isHidden = true
        infoContainer.isHidden = true

        // Collapse hidden sections (Flutter pattern: if statement removes from layout)
        attemptsLabelHeight.constant = 17  // Visible
        authTypeCardHeight.constant = 0
        passwordFieldContainerHeight.constant = 74  // Visible
        confirmPasswordContainerHeight.constant = 0
        infoContainerHeight.constant = 0

        // Update attempts label with color coding
        updateAttemptsLabel()
    }

    private func configurePasswordCreateMode() {
        titleLabel.text = "Create Password"
        subtitleLabel.text = "Set a password to enable LDA authentication"
        submitButton.setTitle("Create Password", for: .normal)

        // Show: password field, confirm password, info (policy)
        // Hide: attempts label, auth type card
        attemptsLabel.isHidden = true
        passwordFieldContainer.isHidden = false
        authTypeCard.isHidden = true
        confirmPasswordContainer.isHidden = false

        // Collapse hidden sections
        attemptsLabelHeight.constant = 0  // Collapsed
        authTypeCardHeight.constant = 0
        passwordFieldContainerHeight.constant = 74  // Visible
        confirmPasswordContainerHeight.constant = 74  // Visible (updated for 48pt field height)

        // Show password policy if available
        if let policy = passwordPolicyMessage {
            infoContainer.isHidden = false
            infoLabel.text = policy
            infoContainerHeight.constant = 80  // Visible (supports multi-line text)
        } else {
            infoContainer.isHidden = true
            infoContainerHeight.constant = 0
        }
    }

    private func configureConsentMode() {
        titleLabel.text = "Enable LDA Authentication"
        subtitleLabel.text = "Use biometric authentication for faster and more secure login"
        submitButton.setTitle("Enable LDA", for: .normal)

        // Show: auth type card, info
        // Hide: attempts label, password fields
        attemptsLabel.isHidden = true
        authTypeCard.isHidden = false
        passwordFieldContainer.isHidden = true
        confirmPasswordContainer.isHidden = true

        // Collapse hidden sections
        attemptsLabelHeight.constant = 0
        passwordFieldContainerHeight.constant = 0
        confirmPasswordContainerHeight.constant = 0
        authTypeCardHeight.constant = 80

        // Update auth type card
        authTypeNameLabel.text = ldaAuthTypeName ?? "Biometric Authentication"

        // Show info message
        infoContainer.isHidden = false
        infoLabel.text = "Once enabled, you'll be able to use \(ldaAuthTypeName?.lowercased() ?? "biometric authentication") to authenticate instead of your password."
        infoContainerHeight.constant = 80

        // Force layout update
        view.setNeedsLayout()
        view.layoutIfNeeded()
    }

    private func updateAttemptsLabel() {
        let attributedText = NSMutableAttributedString()
        attributedText.append(NSAttributedString(string: "Attempts remaining: ", attributes: [
            .font: UIFont.systemFont(ofSize: 14),
            .foregroundColor: UIColor(hex: "#7f8c8d") ?? .gray
        ]))

        // Color code based on attempts
        var attemptsColor = UIColor(hex: "#27ae60") ?? .green // green
        if attemptsLeft <= 2 { attemptsColor = UIColor(hex: "#f39c12") ?? .orange } // orange
        if attemptsLeft <= 1 { attemptsColor = UIColor(hex: "#e74c3c") ?? .red } // red

        attributedText.append(NSAttributedString(string: "\(attemptsLeft)", attributes: [
            .font: UIFont.boldSystemFont(ofSize: 14),
            .foregroundColor: attemptsColor
        ]))
        attemptsLabel.attributedText = attributedText
    }

    // MARK: - Data Processing

    private func processResponseData() {
        if mode == .consent, let (_, _, error) = consentData {
            if error.longErrorCode != 0 {
                errorMessage = error.errorString
            }
        } else if let (_, error) = passwordData {
            // Check API errors first
            if error.longErrorCode != 0 {
                errorMessage = error.errorString
                return
            }

            // Check status errors
            if let status = passwordData?.0.status, status.statusCode != 100 && status.statusCode != 0 {
                errorMessage = status.statusMessage ?? "Verification failed"
            }
        }
    }

    private func parsePasswordPolicy() {
        guard let challengeInfo = passwordData?.0.info else {
            passwordPolicyMessage = "Please create a strong password"
            return
        }

        // Extract RELID_PASSWORD_POLICY from challengeInfo
        for item in challengeInfo {
            if item.infoKey == "RELID_PASSWORD_POLICY" {
                let policyJson = item.infoMessage
                passwordPolicyMessage = PasswordPolicyHelper.parseAndGeneratePolicyMessage(from: policyJson)
                print("LDAToggleAuthViewController - Password policy parsed: \(passwordPolicyMessage ?? "")")
                return
            }
        }

        passwordPolicyMessage = "Please create a strong password"
    }

    // MARK: - Actions

    @IBAction func handleSubmitTapped(_ sender: UIButton) {
        print("LDAToggleAuthViewController - Submit button tapped (mode: \(mode))")
        switch mode {
        case .password:
            handlePasswordSubmit()
        case .passwordCreate:
            handlePasswordCreateSubmit()
        case .consent:
            handleConsentSubmit()
        }
    }

    @IBAction func handleCancelTapped(_ sender: UIButton) {
        print("LDAToggleAuthViewController - Cancel button tapped")
        handleCancel()
    }

    private func handlePasswordSubmit() {
        let password = passwordField.text?.trimmingCharacters(in: .whitespaces) ?? ""

        if password.isEmpty {
            errorMessage = "Please enter your password"
            errorContainer.isHidden = false
            errorLabel.text = errorMessage
            errorContainerHeight.constant = 80
            return
        }

        print("LDAToggleAuthViewController - Calling setPassword API (challengeMode: \(challengeMode))")

        isSubmitting = true
        updateSubmitButton()

        let challengeOpMode = RDNAChallengeOpMode(rawValue: challengeMode) ?? .CHALLENGE_OP_VERIFY
        let error = RDNAService.shared.setPassword(password, challengeMode: challengeOpMode)

        print("LDAToggleAuthViewController - SetPassword response: longErrorCode=\(error.longErrorCode)")

        if error.longErrorCode != 0 {
            print("  Error: \(error.errorString ?? "Unknown error")")
            isSubmitting = false
            errorMessage = error.errorString
            errorContainer.isHidden = false
            errorLabel.text = errorMessage
            errorContainerHeight.constant = 80
            updateSubmitButton()
            return
        }

        print("LDAToggleAuthViewController - Password verified successfully, closing dialog")
        dismiss(animated: true)
    }

    private func handlePasswordCreateSubmit() {
        let password = passwordField.text?.trimmingCharacters(in: .whitespaces) ?? ""
        let confirmPassword = confirmPasswordField.text?.trimmingCharacters(in: .whitespaces) ?? ""

        if password.isEmpty {
            errorMessage = "Please enter a password"
            errorContainer.isHidden = false
            errorLabel.text = errorMessage
            errorContainerHeight.constant = 80  // Multi-line support
            return
        }

        if confirmPassword.isEmpty {
            errorMessage = "Please confirm your password"
            errorContainer.isHidden = false
            errorLabel.text = errorMessage
            errorContainerHeight.constant = 80  // Multi-line support
            return
        }

        if password != confirmPassword {
            errorMessage = "Passwords do not match"
            errorContainer.isHidden = false
            errorLabel.text = errorMessage
            errorContainerHeight.constant = 80
            return
        }

        print("LDAToggleAuthViewController - Calling setPassword API (create mode, challengeMode: \(challengeMode))")

        isSubmitting = true
        updateSubmitButton()

        let challengeOpMode = RDNAChallengeOpMode(rawValue: challengeMode) ?? .CHALLENGE_OP_SET
        let error = RDNAService.shared.setPassword(password, challengeMode: challengeOpMode)

        print("LDAToggleAuthViewController - SetPassword response: longErrorCode=\(error.longErrorCode)")

        if error.longErrorCode != 0 {
            print("  Error: \(error.errorString ?? "Unknown error")")
            isSubmitting = false
            errorMessage = error.errorString
            errorContainer.isHidden = false
            errorLabel.text = errorMessage
            errorContainerHeight.constant = 80
            updateSubmitButton()
            return
        }

        print("LDAToggleAuthViewController - Password created successfully, closing dialog")
        dismiss(animated: true)
    }

    private func handleConsentSubmit() {
        print("LDAToggleAuthViewController - Calling setUserConsentForLDA API (consent: true, challengeMode: \(challengeMode))")

        isSubmitting = true
        updateSubmitButton()

        let error = RDNAService.shared.setUserConsentForLDA(
            shouldEnrollLDA: true,
            challengeMode: RDNAChallengeOpMode(rawValue: challengeMode) ?? .AUTHORIZE_LDA_MANAGEMENT,
            authenticationType: ldaAuthType ?? .RDNA_LDA_FINGERPRINT
        )

        print("LDAToggleAuthViewController - SetUserConsentForLDA response: longErrorCode=\(error.longErrorCode)")

        if error.longErrorCode != 0 {
            print("  Error: \(error.errorString ?? "Unknown error")")
            isSubmitting = false
            errorMessage = error.errorString
            errorContainer.isHidden = false
            errorLabel.text = errorMessage
            errorContainerHeight.constant = 80
            updateSubmitButton()
            return
        }

        print("LDAToggleAuthViewController - LDA consent submitted successfully, closing dialog")
        dismiss(animated: true)
    }

    private func handleCancel() {
        print("LDAToggleAuthViewController - User cancelled (mode: \(mode))")

        if isSubmitting {
            print("  Already processing, ignoring cancel")
            return
        }

        // For consent mode, send rejection to SDK
        if mode == .consent {
            print("LDAToggleAuthViewController - Calling setUserConsentForLDA API (consent: false)")
            isSubmitting = true
            updateSubmitButton()

            let error = RDNAService.shared.setUserConsentForLDA(
                shouldEnrollLDA: false,
                challengeMode: RDNAChallengeOpMode(rawValue: challengeMode) ?? .AUTHORIZE_LDA_MANAGEMENT,
                authenticationType: ldaAuthType ?? .RDNA_LDA_FINGERPRINT
            )

            print("LDAToggleAuthViewController - SetUserConsentForLDA (rejection) response: longErrorCode=\(error.longErrorCode)")
        }

        // Notify parent
        onCancelled?()

        print("LDAToggleAuthViewController - Closing dialog")
        dismiss(animated: true)
    }

    // MARK: - UI Update Helpers
    // Note: Keyboard management is handled by IQKeyboardManager

    private func updateSubmitButton() {
        if isSubmitting {
            submitButton.setTitle("", for: .normal)
            submitButton.isEnabled = false
            cancelButton.isEnabled = false

            // Add activity indicator to button
            let indicator = UIActivityIndicatorView(style: .medium)
            indicator.color = .white
            indicator.startAnimating()
            indicator.center = CGPoint(x: submitButton.bounds.midX, y: submitButton.bounds.midY)
            indicator.tag = 999 // Tag to find and remove later
            submitButton.addSubview(indicator)
        } else {
            // Remove activity indicator
            if let indicator = submitButton.viewWithTag(999) {
                indicator.removeFromSuperview()
            }

            // Restore button title
            switch mode {
            case .password:
                submitButton.setTitle("Verify", for: .normal)
            case .passwordCreate:
                submitButton.setTitle("Create Password", for: .normal)
            case .consent:
                submitButton.setTitle("Enable LDA", for: .normal)
            }

            submitButton.isEnabled = true
            cancelButton.isEnabled = true
        }
    }

    // MARK: - Static Factory Method

    /// Shows the LDA Toggle Auth modal from Storyboard
    static func show(
        in parentViewController: UIViewController,
        challengeMode: Int,
        userID: String,
        attemptsLeft: Int,
        passwordData: (RDNAChallengeResponse, RDNAError)? = nil,
        consentData: (RDNALDACapabilities, RDNAChallengeResponse, RDNAError)? = nil,
        onCancelled: (() -> Void)? = nil
    ) {

        let storyboard = UIStoryboard(name: "Main", bundle: nil)

        guard let vc = storyboard.instantiateViewController(withIdentifier: "LDAToggleAuthViewController") as? LDAToggleAuthViewController else {
            return
        }


        // Configure BEFORE accessing view (to prevent premature viewDidLoad)
        vc.configure(
            challengeMode: challengeMode,
            userID: userID,
            attemptsLeft: attemptsLeft,
            passwordData: passwordData,
            consentData: consentData,
            onCancelled: onCancelled
        )

        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve

        parentViewController.present(vc, animated: true) {
        }
    }
}
