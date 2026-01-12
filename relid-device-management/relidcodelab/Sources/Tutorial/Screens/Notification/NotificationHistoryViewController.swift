//
//  NotificationHistoryViewController.swift
//  relidcodelab
//
//  Transformed from: relid-notification-history/src/tutorial/screens/notification/NotificationHistoryScreen.tsx
//  Purpose: Display notification history with pull-to-refresh, item details, and status tracking
//  Architecture: Simple ViewController with UITableView, no MVVM
//
//  Features:
//  - Auto-load notification history on screen mount
//  - Pull-to-refresh using UIRefreshControl
//  - List view with UITableView showing: subject, message (2 lines), status badge, action, timestamp
//  - Tap item to show detail modal (UIAlertController)
//  - Empty state view with retry button
//  - Loading state with activity indicator
//  - Helper methods: formatTimestamp (epoch ms), convertUTCToLocal (epoch ms), getStatusColor, getActionColor
//  - Uses epoch time in milliseconds (TimeInterval) from SDK, converts to seconds for Date
//

import UIKit
import RELID

/// Notification History Item Model (matches RN NotificationHistoryItem interface)
struct NotificationHistoryItem {
    let notificationUUID: String
    let status: String
    let actionPerformed: String
    let body: [NotificationBody]
    let createEpoch: TimeInterval  // Epoch time in milliseconds
    let updateEpoch: TimeInterval  // Epoch time in milliseconds
    let expiryEpoch: TimeInterval  // Epoch time in milliseconds
    let signingStatus: String?
    let actions: [NotificationAction]

    struct NotificationBody {
        let language: String
        let subject: String
        let message: String
        let label: [String: String]
    }

    struct NotificationAction {
        let label: String
        let action: String
        let authLevel: String
    }
}

