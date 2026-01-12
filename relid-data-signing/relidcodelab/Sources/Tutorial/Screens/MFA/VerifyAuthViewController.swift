//
//  VerifyAuthViewController.swift
//  relidcodelab
//
//  Transformed from: relid-MFA-additional-device-activation/src/tutorial/screens/mfa/VerifyAuthScreen.tsx
//  Purpose: Handle REL-ID Verify device activation with automatic performVerifyAuth(true) call
//  Architecture: Simple ViewController with closures, no MVVM
//

import UIKit
import RELID

/// Verify Auth View Controller
/// Handles new device activation via REL-ID Verify with automatic verification and fallback options
class VerifyAuthViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var errorBanner: UIView!
    @IBOutlet weak var errorLabel: UILabel!
    @IBOutlet weak var processingBanner: UIView!
    @IBOutlet weak var processingLabel: UILabel!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var messageContainer: UIView!
    @IBOutlet weak var messageTitle: UILabel!
    @IBOutlet weak var messageText: UILabel!
    @IBOutlet weak var fallbackContainer: UIView!
    @IBOutlet weak var fallbackTitle: UILabel!
    @IBOutlet weak var fallbackDescription: UILabel!
    @IBOutlet weak var fallbackButton: UIButton!

    // MARK: - Constraint Properties

    private var messageContainerTopConstraint: NSLayoutConstraint?

    // MARK: - Properties (from RN state)

    private var isProcessing = false
    private var userID: String = ""
    private var options: [String] = []
    private var challengeInfo: [RDNAChallengeInfo] = []

    // Screen parameters (from RN route.params)
    var screenTitle: String = "Additional Device Activation"
    var screenSubtitle: String = "Activate this device for secure access"
    var eventData: [RDNAChallengeInfo]?
    var responseData: (userID: String, options: [String], info: [RDNAChallengeInfo])?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()

        // Find and store the message container top constraint for dynamic adjustment
        messageContainerTopConstraint = view.constraints.first { constraint in
            (constraint.firstItem as? UIView) == messageContainer &&
            constraint.firstAttribute == .top
        }

        // Process response data if available (like RN useEffect)
        if let data = responseData {
            processActivationData(data: data)
        }
    }

    // MARK: - Setup

    private func setupUI() {
        // Match RN styles exactly
        view.backgroundColor = UIColor(hex: "#f8f9fa")

        // Title
        titleLabel.text = screenTitle
        titleLabel.font = UIFont.boldSystemFont(ofSize: 28)
        titleLabel.textColor = UIColor(hex: "#2c3e50")
        titleLabel.textAlignment = .center

        // Subtitle
        subtitleLabel.text = screenSubtitle
        subtitleLabel.font = UIFont.systemFont(ofSize: 16)
        subtitleLabel.textColor = UIColor(hex: "#7f8c8d")
        subtitleLabel.textAlignment = .center

        // Close button
        closeButton.layer.cornerRadius = 20
        closeButton.backgroundColor = .white
        closeButton.setTitleColor(UIColor(hex: "#2c3e50"), for: .normal)
        closeButton.titleLabel?.font = UIFont.systemFont(ofSize: 24)
        closeButton.layer.shadowColor = UIColor.black.cgColor
        closeButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        closeButton.layer.shadowRadius = 4
        closeButton.layer.shadowOpacity = 0.1

        // Error banner (hidden by default)
        errorBanner.isHidden = true
        errorBanner.backgroundColor = UIColor(hex: "#fee")
        errorBanner.layer.cornerRadius = 8
        errorBanner.layer.borderWidth = 1
        errorBanner.layer.borderColor = UIColor(hex: "#e74c3c")?.cgColor ?? UIColor.red.cgColor
        errorLabel.textColor = UIColor(hex: "#c0392b")
        errorLabel.font = UIFont.systemFont(ofSize: 14)

        // Processing banner (hidden by default)
        processingBanner.isHidden = true
        processingBanner.backgroundColor = UIColor(hex: "#e3f2fd")
        processingBanner.layer.cornerRadius = 8
        processingLabel.textColor = UIColor(hex: "#1976d2")
        processingLabel.font = UIFont.systemFont(ofSize: 14)
        processingLabel.text = "Processing device activation..."

        // Message container (RN messageContainer style)
        messageContainer.backgroundColor = UIColor(hex: "#e3f2fd")
        messageContainer.layer.cornerRadius = 12
        messageContainer.layer.borderColor = UIColor(hex: "#2196f3")?.cgColor ?? UIColor.blue.cgColor
        messageContainer.layer.borderWidth = 4
        // Create custom layer for left border only
        let leftBorder = CALayer()
        leftBorder.backgroundColor = UIColor(hex: "#2196f3")?.cgColor ?? UIColor.blue.cgColor
        leftBorder.frame = CGRect(x: 0, y: 0, width: 4, height: messageContainer.frame.height)
        messageContainer.layer.addSublayer(leftBorder)

        messageTitle.text = "REL-ID Verify Authentication"
        messageTitle.font = UIFont.boldSystemFont(ofSize: 18)
        messageTitle.textColor = UIColor(hex: "#1976d2")

        messageText.text = "REL-ID Verify notification has been sent to your registered devices. Please approve it to activate this device."
        messageText.font = UIFont.systemFont(ofSize: 16)
        messageText.textColor = UIColor(hex: "#1565c0")
        messageText.numberOfLines = 0

        // Fallback container (RN fallbackContainer style)
        fallbackContainer.backgroundColor = UIColor(hex: "#f5f5f5")
        fallbackContainer.layer.cornerRadius = 12
        fallbackContainer.layer.borderWidth = 1
        fallbackContainer.layer.borderColor = UIColor(hex: "#e0e0e0")?.cgColor ?? UIColor.lightGray.cgColor

        fallbackTitle.text = "Device Not Handy?"
        fallbackTitle.font = UIFont.boldSystemFont(ofSize: 18)
        fallbackTitle.textColor = UIColor(hex: "#2c3e50")
        fallbackTitle.textAlignment = .center

        fallbackDescription.text = "If you don't have access to your registered devices, you can use an alternative activation method."
        fallbackDescription.font = UIFont.systemFont(ofSize: 14)
        fallbackDescription.textColor = UIColor(hex: "#7f8c8d")
        fallbackDescription.textAlignment = .center
        fallbackDescription.numberOfLines = 0

        // Fallback button (outline variant)
        fallbackButton.setTitle("Activate using fallback method", for: .normal)
        fallbackButton.setTitleColor(UIColor(hex: "#3498db"), for: .normal)
        fallbackButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        fallbackButton.layer.cornerRadius = 8
        fallbackButton.layer.borderWidth = 2
        fallbackButton.layer.borderColor = UIColor(hex: "#3498db")?.cgColor ?? UIColor.blue.cgColor
        fallbackButton.backgroundColor = .clear
        // Add proper padding (top, left, bottom, right)
        fallbackButton.contentEdgeInsets = UIEdgeInsets(top: 12, left: 20, bottom: 12, right: 20)
    }

    // MARK: - Data Processing

    /// Process activation data (RN processActivationData equivalent)
    private func processActivationData(data: (userID: String, options: [String], info: [RDNAChallengeInfo])) {
        print("VerifyAuthViewController - Processing activation data")
        self.userID = data.userID
        self.options = data.options
        self.challengeInfo = data.info

        print("VerifyAuthViewController - User: \(userID)")
        print("VerifyAuthViewController - Options: \(options)")

        // Automatically call performVerifyAuth(true) when data is processed (like RN useEffect)
        handleVerifyAuth(proceed: true)
    }

    // MARK: - Event Handlers

    /// Handle REL-ID Verify authentication (RN handleVerifyAuth equivalent)
    private func handleVerifyAuth(proceed: Bool) {
        if isProcessing { return }

        setProcessingState(true)
        hideError()

        print("VerifyAuthViewController - Performing verify auth: \(proceed)")

        let error = RDNAService.shared.performVerifyAuth(proceed)

        setProcessingState(false)

        if error.longErrorCode != 0 {
            showError(message: error.errorString)
        } else {
            print("VerifyAuthViewController - REL-ID Verify notification sent to registered devices")
        }
    }

    /// Handle fallback activation flow (RN handleFallbackFlow equivalent)
    private func handleFallbackFlow() {
        if isProcessing { return }

        setProcessingState(true)
        hideError()

        print("VerifyAuthViewController - Initiating fallback new device activation flow")

        let error = RDNAService.shared.fallbackNewDeviceActivationFlow()

        setProcessingState(false)

        if error.longErrorCode != 0 {
            showError(message: error.errorString)
        } else {
            print("VerifyAuthViewController - Alternative device activation process initiated")
        }
    }

    // MARK: - UI State Management

    private func setProcessingState(_ processing: Bool) {
        isProcessing = processing
        processingBanner.isHidden = !processing
        activityIndicator.isHidden = !processing
        if processing {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }
        closeButton.isEnabled = !processing
        fallbackButton.isEnabled = !processing

        // Adjust message container position based on banner visibility
        updateMessageContainerPosition()
    }

    private func showError(message: String) {
        errorLabel.text = message
        errorBanner.isHidden = false

        // Adjust message container position when error is shown
        updateMessageContainerPosition()
    }

    private func hideError() {
        errorBanner.isHidden = true

        // Adjust message container position when error is hidden
        updateMessageContainerPosition()
    }

    private func updateMessageContainerPosition() {
        // Calculate offset based on visible banners
        var offset: CGFloat = 30 // Default gap from subtitle

        if !errorBanner.isHidden {
            offset += 80 // Error banner height (60) + spacing (20)
        }

        if !processingBanner.isHidden {
            offset += 70 // Processing banner height (60) + spacing (10)
        }

        // Update constraint
        messageContainerTopConstraint?.constant = offset

        // Animate the change
        UIView.animate(withDuration: 0.3) {
            self.view.layoutIfNeeded()
        }
    }

    // MARK: - Actions

    @IBAction func closeButtonTapped(_ sender: UIButton) {
        print("VerifyAuthViewController - Close button tapped, calling resetAuthState")
        let error = RDNAService.shared.resetAuthState()

        if error.longErrorCode != 0 {
            print("VerifyAuthViewController - ResetAuthState error: \(error.errorString)")
        }
    }

    @IBAction func fallbackButtonTapped(_ sender: UIButton) {
        handleFallbackFlow()
    }
}
