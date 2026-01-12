//
//  SessionAlertViewController.swift
//  relidcodelab
//
//  Transformed from: reactnative/relid-MFA-session-management/src/uniken/components/modals/SessionModal.tsx
//  Purpose: Modal alert for session timeout warnings
//  UI: Storyboard-based with IBOutlets (visual, copy-paste friendly)
//
//  Two Alert Modes:
//  1. Hard Timeout (Mandatory): Red theme, only "Close" button, session expired
//  2. Idle Timeout (Warning): Orange theme, "Extend" + "Close" buttons, can extend
//
//  Features:
//  - Countdown timer (MM:SS format)
//  - Background time tracking (app suspend/resume)
//  - Prevents back dismissal (must tap button)
//  - Loading state during extension request
//

import UIKit
import RELID

/// SessionAlertViewController - Modal UI for session timeout alerts
class SessionAlertViewController: UIViewController {

    // MARK: - Alert Types

    enum AlertType {
        case hardTimeout    // Session expired (mandatory)
        case idleTimeout    // Session expiring (can extend)
    }

    // MARK: - IBOutlets (Connected from Storyboard)

    @IBOutlet weak var overlayView: UIView!
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var headerView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var iconLabel: UILabel!
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var countdownContainerView: UIView!
    @IBOutlet weak var countdownLabelTitle: UILabel!
    @IBOutlet weak var countdownLabel: UILabel!
    @IBOutlet weak var extendButton: UIButton!
    @IBOutlet weak var dismissButton: UIButton!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!

    // MARK: - Properties

    private var alertType: AlertType = .idleTimeout
    private var message: String = ""
    private var timeLeftInSeconds: Int = 0
    private var canExtend: Bool = false
    private var countdown: Int = 0
    private var countdownTimer: Timer?
    private var backgroundTime: Date?

    // Callbacks
    private var onExtend: (() -> Void)?
    private var onDismiss: (() -> Void)?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackgroundHandling()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        startCountdown()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        stopCountdown()
    }

    // MARK: - Configuration

    /// Configure the alert with data and callbacks
    /// - Parameters:
    ///   - type: Alert type (hard or idle timeout)
    ///   - message: Message to display
    ///   - timeLeftInSeconds: Time remaining
    ///   - canExtend: Whether extend button should be shown
    ///   - onExtend: Extend button callback
    ///   - onDismiss: Dismiss button callback
    func configure(
        type: AlertType,
        message: String,
        timeLeftInSeconds: Int,
        canExtend: Bool,
        onExtend: @escaping () -> Void,
        onDismiss: @escaping () -> Void
    ) {
        self.alertType = type
        self.message = message
        self.timeLeftInSeconds = timeLeftInSeconds
        self.canExtend = canExtend
        self.countdown = timeLeftInSeconds
        self.onExtend = onExtend
        self.onDismiss = onDismiss

        // Ensure UI is loaded
        loadViewIfNeeded()

        // Update UI
        updateUIForAlertType()
        updateCountdownDisplay()
    }

    /// Set processing state (during extension request)
    /// - Parameter processing: Whether request is in progress
    func setProcessing(_ processing: Bool) {
        DispatchQueue.main.async {
            self.extendButton.isEnabled = !processing
            self.dismissButton.isEnabled = !processing

            if processing {
                self.extendButton.setTitle("Extending...", for: .normal)
                self.activityIndicator.startAnimating()
            } else {
                self.extendButton.setTitle("Extend Session", for: .normal)
                self.activityIndicator.stopAnimating()
            }
        }
    }

    // MARK: - UI Updates

    private func updateUIForAlertType() {
        switch alertType {
        case .hardTimeout:
            // Red theme for hard timeout
            headerView.backgroundColor = UIColor(red: 0.863, green: 0.149, blue: 0.149, alpha: 1.0) // #dc2626
            titleLabel.text = "🔐 Session Expired"
            subtitleLabel.text = "Your session has expired. You will be redirected to the home screen."
            iconLabel.text = "🔐"

            // Hide countdown and extend button for hard timeout
            countdownContainerView.isHidden = true
            extendButton.isHidden = true

        case .idleTimeout:
            // Orange theme for idle timeout
            headerView.backgroundColor = UIColor(red: 0.965, green: 0.62, blue: 0.043, alpha: 1.0) // #f59e0b
            titleLabel.text = "⚠️ Session Timeout Warning"
            subtitleLabel.text = canExtend
                ? "Your session will expire soon. You can extend it or let it timeout."
                : "Your session will expire soon."
            iconLabel.text = "⏱️"

            // Show countdown
            countdownContainerView.isHidden = false

            // Show/hide extend button based on canExtend
            extendButton.isHidden = !canExtend
        }

        messageLabel.text = message
    }

    private func updateCountdownDisplay() {
        let minutes = countdown / 60
        let seconds = countdown % 60
        countdownLabel.text = String(format: "%d:%02d", minutes, seconds)
    }

    // MARK: - Countdown Timer

    private func startCountdown() {
        stopCountdown() // Clear any existing timer

        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }

            if self.countdown > 0 {
                self.countdown -= 1
                self.updateCountdownDisplay()
            } else {
                self.stopCountdown()
            }
        }
    }

    private func stopCountdown() {
        countdownTimer?.invalidate()
        countdownTimer = nil
    }

    // MARK: - Background Handling

    private func setupBackgroundHandling() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appDidEnterBackground),
            name: UIApplication.didEnterBackgroundNotification,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appWillEnterForeground),
            name: UIApplication.willEnterForegroundNotification,
            object: nil
        )
    }

    @objc private func appDidEnterBackground() {
        backgroundTime = Date()
        print("SessionAlertViewController - App entered background")
    }

    @objc private func appWillEnterForeground() {
        guard let backgroundTime = backgroundTime else { return }

        let elapsed = Int(Date().timeIntervalSince(backgroundTime))
        print("SessionAlertViewController - App returned from background, elapsed: \(elapsed)s")

        // Update countdown based on elapsed time
        countdown = max(0, countdown - elapsed)
        updateCountdownDisplay()

        self.backgroundTime = nil
    }

    // MARK: - Actions

    @IBAction @objc(extendButtonTappedWithSender:)
    func extendButtonTapped(_ sender: UIButton) {
        print("SessionAlertViewController - Extend button tapped")
        onExtend?()
    }

    @IBAction @objc(dismissButtonTappedWithSender:)
    func dismissButtonTapped(_ sender: UIButton) {
        print("SessionAlertViewController - Dismiss button tapped")
        onDismiss?()
    }

    // MARK: - Cleanup

    deinit {
        NotificationCenter.default.removeObserver(self)
        stopCountdown()
    }
}
