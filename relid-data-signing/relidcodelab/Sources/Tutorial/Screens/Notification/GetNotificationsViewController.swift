//
//  GetNotificationsViewController.swift
//  relidcodelab
//
//  Transformed from: relid-step-up-auth-notification/src/tutorial/screens/notification/GetNotificationsScreen.tsx
//  Purpose: Display and manage notifications with auto-load, action handling, and step-up authentication
//  Architecture: Simple ViewController with UITableView, no MVVM
//  Step-Up Auth: Handles challengeMode 3 (RDNA_OP_AUTHORIZE_NOTIFICATION) with password re-authentication
//

import UIKit
import RELID

/// Notification Item Model (matches RN RDNANotificationItem)
struct NotificationItem {
    let notificationUUID: String
    let subject: String
    let message: String
    let createTimestamp: String
    let expiryTimestamp: String?
    let actionPerformed: String?
    let actions: [NotificationAction]
    let createEpoch: TimeInterval

    struct NotificationAction {
        let action: String
        let label: String
    }
}

/// Get Notifications View Controller
/// Displays notifications with automatic loading and action handling
class GetNotificationsViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var menuButton: UIButton!
    @IBOutlet weak var headerTitle: UILabel!
    @IBOutlet weak var refreshButton: UIButton!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var loadingContainer: UIView!
    @IBOutlet weak var loadingIndicator: UIActivityIndicatorView!
    @IBOutlet weak var loadingLabel: UILabel!
    @IBOutlet weak var errorContainer: UIView!
    @IBOutlet weak var errorLabel: UILabel!
    @IBOutlet weak var retryButton: UIButton!
    @IBOutlet weak var emptyContainer: UIView!
    @IBOutlet weak var emptyIconLabel: UILabel!
    @IBOutlet weak var emptyTitleLabel: UILabel!
    @IBOutlet weak var emptyMessageLabel: UILabel!
    @IBOutlet weak var emptyRefreshButton: UIButton!

    // MARK: - Properties

    private var notifications: [NotificationItem] = []
    private var selectedNotification: NotificationItem?
    private var isLoading = false
    private var errorMessage: String?
    private var actionLoading = false
    private var actionModal: NotificationActionModalViewController?

    // Step-Up Authentication State (NEW - for challengeMode 3)
    private var showStepUpAuth = false
    private var stepUpAttemptsLeft: Int = 3
    private var stepUpErrorMessage: String? = nil
    private var stepUpSubmitting = false
    private var stepUpModal: StepUpPasswordViewController?
    private var originalGetPasswordHandler: ((_ userID: String, _ challengeMode: RDNAChallengeOpMode, _ attemptsLeft: Int, _ response: RDNAChallengeResponse, _ error: RDNAError) -> Void)?

    // Screen parameters (from RN route.params)
    var userID: String = ""
    var sessionID: String = ""
    var sessionType: Int = 0
    var jwtToken: String = ""

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTableView()
        MenuViewController.setupSideMenu(for: self)
        setupEventHandlers()

        // Auto-load notifications on screen mount (like RN useEffect)
        loadNotifications()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // Cleanup event handlers (like RN useEffect cleanup)
        cleanupEventHandlers()
    }

    // MARK: - Setup

    private func setupUI() {
        view.backgroundColor = UIColor(hex: "#f8f9fa")

        // Header
        headerTitle.text = "Notifications"
        headerTitle.font = UIFont.boldSystemFont(ofSize: 18)
        headerTitle.textColor = UIColor(hex: "#2c3e50")

        // Menu button
        menuButton.layer.cornerRadius = 22
        menuButton.backgroundColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0.05)
        menuButton.setTitle("☰", for: .normal)
        menuButton.setTitleColor(UIColor(hex: "#2c3e50"), for: .normal)
        menuButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 20)

        // Refresh button
        refreshButton.layer.cornerRadius = 22
        refreshButton.backgroundColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0.05)
        refreshButton.setTitle("🔄", for: .normal)
        refreshButton.titleLabel?.font = UIFont.systemFont(ofSize: 18)

        // Loading UI
        loadingLabel.text = "Loading notifications..."
        loadingLabel.font = UIFont.systemFont(ofSize: 16)
        loadingLabel.textColor = UIColor(hex: "#7f8c8d")

        // Error UI
        errorLabel.font = UIFont.systemFont(ofSize: 16)
        errorLabel.textColor = UIColor(hex: "#e74c3c")
        errorLabel.textAlignment = .center
        errorLabel.numberOfLines = 0

        retryButton.setTitle("Retry", for: .normal)
        retryButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        retryButton.layer.cornerRadius = 8
        retryButton.backgroundColor = UIColor(hex: "#3498db")

        // Empty state UI
        emptyIconLabel.text = "📭"
        emptyIconLabel.font = UIFont.systemFont(ofSize: 64)

        emptyTitleLabel.text = "No Notifications"
        emptyTitleLabel.font = UIFont.boldSystemFont(ofSize: 20)
        emptyTitleLabel.textColor = UIColor(hex: "#2c3e50")

        emptyMessageLabel.text = "You don't have any notifications at the moment."
        emptyMessageLabel.font = UIFont.systemFont(ofSize: 16)
        emptyMessageLabel.textColor = UIColor(hex: "#7f8c8d")
        emptyMessageLabel.textAlignment = .center
        emptyMessageLabel.numberOfLines = 0

        emptyRefreshButton.setTitle("🔄 Refresh", for: .normal)
        emptyRefreshButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        emptyRefreshButton.layer.cornerRadius = 8
        emptyRefreshButton.backgroundColor = UIColor(hex: "#3498db")

        // Initial state: hide all, show loading
        updateUIState()
    }

    private func setupTableView() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorStyle = .none
        tableView.backgroundColor = UIColor(hex: "#f8f9fa")
        // Cell is registered in Storyboard as prototype cell
    }

    private func setupEventHandlers() {
        // Setup SDK event handlers (like RN useEffect)
        RDNADelegateManager.shared.onGetNotifications = { [weak self] status in
            self?.handleNotificationsReceived(status: status)
        }

        RDNADelegateManager.shared.onUpdateNotification = { [weak self] status in
            self?.handleUpdateNotificationReceived(status: status)
        }

        // STEP-UP AUTH: Preserve original getPassword handler and chain for challengeMode 3
        // This implements the callback preservation pattern from RN
        originalGetPasswordHandler = RDNADelegateManager.shared.onGetPassword

        RDNADelegateManager.shared.onGetPassword = { [weak self] userID, challengeMode, attemptsLeft, response, error in
            self?.handleGetPasswordStepUp(userID: userID, challengeMode: challengeMode, attemptsLeft: attemptsLeft, response: response, error: error)
        }
    }

    private func cleanupEventHandlers() {
        // Cleanup SDK event handlers (like RN useEffect cleanup)
        RDNADelegateManager.shared.onGetNotifications = nil
        RDNADelegateManager.shared.onUpdateNotification = nil

        // STEP-UP AUTH: Restore original getPassword handler
        RDNADelegateManager.shared.onGetPassword = originalGetPasswordHandler
        originalGetPasswordHandler = nil
    }

    // MARK: - Data Loading

    /// Load notifications from SDK (RN loadNotifications equivalent)
    private func loadNotifications() {
        isLoading = true
        errorMessage = nil
        updateUIState()

        print("GetNotificationsViewController - Calling getNotifications API")
        let error = RDNAService.shared.getNotifications()

        if error.longErrorCode != 0 {
            errorMessage = error.errorString
            isLoading = false
            updateUIState()
        }
    }

    /// Handle notifications received from onGetNotifications event
    private func handleNotificationsReceived(status: RDNAStatusGetNotifications) {
        print("GetNotificationsViewController - Received notifications event")
        isLoading = false

        // Check for SDK errors first
        let error = status.error
        if error.longErrorCode != 0 {
            let errorMessage = error.errorString
            print("GetNotificationsViewController - Get notifications error: \(errorMessage)")
            self.errorMessage = errorMessage
            updateUIState()
            return
        }

        // Check response status
        let responseStatus = status.status
        if responseStatus.statusCode != .RESP_STATUS_SUCCESS {
            let statusMessage = responseStatus.message
            print("GetNotificationsViewController - Get notifications status error: \(statusMessage)")
            self.errorMessage = statusMessage
            updateUIState()
            return
        }

        // Success - parse notifications
        print("  Total count: \(status.totalNotificationCount)")
        print("  Fetched count: \(status.fetchedNotificationCount)")

        let notificationsList = status.notifications ?? []
        if !notificationsList.isEmpty {
            notifications = notificationsList.map { notification in
                // Parse notification body (first language entry)
                let body = notification.notfBody.first
                let subject = body?.subject ?? "No Subject"
                let message = body?.notificationMessage ?? "No Message"

                // Parse actions
                let actions = notification.expectedResponse.map { expected in
                    NotificationItem.NotificationAction(
                        action: expected.response ?? "",
                        label: expected.responseLabel ?? ""
                    )
                } ?? []

                return NotificationItem(
                    notificationUUID: notification.notificationID ?? "",
                    subject: subject,
                    message: message,
                    createTimestamp: formatTimestamp(notification.notificationCreatedEpochTime),
                    expiryTimestamp: notification.notificationExpireEpochTime > 0 ? formatTimestamp(notification.notificationExpireEpochTime) : nil,
                    actionPerformed: notification.notificationResponse,
                    actions: actions,
                    createEpoch: notification.notificationCreatedEpochTime
                )
            }

            // Sort notifications by timestamp (latest first)
            notifications.sort { $0.createEpoch > $1.createEpoch }

            print("GetNotificationsViewController - Parsed \(notifications.count) notifications")
        } else {
            notifications = []
            print("GetNotificationsViewController - No notifications available")
        }

        updateUIState()
        tableView.reloadData()
    }

    /// Handle update notification response from onUpdateNotification event
    /// ENHANCED: Handles step-up auth critical errors (110, 153, 131)
    private func handleUpdateNotificationReceived(status: RDNAStatusUpdateNotification) {
        print("GetNotificationsViewController - Received update notification event")
        actionLoading = false
        actionModal?.isActionLoading = false // Reset modal loading state
        stepUpSubmitting = false

        // STEP-UP AUTH: Check for LDA cancelled (error code 131)
        // This only occurs when LDA is cancelled AND Password is NOT enrolled
        // If Password IS enrolled, SDK directly triggers getPassword (no error)
        let error = status.error
        if error.longErrorCode == 131 {
            print("GetNotificationsViewController - LDA cancelled, Password not enrolled")
            dismissStepUpModal()

            showAlert(
                title: "Authentication Cancelled",
                message: "Local device authentication was cancelled. Please try again."
            ) {
                // Keep action modal open to allow user to retry
                // User can tap action button again to retry LDA
            }
            return
        }

        // Check for other SDK errors
        if error.longErrorCode != 0 {
            let errorMessage = error.errorString
            print("GetNotificationsViewController - Update error: \(errorMessage)")

            // Dismiss modals FIRST, then show alert
            dismissStepUpModal()
            dismissActionModal()

            // Show alert after a short delay (let modals dismiss first)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                self.showAlert(title: "Update Failed", message: errorMessage) {
                    // Refresh notifications after error
                    self.loadNotifications()
                }
            }
            return
        }

        // Check response status
        let responseStatus = status.status
        let statusCode = responseStatus.statusCode.rawValue

        if statusCode == 0 || statusCode == 100 {  // RESP_STATUS_SUCCESS
            print("GetNotificationsViewController - Update successful")
            // Success - dismiss modals and show success alert
            dismissStepUpModal()
            dismissActionModal()

            // Refresh notifications
            loadNotifications()

            // Show success alert after a short delay (let modals dismiss first)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                self.showAlert(
                    title: "Success",
                    message: responseStatus.message ?? "Action completed successfully"
                )
            }

        } else if statusCode == 110 || statusCode == 153 {
            // STEP-UP AUTH: Critical errors (110=password expired, 153=attempts exhausted) - show alert BEFORE SDK logout
            print("GetNotificationsViewController - Critical error: \(statusCode)")
            let statusMessage = responseStatus.message

            // Dismiss modals FIRST
            dismissStepUpModal()
            dismissActionModal()

            // Show alert BEFORE SDK triggers logout
            // Show alert after a short delay (let modals dismiss first)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                self.showAlert(
                    title: "Authentication Failed",
                    message: statusMessage ?? "Authentication failed"
                ) {
                    print("GetNotificationsViewController - Waiting for SDK to trigger logout flow")
                    // SDK will automatically trigger onUserLoggedOff event
                    // SDKEventProvider will handle navigation to home
                }
            }
        } else {
            let statusMessage = responseStatus.message ?? "Update failed"
            print("GetNotificationsViewController - Update status error: \(statusMessage)")

            // Dismiss modals FIRST, then show alert
            dismissStepUpModal()
            dismissActionModal()

            // Show alert after a short delay (let modals dismiss first)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                self.showAlert(title: "Update Failed", message: statusMessage) {
                    // Refresh notifications after alert
                    self.loadNotifications()
                }
            }
        }
    }

    // MARK: - Step-Up Authentication

    /// Handle getPassword event with callback preservation for challengeMode 3
    /// Implements the screen-level handler pattern from RN
    private func handleGetPasswordStepUp(
        userID: String,
        challengeMode: RDNAChallengeOpMode,
        attemptsLeft: Int,
        response: RDNAChallengeResponse,
        error: RDNAError
    ) {
        print("GetNotificationsViewController - getPassword called, mode: \(challengeMode.rawValue)")

        // Only handle challengeMode 3 (RDNA_OP_AUTHORIZE_NOTIFICATION) - step-up auth
        if challengeMode.rawValue != 3 {
            // For other challenge modes, call the original handler
            originalGetPasswordHandler?(userID, challengeMode, attemptsLeft, response, error)
            return
        }

        // STEP-UP AUTH: challengeMode = 3
        print("GetNotificationsViewController - Step-up auth required, attempts left: \(attemptsLeft)")

        // Update step-up state
        stepUpAttemptsLeft = attemptsLeft
        stepUpSubmitting = false

        // Check for errors
        let statusCode = response.status.statusCode
        let statusMessage = response.status.statusMessage

        if statusCode != 100 {  // RESP_STATUS_SUCCESS
            stepUpErrorMessage = !statusMessage.isEmpty ? statusMessage : "Authentication failed. Please try again."
            print("GetNotificationsViewController - Step-up auth error: \(stepUpErrorMessage ?? "")")
        } else {
            stepUpErrorMessage = nil
        }

        // Show step-up password modal on top (action modal remains visible behind)
        // Wait briefly for action modal animation to complete
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            guard let self = self else { return }

            if !self.showStepUpAuth {
                self.showStepUpAuth = true
                self.showStepUpModal()
            } else {
                // Modal already showing, just update its state
                self.updateStepUpModalState()
            }
        }
    }

    /// Show step-up password modal
    private func showStepUpModal() {
        print("GetNotificationsViewController - showStepUpModal called")

        guard let notification = selectedNotification else {
            print("GetNotificationsViewController - No selected notification for step-up auth")
            return
        }

        print("GetNotificationsViewController - Selected notification: \(notification.subject)")

        // Load StepUpPasswordViewController from Storyboard
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        print("GetNotificationsViewController - Instantiating StepUpPasswordViewController from Storyboard")

        guard let modal = storyboard.instantiateViewController(withIdentifier: "StepUpPasswordViewController") as? StepUpPasswordViewController else {
            print("GetNotificationsViewController - ❌ Failed to load StepUpPasswordViewController from Storyboard")
            return
        }

        print("GetNotificationsViewController - ✅ StepUpPasswordViewController instantiated successfully")

        modal.notificationTitle = notification.subject
        modal.attemptsLeft = stepUpAttemptsLeft
        modal.errorMessage = stepUpErrorMessage

        print("GetNotificationsViewController - Setting isSubmitting to: \(stepUpSubmitting)")
        modal.isSubmitting = stepUpSubmitting

        // Handle password submission
        modal.onSubmitPassword = { [weak self] password in
            self?.handleStepUpPasswordSubmit(password: password)
        }

        // Handle cancellation
        modal.onCancel = { [weak self] in
            self?.handleStepUpCancel()
        }

        // Present modal
        modal.modalPresentationStyle = .overFullScreen
        modal.modalTransitionStyle = .crossDissolve

        stepUpModal = modal

        // Present from the top-most view controller in the hierarchy
        // If action modal is presented, present from it; otherwise present from self
        var topVC: UIViewController = self
        while let presented = topVC.presentedViewController {
            topVC = presented
        }

        print("GetNotificationsViewController - Presenting step-up modal from: \(type(of: topVC))")
        topVC.present(modal, animated: false) // Animation handled by modal's viewDidAppear
        print("GetNotificationsViewController - Step-up modal presented")
    }

    /// Update step-up modal state
    private func updateStepUpModalState() {
        stepUpModal?.updateState(
            attemptsLeft: stepUpAttemptsLeft,
            errorMessage: stepUpErrorMessage,
            isSubmitting: stepUpSubmitting
        )
    }

    /// Handle password submission from step-up modal
    private func handleStepUpPasswordSubmit(password: String) {
        print("GetNotificationsViewController - Submitting step-up password")

        stepUpSubmitting = true
        updateStepUpModalState()

        // Call setPassword with challengeMode 3 (RDNA_OP_AUTHORIZE_NOTIFICATION)
        let error = RDNAService.shared.setPassword(password, challengeMode: RDNAChallengeOpMode(rawValue: 3)!)

        if error.longErrorCode != 0 {
            print("GetNotificationsViewController - setPassword error: \(error.errorString)")
            stepUpSubmitting = false
            stepUpErrorMessage = error.errorString
            updateStepUpModalState()
        }
        // Success will trigger getPassword again (if wrong) or onUpdateNotification (if correct)
    }

    /// Handle step-up modal cancellation
    private func handleStepUpCancel() {
        print("GetNotificationsViewController - Step-up auth cancelled")

        // Reset action modal loading state so user can try again
        actionLoading = false
        actionModal?.isActionLoading = false

        dismissStepUpModal()
    }

    /// Dismiss step-up modal
    private func dismissStepUpModal() {
        guard showStepUpAuth, let modal = stepUpModal else { return }

        showStepUpAuth = false
        stepUpErrorMessage = nil

        modal.dismiss()
        stepUpModal = nil
    }

    // MARK: - UI State Management

    private func updateUIState() {
        loadingContainer.isHidden = !isLoading
        errorContainer.isHidden = errorMessage == nil
        emptyContainer.isHidden = !notifications.isEmpty || isLoading || errorMessage != nil
        tableView.isHidden = notifications.isEmpty || isLoading || errorMessage != nil

        if isLoading {
            loadingIndicator.startAnimating()
        } else {
            loadingIndicator.stopAnimating()
        }

        if let error = errorMessage {
            errorLabel.text = error
        }
    }

    // MARK: - Actions

    @IBAction func menuButtonTapped(_ sender: UIButton) {
        // Present side menu
        print("GetNotificationsViewController - Menu button tapped")
        MenuViewController.presentMenu(from: self)
    }

    @IBAction func refreshButtonTapped(_ sender: UIButton) {
        loadNotifications()
    }

    @IBAction func retryButtonTapped(_ sender: UIButton) {
        loadNotifications()
    }

    @IBAction func emptyRefreshButtonTapped(_ sender: UIButton) {
        loadNotifications()
    }

    // MARK: - Modal Management

    private func showActionModal(for notification: NotificationItem) {
        selectedNotification = notification

        // Load custom modal from Storyboard (matches RN design)
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let modal = storyboard.instantiateViewController(withIdentifier: "NotificationActionModalViewController") as? NotificationActionModalViewController else {
            print("GetNotificationsViewController - Failed to load NotificationActionModalViewController from Storyboard")
            return
        }

        modal.notification = notification
        modal.isActionLoading = actionLoading

        // Handle action selection
        modal.onActionSelected = { [weak self] action in
            self?.handleActionPress(action: action, notification: notification)
        }

        // Present with custom animation
        modal.modalPresentationStyle = .overFullScreen
        modal.modalTransitionStyle = .crossDissolve

        actionModal = modal
        present(modal, animated: true)
    }

    private func dismissActionModal() {
        actionModal?.dismiss()
        actionModal = nil
    }

    private func handleActionPress(action: NotificationItem.NotificationAction, notification: NotificationItem) {
        if actionLoading { return }

        actionLoading = true
        actionModal?.isActionLoading = true // Update modal UI
        print("GetNotificationsViewController - Action pressed: \(action.action) for notification: \(notification.notificationUUID)")

        let error = RDNAService.shared.updateNotification(notification.notificationUUID, response: action.action)

        if error.longErrorCode != 0 {
            actionLoading = false
            actionModal?.isActionLoading = false // Reset modal UI
            showAlert(title: "Update Failed", message: error.errorString)
        }
        // Success will be handled by handleUpdateNotificationReceived
    }

    // MARK: - Helper Methods

    private func formatTimestamp(_ epochTime: TimeInterval) -> String {
        // SDK provides epoch time in milliseconds (13 digits)
        // Convert to seconds by dividing by 1000
        // Detect milliseconds: if value > 10 billion, it's in milliseconds
        let timeInSeconds = epochTime > 10000000000 ? epochTime / 1000.0 : epochTime

        let date = Date(timeIntervalSince1970: timeInSeconds)
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale.current
        return formatter.string(from: date)
    }

    private func showAlert(title: String, message: String, completion: (() -> Void)? = nil) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            completion?()
        })
        present(alert, animated: true)
    }
}

// MARK: - UITableViewDataSource

extension GetNotificationsViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return notifications.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "NotificationCell", for: indexPath) as! NotificationCell
        let notification = notifications[indexPath.row]
        cell.configure(with: notification)
        return cell
    }
}

// MARK: - UITableViewDelegate

extension GetNotificationsViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let notification = notifications[indexPath.row]
        showActionModal(for: notification)
    }
}

// MARK: - Notification Table View Cell

class NotificationCell: UITableViewCell {

    // MARK: - IBOutlets (connected from Storyboard)

    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var timeLabel: UILabel!
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var categoryLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var expiryLabel: UILabel!

    func configure(with notification: NotificationItem) {
        titleLabel.text = notification.subject
        timeLabel.text = notification.createTimestamp
        messageLabel.text = notification.message
        categoryLabel.text = "\(notification.actions.count) action\(notification.actions.count != 1 ? "s" : "") available"
        statusLabel.text = notification.actionPerformed ?? "Pending"

        if let expiry = notification.expiryTimestamp {
            expiryLabel.text = "Expires: \(expiry)"
            expiryLabel.isHidden = false
        } else {
            expiryLabel.isHidden = true
        }
    }
}