/// Notification History View Controller
/// Displays notification history with filtering, pull-to-refresh, and detail views
class NotificationHistoryViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var menuButton: UIButton!
    @IBOutlet weak var headerTitle: UILabel!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var loadingContainer: UIView!
    @IBOutlet weak var loadingIndicator: UIActivityIndicatorView!
    @IBOutlet weak var loadingLabel: UILabel!
    @IBOutlet weak var emptyContainer: UIView!
    @IBOutlet weak var emptyIconLabel: UILabel!
    @IBOutlet weak var emptyTitleLabel: UILabel!
    @IBOutlet weak var emptyMessageLabel: UILabel!
    @IBOutlet weak var retryButton: UIButton!

    // MARK: - Properties

    private var historyItems: [NotificationHistoryItem] = []
    private var isLoading = false
    private var refreshControl: UIRefreshControl!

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
        setupRefreshControl()
        MenuViewController.setupSideMenu(for: self)
        setupEventHandlers()

        // Auto-load notification history on screen mount (like RN useEffect)
        loadNotificationHistory()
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
        headerTitle.text = "Notification History"
        headerTitle.font = UIFont.boldSystemFont(ofSize: 18)
        headerTitle.textColor = UIColor(hex: "#2c3e50")

        // Menu button
        menuButton.layer.cornerRadius = 22
        menuButton.backgroundColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0.05)
        menuButton.setTitle("☰", for: .normal)
        menuButton.setTitleColor(UIColor(hex: "#2c3e50"), for: .normal)
        menuButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 20)

        // Loading UI
        loadingLabel.text = "Loading notification history..."
        loadingLabel.font = UIFont.systemFont(ofSize: 16)
        loadingLabel.textColor = UIColor(hex: "#666666")

        // Empty state UI
        emptyIconLabel.text = "📜"
        emptyIconLabel.font = UIFont.systemFont(ofSize: 64)

        emptyTitleLabel.text = "No notification history found"
        emptyTitleLabel.font = UIFont.boldSystemFont(ofSize: 16)
        emptyTitleLabel.textColor = UIColor(hex: "#666666")
        emptyTitleLabel.textAlignment = .center
        emptyTitleLabel.numberOfLines = 0

        emptyMessageLabel.text = ""
        emptyMessageLabel.font = UIFont.systemFont(ofSize: 14)
        emptyMessageLabel.textColor = UIColor(hex: "#999999")
        emptyMessageLabel.textAlignment = .center
        emptyMessageLabel.numberOfLines = 0

        retryButton.setTitle("Retry", for: .normal)
        retryButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        retryButton.layer.cornerRadius = 6
        retryButton.backgroundColor = UIColor(hex: "#007AFF")
        retryButton.setTitleColor(.white, for: .normal)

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

    private func setupRefreshControl() {
        refreshControl = UIRefreshControl()
        refreshControl.tintColor = UIColor(hex: "#007AFF")
        refreshControl.attributedTitle = NSAttributedString(
            string: "Pull to refresh",
            attributes: [.foregroundColor: UIColor(hex: "#007AFF")]
        )
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        tableView.refreshControl = refreshControl
    }

    private func setupEventHandlers() {
        // Setup SDK event handlers (like RN useEffect)
        RDNADelegateManager.shared.onGetNotificationsHistory = { [weak self] status in
            self?.handleNotificationHistoryResponse(status: status)
        }
    }

    private func cleanupEventHandlers() {
        // Cleanup SDK event handlers (like RN useEffect cleanup)
        RDNADelegateManager.shared.onGetNotificationsHistory = nil
    }

    // MARK: - Data Loading

    /// Load notification history from SDK (RN loadNotificationHistory equivalent)
    private func loadNotificationHistory() {
        if isLoading { return }

        isLoading = true
        updateUIState()

        print("NotificationHistoryViewController - Loading notification history")

        // Call getNotificationHistory API with parameters similar to RN implementation
        let error = RDNAService.shared.getNotificationHistory(
            recordCount: 10,
            startIndex: 1,
            enterpriseID: "",
            startDate: "",
            endDate: "",
            notificationStatus: "",
            actionPerformed: "",
            keywordSearch: "",
            deviceID: ""
        )

        if error.longErrorCode != 0 {
            print("NotificationHistoryViewController - Error loading notification history: \(error.errorString)")
            isLoading = false
            updateUIState()
            showAlert(
                title: "Error",
                message: error.errorString
            )
        }
        // Success will be handled by handleNotificationHistoryResponse
    }

    /// Handle notification history response from onGetNotificationsHistory event
    private func handleNotificationHistoryResponse(status: RDNAStatusGetNotificationHistory) {
        print("NotificationHistoryViewController - Received notification history response")
        isLoading = false
        refreshControl.endRefreshing()

        // Check for SDK errors
        if status.error.longErrorCode != 0 {
            let errorMsg = status.error.errorString
            print("NotificationHistoryViewController - API error: \(errorMsg)")
            showAlert(title: "Error", message: errorMsg)
            historyItems = []
            updateUIState()
            return
        }

        // Parse notification history
        let history = status.notificationHistory
        if !history.isEmpty {
            print("NotificationHistoryViewController - Loaded \(history.count) history items")

            // Map SDK objects to our model
            historyItems = history.map { item in
                // Parse body array
                let bodyArray = item.notfBody.compactMap { body -> NotificationHistoryItem.NotificationBody? in
                    guard let body = body as? RDNANotfHistBody else { return nil }
                    return NotificationHistoryItem.NotificationBody(
                        language: body.language ?? "en",
                        subject: body.subject ?? "No Subject",
                        message: body.notificationMessage ?? "No message available",
                        label: [:]
                    )
                }

                // History items don't have expected responses - actions are already performed
                // The actionPerformed field contains what action was taken
                let actionsArray: [NotificationHistoryItem.NotificationAction] = []

                return NotificationHistoryItem(
                    notificationUUID: item.notificationID ?? "",
                    status: item.status ?? "UNKNOWN",
                    actionPerformed: item.actionPerformed ?? "NONE",
                    body: bodyArray,
                    createEpoch: item.createdEpochTime,
                    updateEpoch: item.updatedEpochTime,
                    expiryEpoch: item.expiredEpochTime,
                    signingStatus: item.signingStatus ?? "UNKNOWN",
                    actions: actionsArray
                )
            }

            // Sort by update timestamp (most recent first) - like RN implementation
            historyItems.sort { (a, b) in
                let aTime = a.updateEpoch > 0 ? a.updateEpoch : a.createEpoch
                let bTime = b.updateEpoch > 0 ? b.updateEpoch : b.createEpoch
                return aTime > bTime
            }

            print("NotificationHistoryViewController - Parsed \(historyItems.count) history items")
        } else {
            historyItems = []
            print("NotificationHistoryViewController - No notification history available")
        }

        updateUIState()
        tableView.reloadData()
    }

    // MARK: - UI State Management

    private func updateUIState() {
        loadingContainer.isHidden = !isLoading
        emptyContainer.isHidden = !historyItems.isEmpty || isLoading
        tableView.isHidden = historyItems.isEmpty || isLoading

        if isLoading {
            loadingIndicator.startAnimating()
        } else {
            loadingIndicator.stopAnimating()
        }
    }

    // MARK: - Actions

    @IBAction func menuButtonTapped(_ sender: UIButton) {
        // Present side menu
        print("NotificationHistoryViewController - Menu button tapped")
        MenuViewController.presentMenu(from: self)
    }

    @IBAction func retryButtonTapped(_ sender: UIButton) {
        loadNotificationHistory()
    }

    @objc private func handleRefresh() {
        print("NotificationHistoryViewController - Pull to refresh triggered")
        loadNotificationHistory()
    }

    // MARK: - Detail Modal

    /// Show detail modal for notification history item (matches RN Modal pattern)
    /// Transformed from: NotificationHistoryScreen.tsx handleItemPress()
    private func showDetailModal(for item: NotificationHistoryItem) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let modalVC = storyboard.instantiateViewController(withIdentifier: "DetailModalViewController") as? DetailModalViewController else {
            return
        }

        modalVC.item = item
        modalVC.historyViewController = self
        modalVC.modalPresentationStyle = .overFullScreen
        modalVC.modalTransitionStyle = .crossDissolve

        present(modalVC, animated: true)
    }

    // MARK: - Helper Methods

    /// Format epoch timestamp to user-friendly format (RN formatTimestamp equivalent)
    /// Returns "Today", "Yesterday", "X days ago", or formatted date
    /// - Parameter epochTime: Epoch time in milliseconds (SDK format)
    fileprivate func formatTimestamp(_ epochTime: TimeInterval) -> String {
        guard epochTime > 0 else { return "Not available" }

        // Convert epoch time from milliseconds to seconds, then to Date
        let date = Date(timeIntervalSince1970: epochTime / 1000.0)

        let now = Date()
        let diffSeconds = now.timeIntervalSince(date)
        let diffDays = Int(diffSeconds / (24 * 60 * 60))

        if diffDays == 0 {
            return "Today"
        } else if diffDays == 1 {
            return "Yesterday"
        } else if diffDays <= 7 {
            return "\(diffDays) days ago"
        } else {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .none
            return formatter.string(from: date)
        }
    }

    /// Convert epoch timestamp to local time string (RN convertUTCToLocal equivalent)
    /// - Parameter epochTime: Epoch time in milliseconds (SDK format)
    fileprivate func convertUTCToLocal(_ epochTime: TimeInterval) -> String {
        guard epochTime > 0 else { return "Not available" }

        // Convert epoch time from milliseconds to seconds, then to Date
        let date = Date(timeIntervalSince1970: epochTime / 1000.0)

        // Format to local time string
        let localFormatter = DateFormatter()
        localFormatter.dateStyle = .medium
        localFormatter.timeStyle = .short
        localFormatter.timeZone = TimeZone.current
        let localTime = localFormatter.string(from: date)

        return localTime
    }

    /// Get color for status (RN getStatusColor equivalent)
    fileprivate func getStatusColor(_ status: String) -> UIColor {
        switch status.uppercased() {
        case "UPDATED", "ACCEPTED":
            return UIColor(hex: "#4CAF50") ?? .systemGreen
        case "REJECTED", "DISCARDED":
            return UIColor(hex: "#F44336") ?? .systemRed
        case "EXPIRED":
            return UIColor(hex: "#FF9800") ?? .systemOrange
        case "DISMISSED":
            return UIColor(hex: "#9E9E9E") ?? .systemGray
        default:
            return UIColor(hex: "#2196F3") ?? .systemBlue
        }
    }

    /// Get color for action performed (RN getActionColor equivalent)
    fileprivate func getActionColor(_ action: String) -> UIColor {
        if action == "NONE" {
            return UIColor(hex: "#9E9E9E") ?? .systemGray
        }

        let lowercaseAction = action.lowercased()
        if lowercaseAction.contains("accept") || lowercaseAction.contains("approve") {
            return UIColor(hex: "#4CAF50") ?? .systemGreen
        }
        if lowercaseAction.contains("reject") || lowercaseAction.contains("deny") {
            return UIColor(hex: "#F44336") ?? .systemRed
        }

        return UIColor(hex: "#2196F3") ?? .systemBlue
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

extension NotificationHistoryViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return historyItems.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "NotificationHistoryCell", for: indexPath) as! NotificationHistoryCell
        let item = historyItems[indexPath.row]
        cell.configure(with: item, viewController: self)
        return cell
    }
}

