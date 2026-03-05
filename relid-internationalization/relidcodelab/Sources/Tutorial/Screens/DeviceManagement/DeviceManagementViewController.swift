//
//  DeviceManagementViewController.swift
//  relidcodelab
//
//  Transformed from: DeviceManagementScreen.tsx
//  Purpose: Display list of registered devices with refresh capability
//  Architecture: Simple UITableViewController with closures
//

import UIKit
import RELID

/// Device Management Screen - Displays list of registered devices
/// Allows user to view all their registered devices and manage them
class DeviceManagementViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var menuButton: UIButton!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var coolingPeriodBannerView: UIView!
    @IBOutlet weak var coolingPeriodMessageLabel: UILabel!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var emptyStateLabel: UILabel!

    // Constraint outlets for collapsing banner
    @IBOutlet weak var coolingPeriodBannerHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var coolingPeriodBannerTopConstraint: NSLayoutConstraint!
    @IBOutlet weak var tableViewTopConstraint: NSLayoutConstraint!

    // Additional constraint to force height to 0 when hidden
    private var bannerCollapseConstraint: NSLayoutConstraint?

    // MARK: - Properties

    var userID: String = ""
    private var devices: [RDNADeviceDetails] = []
    private var isLoading = false {
        didSet {
            updateLoadingState()
        }
    }
    private var coolingPeriodEndTimestamp: TimeInterval = 0
    private var isCoolingPeriodActive = false {
        didSet {
            print("DeviceManagementVC - Cooling period active changed to: \(isCoolingPeriodActive)")
            coolingPeriodBannerView?.isHidden = !isCoolingPeriodActive

            if isCoolingPeriodActive {
                // Show banner - remove collapse constraint, allow content to determine height
                bannerCollapseConstraint?.isActive = false
                coolingPeriodBannerTopConstraint?.constant = 16
                tableViewTopConstraint?.constant = 16
                print("DeviceManagementVC - Banner expanded, content determines height")
            } else {
                // Hide banner - activate collapse constraint to force height = 0
                bannerCollapseConstraint?.isActive = true
                coolingPeriodBannerTopConstraint?.constant = 0
                tableViewTopConstraint?.constant = 0
                print("DeviceManagementVC - Banner collapsed to 0")
            }

            // Force layout update immediately
            view.layoutIfNeeded()
            print("DeviceManagementVC - Layout updated")
        }
    }

    private let refreshControl = UIRefreshControl()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupEventHandlers()
        loadDevices()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // Cleanup: Reset event handler
        RDNADelegateManager.shared.onGetRegistredDeviceDetails = nil
    }

    // MARK: - Setup

    private func setupUI() {
        title = "Device Management"

        // Setup table view
        tableView.delegate = self
        tableView.dataSource = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 120
        tableView.separatorStyle = .none
        tableView.backgroundColor = UIColor(hex: "#f8f9fa")

        // Setup refresh control
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        tableView.refreshControl = refreshControl

        // Setup cooling period banner
        coolingPeriodBannerView.isHidden = true
        coolingPeriodBannerView.backgroundColor = UIColor(hex: "#fff3cd")
        coolingPeriodBannerView.layer.borderColor = UIColor(hex: "#ff9800")?.cgColor
        coolingPeriodBannerView.layer.borderWidth = 1
        coolingPeriodBannerView.layer.cornerRadius = 8

        // Create collapse constraint (height = 0) with high priority to override greaterThanOrEqual
        bannerCollapseConstraint = coolingPeriodBannerView.heightAnchor.constraint(equalToConstant: 0)
        bannerCollapseConstraint?.priority = .required
        bannerCollapseConstraint?.isActive = true  // Initially collapsed

        coolingPeriodBannerTopConstraint.constant = 0
        tableViewTopConstraint.constant = 0

        print("DeviceManagementVC - Initial constraints set to 0 (banner hidden)")

        // Force layout update to apply constraint changes immediately
        view.layoutIfNeeded()
        print("DeviceManagementVC - Initial layout forced")

        coolingPeriodMessageLabel.textColor = UIColor(hex: "#856404")
        coolingPeriodMessageLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        coolingPeriodMessageLabel.numberOfLines = 0

        // Setup activity indicator
        activityIndicator.hidesWhenStopped = true
        activityIndicator.color = UIColor(hex: "#007AFF")

        // Setup empty state
        emptyStateLabel.text = "No devices registered"
        emptyStateLabel.textColor = UIColor(hex: "#7f8c8d")
        emptyStateLabel.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        emptyStateLabel.textAlignment = .center
        emptyStateLabel.isHidden = true

        // Setup menu button
        menuButton.layer.cornerRadius = 22
        menuButton.backgroundColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0.05)
        menuButton.setTitle("☰", for: .normal)
        menuButton.setTitleColor(UIColor(hex: "#2c3e50"), for: .normal)
        menuButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 20)
    }

    private func setupEventHandlers() {
        // Set callback for device list response
        RDNADelegateManager.shared.onGetRegistredDeviceDetails = { [weak self] status in
            self?.handleDeviceDetailsResponse(status)
        }
    }

    private func updateLoadingState() {
        if isLoading {
            activityIndicator.startAnimating()
            tableView.isHidden = true
            emptyStateLabel.isHidden = true
        } else {
            activityIndicator.stopAnimating()
            refreshControl.endRefreshing()
            tableView.isHidden = devices.isEmpty
            emptyStateLabel.isHidden = !devices.isEmpty
        }
    }

    // MARK: - Data Loading

    private func loadDevices() {
        guard !userID.isEmpty else {
            print("DeviceManagementVC - No user ID available")
            return
        }

        isLoading = true

        let error = RDNAService.shared.getRegisteredDeviceDetails(userID: userID)

        if error.longErrorCode != 0 {
            isLoading = false
            showAlert(title: "Error", message: error.errorString)
        }
    }

    private func handleDeviceDetailsResponse(_ status: RDNAStatusGetRegisteredDeviceDetails) {
        isLoading = false

        print("DeviceManagementVC - handleDeviceDetailsResponse called")
        print("  - Error code: \(status.error.longErrorCode)")
        print("  - Status code: \(status.status.statusCode.rawValue)")

        // Check for errors
        if status.error.longErrorCode != 0 {
            showAlert(title: "Error", message: status.error.errorString)
            return
        }

        // Check status code
        let statusCode = status.status.statusCode.rawValue
        switch statusCode {
        case 146:
            // Cooling period active
            print("DeviceManagementVC - Cooling period detected (status 146)")
            isCoolingPeriodActive = true
            coolingPeriodEndTimestamp = status.deviceManagementCoolingPeriodEndTimestamp
            updateCoolingPeriodMessage()

        case 0, 100:
            // Success case
            print("DeviceManagementVC - Success case (status \(statusCode)), no cooling period")
            isCoolingPeriodActive = false

        default:
            // Error case
            print("DeviceManagementVC - Unexpected status code: \(statusCode)")
            showAlert(title: "Status", message: status.status.message)
        }

        // Update device list
        devices = status.devices
        tableView.reloadData()
        updateLoadingState()

        print("DeviceManagementVC - Loaded \(devices.count) devices")
    }

    private func updateCoolingPeriodMessage() {
        if isCoolingPeriodActive && coolingPeriodEndTimestamp > 0 {
            let endDate = Date(timeIntervalSince1970: coolingPeriodEndTimestamp / 1000)
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .short

            coolingPeriodMessageLabel.text = "⚠️ Device management is in cooling period until \(formatter.string(from: endDate)). You cannot rename or delete devices during this time."
        }
    }

    // MARK: - Actions

    @IBAction func menuButtonTapped(_ sender: UIButton) {
        // Open drawer/menu
        print("DeviceManagementViewController - Menu button tapped")
        MenuViewController.presentMenu(from: self)
    }

    @objc private func handleRefresh() {
        loadDevices()
    }

    // MARK: - Navigation

    func navigateToDeviceDetail(device: RDNADeviceDetails) {
        AppCoordinator.shared.showDeviceDetail(
            device: device,
            userID: userID,
            isCoolingPeriodActive: isCoolingPeriodActive,
            coolingPeriodEndTimestamp: coolingPeriodEndTimestamp,
            from: self
        )
    }

    // MARK: - Helper Methods

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UITableViewDelegate & DataSource

