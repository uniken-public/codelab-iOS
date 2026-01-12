//
//  DataSigningInputViewController.swift
//  relidcodelab
//
//  Transformed from: relid-codelab-react-native/relid-data-signing/src/tutorial/screens/dataSigning/DataSigningInputScreen.tsx
//  Purpose: Input form for data signing with authentication parameters
//  Architecture: Simple ViewController with direct SDK calls
//

import UIKit
import RELID

/// DataSigningInputViewController - Input screen for data signing
/// Maps RN DataSigningInputScreen component to iOS UIViewController
class DataSigningInputViewController: UIViewController {

    // MARK: - IBOutlets (from RN UI elements)

    // Header bar
    @IBOutlet weak var menuButton: UIButton!

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!

    // Info section (tutorial card)
    @IBOutlet weak var infoView: UIView!
    @IBOutlet weak var infoTitleLabel: UILabel!
    @IBOutlet weak var infoTextLabel: UILabel!

    // Payload input
    @IBOutlet weak var payloadLabel: UILabel!
    @IBOutlet weak var payloadTextView: UITextView!
    @IBOutlet weak var payloadCharCountLabel: UILabel!

    // Auth level
    @IBOutlet weak var authLevelLabel: UILabel!
    @IBOutlet weak var authLevelPicker: UIPickerView!
    @IBOutlet weak var authLevelHelpLabel: UILabel!

    // Authenticator type
    @IBOutlet weak var authenticatorTypeLabel: UILabel!
    @IBOutlet weak var authenticatorTypePicker: UIPickerView!
    @IBOutlet weak var authenticatorTypeHelpLabel: UILabel!

    // Reason input
    @IBOutlet weak var reasonLabel: UILabel!
    @IBOutlet weak var reasonTextField: UITextField!
    @IBOutlet weak var reasonCharCountLabel: UILabel!

    // Submit button
    @IBOutlet weak var submitButton: UIButton!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!

    // MARK: - Properties (from RN useState)

    private var payloadText: String = "" {
        didSet {
            updatePayloadCharCount()
        }
    }

    private var reasonText: String = "" {
        didSet {
            updateReasonCharCount()
        }
    }

    // Use rawValue initializers to avoid Swift enum naming issues
    private var selectedAuthLevel: RDNAAuthLevel = RDNAAuthLevel(rawValue: 4) ?? RDNAAuthLevel(rawValue: 0)!  // Default: Level 4 (Recommended)
    private var selectedAuthenticatorType: RDNAAuthenticatorType = RDNAAuthenticatorType(rawValue: 2) ?? RDNAAuthenticatorType(rawValue: 0)!  // Default: Password (2)

    private var isLoading: Bool = false {
        didSet {
            updateLoadingState()
        }
    }

    private var showPasswordModal: Bool = false

    /// Preserved original password handler (callback preservation pattern)
    private var originalPasswordHandler: ((_ userID: String, _ challengeMode: RDNAChallengeOpMode, _ attemptsLeft: Int, _ response: RDNAChallengeResponse, _ error: RDNAError) -> Void)?

    // Auth level options (from RN DataSigningTypes)
    // Use rawValue initializers to avoid Swift enum naming issues
    private lazy var authLevelOptions: [(level: RDNAAuthLevel, name: String)] = {
        return [
            (RDNAAuthLevel(rawValue: 0)!, "None (0)"),
            (RDNAAuthLevel(rawValue: 1)!, "Level 1 - Logging Credentials"),
            (RDNAAuthLevel(rawValue: 2)!, "Level 2 - NA"),
            (RDNAAuthLevel(rawValue: 3)!, "Level 3 - Other Authenticators"),
            (RDNAAuthLevel(rawValue: 4)!, "Level 4 - Strong Authenticator (Recommended)")
        ]
    }()