// MARK: - UITableViewDelegate

extension NotificationHistoryViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let item = historyItems[indexPath.row]
        showDetailModal(for: item)
    }
}

// MARK: - Notification History Table View Cell

class NotificationHistoryCell: UITableViewCell {

    // MARK: - IBOutlets (connected from Storyboard)

    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var subjectLabel: UILabel!
    @IBOutlet weak var timeLabel: UILabel!
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var statusBadge: UILabel!
    @IBOutlet weak var actionLabel: UILabel!
    @IBOutlet weak var actionValueLabel: UILabel!

    // Reference to parent view controller for helper methods
    private weak var viewController: NotificationHistoryViewController?

    func configure(with item: NotificationHistoryItem, viewController: NotificationHistoryViewController) {
        self.viewController = viewController

        // Get first body entry
        let body = item.body.first
        let subject = body?.subject ?? "No Subject"
        let message = body?.message ?? "No message available"

        // Subject (1 line, truncated)
        subjectLabel.text = subject
        subjectLabel.font = UIFont.boldSystemFont(ofSize: 16)
        subjectLabel.textColor = UIColor(hex: "#333333")
        subjectLabel.numberOfLines = 1

        // Timestamp (use update epoch time, or create epoch time as fallback)
        let epochTime = item.updateEpoch > 0 ? item.updateEpoch : item.createEpoch
        timeLabel.text = viewController.formatTimestamp(epochTime)
        timeLabel.font = UIFont.systemFont(ofSize: 12)
        timeLabel.textColor = UIColor(hex: "#666666")

        // Message (2 lines, truncated, replace \n with space)
        let cleanMessage = message.replacingOccurrences(of: "\\n", with: " ")
        messageLabel.text = cleanMessage
        messageLabel.font = UIFont.systemFont(ofSize: 14)
        messageLabel.textColor = UIColor(hex: "#555555")
        messageLabel.numberOfLines = 2

        // Status badge
        statusBadge.text = item.status
        statusBadge.font = UIFont.boldSystemFont(ofSize: 12)
        statusBadge.textColor = .white
        statusBadge.backgroundColor = viewController.getStatusColor(item.status)
        statusBadge.layer.cornerRadius = 4
        statusBadge.layer.masksToBounds = true
        statusBadge.textAlignment = .center

        // Action label
        actionLabel.text = "Action: "
        actionLabel.font = UIFont.systemFont(ofSize: 14)
        actionLabel.textColor = UIColor(hex: "#666666")

        // Action value
        actionValueLabel.text = item.actionPerformed.isEmpty ? "NONE" : item.actionPerformed
        actionValueLabel.font = UIFont.boldSystemFont(ofSize: 14)
        actionValueLabel.textColor = viewController.getActionColor(item.actionPerformed)

        // Container styling (matches RN styles)
        containerView.backgroundColor = .white
        containerView.layer.cornerRadius = 8
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOffset = CGSize(width: 0, height: 1)
        containerView.layer.shadowOpacity = 0.1
        containerView.layer.shadowRadius = 2

        // Cell background
        backgroundColor = .clear
        selectionStyle = .none
    }
}

