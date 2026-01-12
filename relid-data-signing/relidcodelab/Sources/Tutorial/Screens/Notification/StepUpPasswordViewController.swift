//
//  StepUpPasswordViewController.swift
//  relidcodelab
//
//  Transformed from: relid-step-up-auth-notification/src/uniken/components/modals/StepUpPasswordDialog.tsx
//  Purpose: Modal dialog for step-up authentication during notification actions
//  Challenge Mode: 3 (RDNA_OP_AUTHORIZE_NOTIFICATION)
//
//  Features:
//  - Password input with visibility toggle
//  - Attempts left counter with color-coding
//  - Error message display
//  - Loading state during authentication
//  - Notification context display
//  - Auto-focus on password field
//

import UIKit
import RELID

/// Step-Up Password View Controller
/// Modal dialog for password re-authentication when SDK requires step-up auth (challengeMode = 3)
class StepUpPasswordViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var overlayView: UIView!
    @IBOutlet weak var modalContainer: UIView!
    @IBOutlet weak var headerView: UIView!
    @IBOutlet weak var headerTitle: UILabel!
    @IBOutlet weak var headerSubtitle: UILabel!
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var contentView: UIView!
    @IBOutlet weak var notificationContainer: UIView!
    @IBOutlet weak var notificationTitleLabel: UILabel!
    @IBOutlet weak var attemptsContainer: UIView!
    @IBOutlet weak var attemptsLabel: UILabel!
    @IBOutlet weak var errorContainer: UIView!
    @IBOutlet weak var errorContainerHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var errorLabel: UILabel!
    @IBOutlet weak var inputLabel: UILabel!
    @IBOutlet weak var passwordInputWrapper: UIView!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var visibilityButton: UIButton!
    @IBOutlet weak var submitButton: UIButton!
    @IBOutlet weak var submitButtonLabel: UILabel!
    @IBOutlet weak var submitLoadingIndicator: UIActivityIndicatorView!
    @IBOutlet weak var cancelButton: UIButton!

    // MARK: - Properties

    /// Notification title to display in dialog
    var notificationTitle: String = ""

    /// Number of attempts left for password entry
    var attemptsLeft: Int = 3

    /// Error message to display (if any)
    var errorMessage: String? = nil

    /// Whether password submission is in progress
    var isSubmitting: Bool = false {
        didSet {
            // Only update UI if view is loaded
            if isViewLoaded {
                updateSubmittingState()
            }
        }
    }

    /// Closure called when user submits password
    var onSubmitPassword: ((String) -> Void)?

    /// Closure called when user cancels dialog
    var onCancel: (() -> Void)?

    private var isPasswordVisible: Bool = false
    private var isDismissing: Bool = false

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        print("StepUpPasswordViewController - viewDidLoad called")
        print("  notificationTitle: \(notificationTitle)")
        print("  attemptsLeft: \(attemptsLeft)")
        print("  isSubmitting: \(isSubmitting)")

        setupUI()
        updateUIState()

        print("StepUpPasswordViewController - UI setup complete")

        // Auto-focus password field after a short delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.passwordTextField.becomeFirstResponder()
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        print("StepUpPasswordViewController - viewDidAppear called")

        // Animate modal appearance
        modalContainer.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        modalContainer.alpha = 0
        overlayView.alpha = 0

        print("StepUpPasswordViewController - Starting modal animation")
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0, options: .curveEaseOut) {
            self.modalContainer.transform = .identity
            self.modalContainer.alpha = 1
            self.overlayView.alpha = 1
        }
    }

    // MARK: - Setup

    private func setupUI() {
        // Overlay (semi-transparent background)
        overlayView.backgroundColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0.75)

        // Modal container
        modalContainer.backgroundColor = .white
        modalContainer.layer.cornerRadius = 16
        modalContainer.layer.shadowColor = UIColor.black.cgColor
        modalContainer.layer.shadowOffset = CGSize(width: 0, height: 4)
        modalContainer.layer.shadowOpacity = 0.3
        modalContainer.layer.shadowRadius = 8

        // Header
        headerView.backgroundColor = UIColor(hex: "#3b82f6")
        headerView.layer.cornerRadius = 16
        headerView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]

        headerTitle.text = "🔐 Authentication Required"
        headerTitle.font = UIFont.boldSystemFont(ofSize: 20)
        headerTitle.textColor = .white
        headerTitle.textAlignment = .center

        headerSubtitle.text = "Please verify your password to authorize this action"
        headerSubtitle.font = UIFont.systemFont(ofSize: 14)
        headerSubtitle.textColor = UIColor(hex: "#dbeafe")
        headerSubtitle.textAlignment = .center
        headerSubtitle.numberOfLines = 0

        // Scroll view
        scrollView.showsVerticalScrollIndicator = false
        scrollView.keyboardDismissMode = .interactive

        // Notification container
        notificationContainer.backgroundColor = UIColor(hex: "#f0f9ff")
        notificationContainer.layer.cornerRadius = 8
        notificationContainer.layer.borderWidth = 0
        notificationContainer.layer.borderColor = UIColor(hex: "#3b82f6")?.cgColor
        // Add left border using layer
        let leftBorder = CALayer()
        leftBorder.backgroundColor = UIColor(hex: "#3b82f6")?.cgColor
        leftBorder.frame = CGRect(x: 0, y: 0, width: 4, height: notificationContainer.bounds.height)
        leftBorder.name = "leftBorder"
        notificationContainer.layer.addSublayer(leftBorder)

        notificationTitleLabel.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        notificationTitleLabel.textColor = UIColor(hex: "#1e40af")
        notificationTitleLabel.textAlignment = .center
        notificationTitleLabel.numberOfLines = 0

        // Attempts container
        attemptsContainer.layer.cornerRadius = 8
        attemptsLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        attemptsLabel.textAlignment = .center

        // Error container
        errorContainer.backgroundColor = UIColor(hex: "#fef2f2")
        errorContainer.layer.cornerRadius = 8
        errorContainer.layer.borderWidth = 0
        errorContainer.layer.borderColor = UIColor(hex: "#dc2626")?.cgColor
        // Add left border
        let errorLeftBorder = CALayer()
        errorLeftBorder.backgroundColor = UIColor(hex: "#dc2626")?.cgColor
        errorLeftBorder.frame = CGRect(x: 0, y: 0, width: 4, height: errorContainer.bounds.height)
        errorLeftBorder.name = "leftBorder"
        errorContainer.layer.addSublayer(errorLeftBorder)

        errorLabel.font = UIFont.systemFont(ofSize: 14)
        errorLabel.textColor = UIColor(hex: "#7f1d1d")
        errorLabel.textAlignment = .center
        errorLabel.numberOfLines = 0

        // Input label
        inputLabel.text = "Password"
        inputLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        inputLabel.textColor = UIColor(hex: "#374151")

        // Password input wrapper
        passwordInputWrapper.layer.borderWidth = 1
        passwordInputWrapper.layer.borderColor = UIColor(hex: "#d1d5db")?.cgColor
        passwordInputWrapper.layer.cornerRadius = 8
        passwordInputWrapper.backgroundColor = .white

        // Password text field
        passwordTextField.isSecureTextEntry = true
        passwordTextField.placeholder = "Enter your password"
        passwordTextField.font = UIFont.systemFont(ofSize: 16)
        passwordTextField.textColor = UIColor(hex: "#1f2937")
        passwordTextField.autocapitalizationType = .none
        passwordTextField.autocorrectionType = .no
        passwordTextField.returnKeyType = .done
        passwordTextField.delegate = self

        // Visibility button
        visibilityButton.setTitle("🙈", for: .normal)
        visibilityButton.titleLabel?.font = UIFont.systemFont(ofSize: 20)

        // Submit button
        submitButton.backgroundColor = UIColor(hex: "#3b82f6")
        submitButton.layer.cornerRadius = 8
        submitButton.layer.shadowColor = UIColor.black.cgColor
        submitButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        submitButton.layer.shadowOpacity = 0.1
        submitButton.layer.shadowRadius = 2

        submitButtonLabel.text = "Verify & Continue"
        submitButtonLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        submitButtonLabel.textColor = .white

        submitLoadingIndicator.hidesWhenStopped = true

        // Cancel button
        cancelButton.backgroundColor = UIColor(hex: "#f3f4f6")
        cancelButton.layer.cornerRadius = 8
        cancelButton.setTitle("Cancel", for: .normal)
        cancelButton.setTitleColor(UIColor(hex: "#6b7280"), for: .normal)
        cancelButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        // Update left border heights
        if let leftBorder = notificationContainer.layer.sublayers?.first(where: { $0.name == "leftBorder" }) {
            leftBorder.frame = CGRect(x: 0, y: 0, width: 4, height: notificationContainer.bounds.height)
        }

        if let errorLeftBorder = errorContainer.layer.sublayers?.first(where: { $0.name == "leftBorder" }) {
            errorLeftBorder.frame = CGRect(x: 0, y: 0, width: 4, height: errorContainer.bounds.height)
        }
    }

    private func updateUIState() {
        // Notification title
        notificationTitleLabel.text = notificationTitle

        // Attempts counter
        let shouldShowAttempts = attemptsLeft <= 3
        attemptsContainer.isHidden = !shouldShowAttempts

        if shouldShowAttempts {
            let color = getAttemptsColor()
            attemptsContainer.backgroundColor = color.withAlphaComponent(0.2)
            attemptsLabel.textColor = color

            let attemptWord = attemptsLeft == 1 ? "attempt" : "attempts"
            attemptsLabel.text = "\(attemptsLeft) \(attemptWord) remaining"
        }

        // Error message
        if let error = errorMessage, !error.isEmpty {
            errorContainer.isHidden = false
            errorContainerHeightConstraint.constant = 60
            errorLabel.text = error

            // Clear password field when error is shown
            passwordTextField.text = ""
        } else {
            errorContainer.isHidden = true
            errorContainerHeightConstraint.constant = 0
        }

        // Button states
        updateSubmittingState()
    }

    private func updateSubmittingState() {
        let password = passwordTextField.text ?? ""
        let canSubmit = !password.trimmingCharacters(in: .whitespaces).isEmpty && !isSubmitting

        submitButton.isEnabled = canSubmit
        submitButton.alpha = canSubmit ? 1.0 : 0.6

        cancelButton.isEnabled = !isSubmitting
        cancelButton.alpha = isSubmitting ? 0.6 : 1.0

        passwordTextField.isEnabled = !isSubmitting
        visibilityButton.isEnabled = !isSubmitting

        if isSubmitting {
            submitButtonLabel.text = "Verifying..."
            submitLoadingIndicator.startAnimating()
        } else {
            submitButtonLabel.text = "Verify & Continue"
            submitLoadingIndicator.stopAnimating()
        }
    }

    private func getAttemptsColor() -> UIColor {
        if attemptsLeft == 1 {
            return UIColor(hex: "#dc2626") ?? .red // Red
        } else if attemptsLeft == 2 {
            return UIColor(hex: "#f59e0b") ?? .orange // Orange
        } else {
            return UIColor(hex: "#10b981") ?? .green // Green
        }
    }

    // MARK: - Actions

    @IBAction func visibilityButtonTapped(_ sender: UIButton) {
        isPasswordVisible.toggle()
        passwordTextField.isSecureTextEntry = !isPasswordVisible
        visibilityButton.setTitle(isPasswordVisible ? "👁️" : "🙈", for: .normal)
    }

    @IBAction func submitButtonTapped(_ sender: UIButton) {
        handleSubmit()
    }

    @IBAction func cancelButtonTapped(_ sender: UIButton) {
        dismiss()
    }

    @IBAction func overlayTapped(_ sender: UITapGestureRecognizer) {
        if !isSubmitting {
            dismiss()
        }
    }

    private func handleSubmit() {
        guard let password = passwordTextField.text?.trimmingCharacters(in: .whitespaces),
              !password.isEmpty,
              !isSubmitting else {
            return
        }

        onSubmitPassword?(password)
    }

    // MARK: - Public Methods

    /// Update dialog state from parent view controller
    func updateState(attemptsLeft: Int, errorMessage: String?, isSubmitting: Bool) {
        self.attemptsLeft = attemptsLeft
        self.errorMessage = errorMessage
        self.isSubmitting = isSubmitting
        updateUIState()
    }

    /// Dismiss modal with animation
    func dismiss() {
        // Prevent double dismissal (if user taps cancel + overlay simultaneously)
        guard !isDismissing else {
            print("StepUpPasswordViewController - Already dismissing, ignoring")
            return
        }

        isDismissing = true
        passwordTextField.resignFirstResponder()

        UIView.animate(withDuration: 0.2, animations: {
            self.modalContainer.alpha = 0
            self.overlayView.alpha = 0
        }) { _ in
            self.dismiss(animated: false) {
                self.onCancel?()
            }
        }
    }
}

// MARK: - UITextFieldDelegate

extension StepUpPasswordViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        handleSubmit()
        return true
    }

    func textFieldDidChangeSelection(_ textField: UITextField) {
        // Update button state as user types
        updateSubmittingState()
    }
}