    // Authenticator type options (from RN DataSigningTypes)
    // Use rawValue initializers to avoid Swift enum naming issues
    private lazy var authenticatorTypeOptions: [(type: RDNAAuthenticatorType, name: String)] = {
        return [
            (RDNAAuthenticatorType(rawValue: 0)!, "None (0)"),
            (RDNAAuthenticatorType(rawValue: 1)!, "IDV Server Biometric (1)"),
            (RDNAAuthenticatorType(rawValue: 2)!, "Manual Password (2)"),
            (RDNAAuthenticatorType(rawValue: 3)!, "Local Device Authentication (3)")
        ]
    }()

    // Limits (from RN)
    private let payloadMaxLength = 500
    private let reasonMaxLength = 100

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
        setupPickers()
        setupTextInputs()
        MenuViewController.setupSideMenu(for: self)
        setupEventHandlers()

        // Set default picker selections (use rawValue)
        selectAuthLevel(RDNAAuthLevel(rawValue: 4)!)  // Level 4 by default
        selectAuthenticatorType(RDNAAuthenticatorType(rawValue: 2)!)  // Password by default
    }

    deinit {
        cleanupEventHandlers()
    }

    // MARK: - Setup

    private func setupUI() {
        // Apply RN styles from StyleSheet

        // Background
        view.backgroundColor = UIColor(hex: "#f8f9fa")

        // Menu button (hamburger icon)
        menuButton.layer.cornerRadius = 22
        menuButton.backgroundColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0.05)
        menuButton.setTitle("☰", for: .normal)
        menuButton.setTitleColor(UIColor(hex: "#2c3e50"), for: .normal)
        menuButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 20)

        // Title (fontSize: 28, fontWeight: 700)
        titleLabel.text = "Data Signing"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 28)
        titleLabel.textColor = UIColor(hex: "#1a1a1a")

        // Subtitle (fontSize: 16, color: #666)
        subtitleLabel.text = "Sign your data with cryptographic authentication"
        subtitleLabel.font = UIFont.systemFont(ofSize: 16)
        subtitleLabel.textColor = UIColor(hex: "#666")
        subtitleLabel.numberOfLines = 0

        // Info view (tutorial card - backgroundColor: #e8f4fd, borderLeftWidth: 4, borderLeftColor: #007AFF)
        infoView.backgroundColor = UIColor(hex: "#e8f4fd")
        infoView.layer.cornerRadius = 8
        infoView.layer.borderWidth = 4
        infoView.layer.borderColor = (UIColor(hex: "#007AFF") ?? UIColor.systemBlue).cgColor
        infoView.clipsToBounds = true

        // Info title (fontSize: 16, fontWeight: 600)
        infoTitleLabel.text = "How it works:"
        infoTitleLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        infoTitleLabel.textColor = UIColor(hex: "#555")

        // Info text (fontSize: 14, lineHeight: 20)
        let infoText = """
        1. Enter your data payload and select authentication parameters
        2. Click "Sign Data" to initiate the signing process
        3. Complete authentication when prompted
        4. Receive your cryptographically signed data
        """
        infoTextLabel.text = infoText
        infoTextLabel.font = UIFont.systemFont(ofSize: 14)
        infoTextLabel.textColor = UIColor(hex: "#555")
        infoTextLabel.numberOfLines = 0

        // Labels (fontSize: 16, fontWeight: 600)
        let labelFont = UIFont.systemFont(ofSize: 16, weight: .semibold)
        let labelColor = UIColor(hex: "#1a1a1a")
        payloadLabel.font = labelFont
        payloadLabel.textColor = labelColor
        authLevelLabel.font = labelFont
        authLevelLabel.textColor = labelColor
        authenticatorTypeLabel.font = labelFont
        authenticatorTypeLabel.textColor = labelColor
        reasonLabel.font = labelFont
        reasonLabel.textColor = labelColor

        // Text inputs (borderRadius: 8, borderColor: #ddd, backgroundColor: #fff)
        payloadTextView.layer.cornerRadius = 8
        payloadTextView.layer.borderWidth = 1
        payloadTextView.layer.borderColor = (UIColor(hex: "#ddd") ?? UIColor.lightGray).cgColor
        payloadTextView.backgroundColor = UIColor(hex: "#ffffff")
        payloadTextView.font = UIFont.systemFont(ofSize: 16)
        payloadTextView.textColor = UIColor(hex: "#1a1a1a")
        payloadTextView.textContainerInset = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)

        reasonTextField.layer.cornerRadius = 8
        reasonTextField.layer.borderWidth = 1
        reasonTextField.layer.borderColor = (UIColor(hex: "#ddd") ?? UIColor.lightGray).cgColor
        reasonTextField.backgroundColor = UIColor(hex: "#ffffff")
        reasonTextField.font = UIFont.systemFont(ofSize: 16)
        reasonTextField.textColor = UIColor(hex: "#1a1a1a")
        reasonTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 40))
        reasonTextField.leftViewMode = .always

        // Character count labels (fontSize: 12, color: #888)
        payloadCharCountLabel.font = UIFont.systemFont(ofSize: 12)
        payloadCharCountLabel.textColor = UIColor(hex: "#888")
        reasonCharCountLabel.font = UIFont.systemFont(ofSize: 12)
        reasonCharCountLabel.textColor = UIColor(hex: "#888")

        // Help text labels (fontSize: 12, fontStyle: italic)
        authLevelHelpLabel.font = UIFont.italicSystemFont(ofSize: 12)
        authLevelHelpLabel.textColor = UIColor(hex: "#666")
        authenticatorTypeHelpLabel.font = UIFont.italicSystemFont(ofSize: 12)
        authenticatorTypeHelpLabel.textColor = UIColor(hex: "#666")

        // Submit button (backgroundColor: #007AFF, borderRadius: 12)
        submitButton.backgroundColor = UIColor(hex: "#007AFF")
        submitButton.setTitleColor(.white, for: .normal)
        submitButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        submitButton.layer.cornerRadius = 12
        submitButton.layer.shadowColor = (UIColor(hex: "#007AFF") ?? UIColor.systemBlue).cgColor
        submitButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        submitButton.layer.shadowOpacity = 0.2
        submitButton.layer.shadowRadius = 4

        // Activity indicator
        activityIndicator.color = .white
        activityIndicator.hidesWhenStopped = true

        // Initial character counts
        updatePayloadCharCount()
        updateReasonCharCount()
    }

    private func setupPickers() {
        authLevelPicker.delegate = self
        authLevelPicker.dataSource = self

        authenticatorTypePicker.delegate = self
        authenticatorTypePicker.dataSource = self
    }

    private func setupTextInputs() {
        payloadTextView.delegate = self
        reasonTextField.delegate = self
        reasonTextField.addTarget(self, action: #selector(reasonTextChanged), for: .editingChanged)
    }

    private func setupEventHandlers() {
        print("DataSigningInputViewController - Setting up event handlers")

        let delegateManager = RDNADelegateManager.shared

        // Preserve original password handler (callback preservation pattern)
        originalPasswordHandler = delegateManager.onGetPassword

        print("DataSigningInputViewController - Preserved original password handler: \(originalPasswordHandler != nil ? "exists" : "nil")")

        // Register for data signing result callback
        delegateManager.onAuthenticateUserAndSignData = { [weak self] dataSigningDetails, status, error in
            self?.handleSigningResult(dataSigningDetails: dataSigningDetails, status: status, error: error)
        }

        // Register for password challenge with callback preservation
        delegateManager.onGetPassword = { [weak self] userID, challengeMode, attemptsLeft, response, error in
            self?.handleGetPasswordForDataSigning(userID: userID, challengeMode: challengeMode, attemptsLeft: attemptsLeft, response: response, error: error)
        }

        print("DataSigningInputViewController - Event handlers registered with callback preservation")
    }

    private func cleanupEventHandlers() {
        print("DataSigningInputViewController - Cleaning up event handlers")

        let delegateManager = RDNADelegateManager.shared

        // Clear our handler
        delegateManager.onAuthenticateUserAndSignData = nil

        // Restore preserved password handler
        delegateManager.onGetPassword = originalPasswordHandler

        print("DataSigningInputViewController - Event handlers restored")
    }

    // MARK: - Actions (from RN onPress handlers)

    @IBAction func menuButtonTapped(_ sender: UIButton) {
        MenuViewController.presentMenu(from: self)
    }

    @IBAction func signDataTapped(_ sender: UIButton) {
        // Validate form
        guard validateForm() else {
            return
        }

        // Set loading state
        isLoading = true

        // Call SDK method (matches RN rdnaService.authenticateUserAndSignData)
        let error = RDNAService.shared.authenticateUserAndSignData(
            payload: payloadText,
            authLevel: selectedAuthLevel,
            authenticatorType: selectedAuthenticatorType,
            reason: reasonText
        )

        if error.longErrorCode != 0 {
            // SDK call failed immediately
            isLoading = false
            showAlert(title: "Error", message: "Failed to initiate data signing: \(error.errorString)")
        }
        // If success (errorCode == 0), SDK will trigger getPassword callback with challengeMode=12
    }

    // MARK: - Event Handlers (from RN SDK event callbacks)

    /// Handle getPassword events for data signing (challengeMode=12)
    private func handleGetPasswordForDataSigning(userID: String, challengeMode: RDNAChallengeOpMode, attemptsLeft: Int, response: RDNAChallengeResponse, error: RDNAError) {
        print("DataSigningInputViewController - Get password event received")
        print("  ChallengeMode: \(challengeMode.rawValue), AttemptsLeft: \(attemptsLeft)")
        print("  Error Code: \(error.longErrorCode)")

        let mode = Int(challengeMode.rawValue)

        // Only handle data signing password mode (12 = RDNA_OP_STEP_UP_AUTH_AND_SIGN_DATA)
        if mode == 12 {
            print("DataSigningInputViewController - Handling challengeMode 12 for data signing")
            showPasswordModal = true
            presentPasswordChallengeModal(userID: userID, attemptsLeft: Int32(attemptsLeft), response: response, error: error)
        } else {
            // Other challengeModes: call preserved original handler
            print("DataSigningInputViewController - Non-data-signing challengeMode \(mode), calling original handler")
            originalPasswordHandler?(userID, challengeMode, attemptsLeft, response, error)
        }
    }

    private func handleSigningResult(dataSigningDetails: RDNADataSigningDetails, status: RDNARequestStatus, error: RDNAError) {
        isLoading = false

        // Check error first (priority over status)
        if error.longErrorCode != 0 {
            // Error exists - show error message
            print("DataSigningInputViewController - Data signing failed (error)")
            print("  Error Code: \(error.longErrorCode)")
            print("  Error Message: \(error.errorString ?? "N/A")")

            showAlert(title: "Signing Failed", message: error.errorString ?? "An error occurred during data signing")
            return
        }

        // No error - check status
        if status.statusCode == 100 {
            // Success - navigate to result screen
            print("DataSigningInputViewController - Data signing successful!")
            print("  Status Code: \(status.statusCode)")
            print("  Payload Signature: \(dataSigningDetails.payloadSignature ?? "N/A")")
            print("  Signature ID: \(dataSigningDetails.dataSignatureID ?? "N/A")")

            AppCoordinator.shared.showDataSigningResult(dataSigningDetails: dataSigningDetails)
        } else {
            // Status is not 100 - show status message
            print("DataSigningInputViewController - Data signing failed (status)")
            print("  Status Code: \(status.statusCode)")
            print("  Status Message: \(status.statusMessage ?? "N/A")")

            showAlert(title: "Signing Failed", message: status.statusMessage ?? "Data signing failed with status code \(status.statusCode)")
        }
    }

    private func presentPasswordChallengeModal(userID: String, attemptsLeft: Int32, response: RDNAChallengeResponse, error: RDNAError) {
        // Show password challenge modal from Storyboard (like LDA toggling pattern)
        // challengeMode = 12 (RDNA_OP_STEP_UP_AUTH_AND_SIGN_DATA)

        // If modal is already presented (retry scenario), dismiss it first
        if presentedViewController is PasswordChallengeModalViewController {
            print("DataSigningInputViewController - Dismissing existing password modal for retry")
            dismiss(animated: false) { [weak self] in
                guard let self = self else { return }
                self.showNewPasswordModal(userID: userID, attemptsLeft: attemptsLeft, response: response, error: error)
            }
        } else {
            showNewPasswordModal(userID: userID, attemptsLeft: attemptsLeft, response: response, error: error)
        }
    }

    private func showNewPasswordModal(userID: String, attemptsLeft: Int32, response: RDNAChallengeResponse, error: RDNAError) {
        PasswordChallengeModalViewController.show(
            in: self,
            userID: userID,
            attemptsLeft: attemptsLeft,
            response: response,
            error: error,
            onCancelled: { [weak self] in
                // Reset loading state when modal is dismissed (cancel button)
                print("DataSigningInputViewController - Password modal cancelled, resetting loading state")
                self?.isLoading = false
            }
        )
    }

    // MARK: - Helpers

    private func validateForm() -> Bool {
        // Trim whitespace
        let trimmedPayload = payloadText.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedReason = reasonText.trimmingCharacters(in: .whitespacesAndNewlines)

        // Validate payload
        if trimmedPayload.isEmpty {
            showAlert(title: "Validation Error", message: "Please enter a data payload to sign")
            return false
        }

        // Validate reason
        if trimmedReason.isEmpty {
            showAlert(title: "Validation Error", message: "Please enter a signing reason")
            return false
        }

        return true
    }

    private func updatePayloadCharCount() {
        payloadCharCountLabel.text = "\(payloadText.count)/\(payloadMaxLength)"
    }

    private func updateReasonCharCount() {
        reasonCharCountLabel.text = "\(reasonText.count)/\(reasonMaxLength)"
    }

    private func updateLoadingState() {
        if isLoading {
            submitButton.setTitle("Processing...", for: .normal)
            submitButton.backgroundColor = UIColor(hex: "#ccc")
            submitButton.isEnabled = false
            activityIndicator.startAnimating()
        } else {
            submitButton.setTitle("Sign Data", for: .normal)
            submitButton.backgroundColor = UIColor(hex: "#007AFF")
            submitButton.isEnabled = true
            activityIndicator.stopAnimating()
        }
    }

    private func selectAuthLevel(_ level: RDNAAuthLevel) {
        if let index = authLevelOptions.firstIndex(where: { $0.level == level }) {
            authLevelPicker.selectRow(index, inComponent: 0, animated: false)
            selectedAuthLevel = level
        }
    }

    private func selectAuthenticatorType(_ type: RDNAAuthenticatorType) {
        if let index = authenticatorTypeOptions.firstIndex(where: { $0.type == type }) {
            authenticatorTypePicker.selectRow(index, inComponent: 0, animated: false)
            selectedAuthenticatorType = type
        }
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    @objc private func reasonTextChanged() {
        if let text = reasonTextField.text {
            reasonText = String(text.prefix(reasonMaxLength))
            if text.count > reasonMaxLength {
                reasonTextField.text = reasonText
            }
        }
    }
}

// MARK: - UITextViewDelegate

extension DataSigningInputViewController: UITextViewDelegate {
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let currentText = textView.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: text)

        // Enforce max length
        if updatedText.count <= payloadMaxLength {
            payloadText = updatedText
            return true
        }
        return false
    }
}

// MARK: - UITextFieldDelegate

extension DataSigningInputViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}

// MARK: - UIPickerViewDataSource, UIPickerViewDelegate

extension DataSigningInputViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if pickerView == authLevelPicker {
            return authLevelOptions.count
        } else {
            return authenticatorTypeOptions.count
        }
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView == authLevelPicker {
            return authLevelOptions[row].name
        } else {
            return authenticatorTypeOptions[row].name
        }
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if pickerView == authLevelPicker {
            selectedAuthLevel = authLevelOptions[row].level
        } else {
            selectedAuthenticatorType = authenticatorTypeOptions[row].type
        }
    }
}