// MARK: - DetailModalViewController

/// Modal view controller for displaying notification details (matches RN Modal design)
/// Transformed from: NotificationHistoryScreen.tsx renderDetailModal()
class DetailModalViewController: UIViewController {

    // MARK: - IBOutlets
    @IBOutlet weak var overlayView: UIView!
    @IBOutlet weak var contentView: UIView!
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var stackView: UIStackView!
    @IBOutlet weak var subjectLabel: UILabel!
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var statusValueLabel: UILabel!
    @IBOutlet weak var actionLabel: UILabel!
    @IBOutlet weak var actionValueLabel: UILabel!
    @IBOutlet weak var createdLabel: UILabel!
    @IBOutlet weak var createdValueLabel: UILabel!
    @IBOutlet weak var updatedLabel: UILabel!
    @IBOutlet weak var updatedValueLabel: UILabel!
    @IBOutlet weak var expiryLabel: UILabel!
    @IBOutlet weak var expiryValueLabel: UILabel!
    @IBOutlet weak var signingStatusLabel: UILabel!
    @IBOutlet weak var signingStatusValueLabel: UILabel!
    @IBOutlet weak var signingStatusRow: UIStackView!

    // MARK: - Properties
    var item: NotificationHistoryItem!
    var historyViewController: NotificationHistoryViewController!

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        populateContent()