extension DeviceManagementViewController: UITableViewDelegate, UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return devices.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "DeviceCell", for: indexPath) as! DeviceTableViewCell

        let device = devices[indexPath.row]
        cell.configure(with: device)

        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        let device = devices[indexPath.row]
        navigateToDeviceDetail(device: device)
    }
}

// MARK: - Device Table View Cell

class DeviceTableViewCell: UITableViewCell {

    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var currentDeviceBadge: UIView!
    @IBOutlet weak var currentDeviceLabelBadge: UILabel!
    @IBOutlet weak var deviceNameLabel: UILabel!
    @IBOutlet weak var statusDotView: UIView!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var lastAccessedLabel: UILabel!
    @IBOutlet weak var createdLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
    }

    private func setupUI() {
        selectionStyle = .none
        backgroundColor = .clear

        // Container view
        containerView.backgroundColor = .white
        containerView.layer.cornerRadius = 12
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOpacity = 0.05
        containerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        containerView.layer.shadowRadius = 4

        // Current device badge
        currentDeviceBadge.backgroundColor = UIColor(hex: "#4CAF50")
        currentDeviceBadge.layer.cornerRadius = 4
        currentDeviceBadge.isHidden = true

        currentDeviceLabelBadge.text = "Current Device"
        currentDeviceLabelBadge.textColor = .white
        currentDeviceLabelBadge.font = UIFont.systemFont(ofSize: 11, weight: .bold)

        // Device name
        deviceNameLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        deviceNameLabel.textColor = UIColor(hex: "#2c3e50")

        // Status dot
        statusDotView.layer.cornerRadius = 4
        statusDotView.backgroundColor = UIColor(hex: "#4CAF50")

        // Status label
        statusLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        statusLabel.textColor = UIColor(hex: "#4CAF50")

        // Detail labels
        lastAccessedLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        lastAccessedLabel.textColor = UIColor(hex: "#7f8c8d")

        createdLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        createdLabel.textColor = UIColor(hex: "#7f8c8d")
    }

    func configure(with device: RDNADeviceDetails) {
        deviceNameLabel.text = device.deviceName

        // Current device badge
        currentDeviceBadge.isHidden = !device.currentDevice
        currentDeviceLabelBadge.isHidden = !device.currentDevice

        // Status
        let isActive = device.deviceStatus.lowercased() == "active"
        statusDotView.backgroundColor = isActive ? UIColor(hex: "#4CAF50") : UIColor(hex: "#f44336")
        statusLabel.text = device.deviceStatus
        statusLabel.textColor = isActive ? UIColor(hex: "#4CAF50") : UIColor(hex: "#f44336")

        // Last accessed
        if device.lastAccessEpochTime > 0 {
            let date = Date(timeIntervalSince1970: device.lastAccessEpochTime / 1000)
            lastAccessedLabel.text = "Last accessed: \(formatDate(date))"
        } else {
            lastAccessedLabel.text = "Last accessed: Never"
        }

        // Created
        if device.deviceRegistrationEpochTime > 0 {
            let date = Date(timeIntervalSince1970: device.deviceRegistrationEpochTime / 1000)
            createdLabel.text = "Created: \(formatDate(date))"
        } else {
            createdLabel.text = "Created: Unknown"
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