        // Apply corner radius to content view
        contentView.layer.cornerRadius = 10
    }

    // MARK: - Setup
    private func populateContent() {
        let body = item.body.first
        let subject = body?.subject ?? "No Subject"
        let message = body?.message ?? "No message available"

        // Populate labels
        subjectLabel.text = subject
        messageLabel.text = message.replacingOccurrences(of: "\\n", with: "\n")

        // Status row
        statusValueLabel.text = item.status
        statusValueLabel.textColor = historyViewController.getStatusColor(item.status)

        // Action row
        actionValueLabel.text = item.actionPerformed.isEmpty ? "NONE" : item.actionPerformed
        actionValueLabel.textColor = historyViewController.getActionColor(item.actionPerformed)

        // Created row
        createdValueLabel.text = historyViewController.convertUTCToLocal(item.createEpoch)

        // Updated row
        updatedValueLabel.text = historyViewController.convertUTCToLocal(item.updateEpoch)

        // Expiry row
        expiryValueLabel.text = historyViewController.convertUTCToLocal(item.expiryEpoch)

        // Signing status row (hide if empty)
        if let signingStatus = item.signingStatus, !signingStatus.isEmpty {
            signingStatusValueLabel.text = signingStatus
            signingStatusRow.isHidden = false
        } else {
            signingStatusRow.isHidden = true
        }
    }

    // MARK: - Actions
    @IBAction func cancelButtonTapped(_ sender: UIButton) {
        dismiss(animated: true)
    }
}
