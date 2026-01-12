//
//  DeviceDetailViewController.swift
//  relidcodelab
//
//  Transformed from: DeviceDetailScreen.tsx
//  Purpose: Display device details with rename/delete actions
//  Architecture: Simple UIViewController with closures
//

import UIKit
import RELID

/// Device Detail Screen - Shows detailed information about a device
/// Allows user to rename or delete the device (if not current device)
class DeviceDetailViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var currentDeviceBanner: UIView!
    @IBOutlet weak var currentDeviceBannerLabel: UILabel!

    // Device Info Card
    @IBOutlet weak var deviceNameLabel: UILabel!
    @IBOutlet weak var statusDotView: UIView!
    @IBOutlet weak var statusLabel: UILabel!

    // Details Card
    @IBOutlet weak var deviceUUIDLabel: UILabel!
    @IBOutlet weak var appUUIDLabel: UILabel!
    @IBOutlet weak var deviceBindLabel: UILabel!

    // Access Info Card
    @IBOutlet weak var lastAccessedLabel: UILabel!
    @IBOutlet weak var createdLabel: UILabel!

    // Cooling Period Warning Card
    @IBOutlet weak var coolingPeriodWarningView: UIView!
    @IBOutlet weak var coolingPeriodMessageLabel: UILabel!

    // Action Buttons
    @IBOutlet weak var renameButton: UIButton!
    @IBOutlet weak var deleteButton: UIButton!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!

    // MARK: - Properties

    var device: RDNADeviceDetails!
    var userID: String = ""
    var isCoolingPeriodActive = false
    var coolingPeriodEndTimestamp: TimeInterval = 0

    private var isProcessing = false {
        didSet {
            updateProcessingState()
        }
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        displayDeviceDetails()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupEventHandlers()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // Cleanup: Reset event handler
        RDNADelegateManager.shared.onUpdateDeviceDetails = nil
    }

    // MARK: - Setup

    private func setupUI() {
        title = "Device Details"
        view.backgroundColor = UIColor(hex: "#f8f9fa")

        // Current device banner
        currentDeviceBanner.isHidden = true
        currentDeviceBanner.backgroundColor = UIColor(hex: "#e8f5e9")
        currentDeviceBanner.layer.borderColor = UIColor(hex: "#4CAF50")?.cgColor
        currentDeviceBanner.layer.borderWidth = 1
        currentDeviceBanner.layer.cornerRadius = 8

        currentDeviceBannerLabel.textColor = UIColor(hex: "#2e7d32")
        currentDeviceBannerLabel.font = UIFont.systemFont(ofSize: 14, weight: .bold)
        currentDeviceBannerLabel.text = "ℹ️ This is your current device"

        // Device name
        deviceNameLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        deviceNameLabel.textColor = UIColor(hex: "#2c3e50")

        // Status
        statusDotView.layer.cornerRadius = 5
        statusLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)

        // Detail labels
        let detailFont = UIFont.systemFont(ofSize: 15, weight: .medium)
        let detailColor = UIColor(hex: "#7f8c8d")

        deviceUUIDLabel.font = detailFont
        deviceUUIDLabel.textColor = detailColor
        deviceUUIDLabel.numberOfLines = 0

        appUUIDLabel.font = detailFont
        appUUIDLabel.textColor = detailColor
        appUUIDLabel.numberOfLines = 0

        deviceBindLabel.font = detailFont
        deviceBindLabel.textColor = detailColor

        lastAccessedLabel.font = detailFont
        lastAccessedLabel.textColor = detailColor
        lastAccessedLabel.numberOfLines = 0

        createdLabel.font = detailFont
        createdLabel.textColor = detailColor
        createdLabel.numberOfLines = 0

        // Cooling period warning
        coolingPeriodWarningView.isHidden = !isCoolingPeriodActive
        coolingPeriodWarningView.backgroundColor = UIColor(hex: "#fff3cd")
        coolingPeriodWarningView.layer.borderColor = UIColor(hex: "#ff9800")?.cgColor
        coolingPeriodWarningView.layer.borderWidth = 1
        coolingPeriodWarningView.layer.cornerRadius = 8

        coolingPeriodMessageLabel.textColor = UIColor(hex: "#856404")
        coolingPeriodMessageLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        coolingPeriodMessageLabel.numberOfLines = 0

        // Action buttons
        renameButton.backgroundColor = UIColor(hex: "#007AFF")
        renameButton.setTitleColor(.white, for: .normal)
        renameButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        renameButton.layer.cornerRadius = 8
        renameButton.isEnabled = !isCoolingPeriodActive

        deleteButton.backgroundColor = UIColor(hex: "#f44336")
        deleteButton.setTitleColor(.white, for: .normal)
        deleteButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        deleteButton.layer.cornerRadius = 8
        deleteButton.isEnabled = !isCoolingPeriodActive
        deleteButton.isHidden = device?.currentDevice ?? false

        // Activity indicator
        activityIndicator.hidesWhenStopped = true
        activityIndicator.color = UIColor(hex: "#007AFF")

        // Update button states
        updateButtonStates()
    }

    private func setupEventHandlers() {
        // Set callback for device update response
        RDNADelegateManager.shared.onUpdateDeviceDetails = { [weak self] status in
            self?.handleUpdateDeviceResponse(status)
        }
    }

    private func displayDeviceDetails() {
        guard let device = device else { return }

        // Show current device banner
        currentDeviceBanner.isHidden = !device.currentDevice

        // Device name
        deviceNameLabel.text = device.deviceName

        // Status
        let isActive = device.deviceStatus.lowercased() == "active"
        statusDotView.backgroundColor = isActive ? UIColor(hex: "#4CAF50") : UIColor(hex: "#f44336")
        statusLabel.text = device.deviceStatus
        statusLabel.textColor = isActive ? UIColor(hex: "#4CAF50") : UIColor(hex: "#f44336")

        // Details
        deviceUUIDLabel.text = device.deviceUUID
        appUUIDLabel.text = device.appUUID
        deviceBindLabel.text = device.deviceBinding.rawValue == 0 ? "Permanent" : "Temporary"

        // Access info
        if device.lastAccessEpochTime > 0 {
            let date = Date(timeIntervalSince1970: device.lastAccessEpochTime / 1000)
            lastAccessedLabel.text = "Last accessed: \(formatDate(date))"
        } else {
            lastAccessedLabel.text = "Last accessed: Never"
        }

        if device.deviceRegistrationEpochTime > 0 {
            let date = Date(timeIntervalSince1970: device.deviceRegistrationEpochTime / 1000)
            createdLabel.text = "Created: \(formatDate(date))"
        } else {
            createdLabel.text = "Created: Unknown"
        }

        // Cooling period message
        if isCoolingPeriodActive && coolingPeriodEndTimestamp > 0 {
            let endDate = Date(timeIntervalSince1970: coolingPeriodEndTimestamp / 1000)
            coolingPeriodMessageLabel.text = "⚠️ Device management is in cooling period until \(formatDate(endDate)). You cannot rename or delete devices during this time."
        }
    }

    private func updateButtonStates() {
        let isDisabled = isCoolingPeriodActive || isProcessing

        renameButton.isEnabled = !isDisabled
        renameButton.alpha = isDisabled ? 0.6 : 1.0

        deleteButton.isEnabled = !isDisabled
        deleteButton.alpha = isDisabled ? 0.6 : 1.0
        deleteButton.isHidden = device?.currentDevice ?? false
    }

    private func updateProcessingState() {
        if isProcessing {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }
        updateButtonStates()
    }

    // MARK: - Actions

    @IBAction func backButtonTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }

    @IBAction func renameButtonTapped(_ sender: UIButton) {
        showRenameDialog()
    }

    @IBAction func deleteButtonTapped(_ sender: UIButton) {
        confirmDeleteDevice()
    }

    // MARK: - Device Operations

    private func showRenameDialog() {
        guard let device = device else { return }

        // Instantiate from storyboard to load IBOutlets
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let renameVC = storyboard.instantiateViewController(withIdentifier: "RenameDeviceViewController") as? RenameDeviceViewController else {
            print("DeviceDetailVC - Failed to instantiate RenameDeviceViewController")
            return
        }

        renameVC.currentDeviceName = device.deviceName
        renameVC.onSubmit = { [weak self] newName in
            self?.renameDevice(newName: newName)
        }

        renameVC.modalPresentationStyle = .overFullScreen
        renameVC.modalTransitionStyle = .crossDissolve
        present(renameVC, animated: true)
    }

    private func renameDevice(newName: String) {
        guard let device = device else { return }

        isProcessing = true

        // Update device name and set status to "Update"
        device.deviceName = newName

        let error = RDNAService.shared.updateDeviceDetails(userID: userID, devices: [device])

        if error.longErrorCode != 0 {
            isProcessing = false
            showAlert(title: "Error", message: error.errorString)
        }
    }

    private func confirmDeleteDevice() {
        let alert = UIAlertController(
            title: "Delete Device?",
            message: "Are you sure you want to remove this device from your registered devices? This action cannot be undone.",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            self?.deleteDevice()
        })

        present(alert, animated: true)
    }

    private func deleteDevice() {
        guard let device = device else { return }

        isProcessing = true

        // Mark device for deletion
        device.deleteDevice()

        let error = RDNAService.shared.updateDeviceDetails(userID: userID, devices: [device])

        if error.longErrorCode != 0 {
            isProcessing = false
            showAlert(title: "Error", message: error.errorString)
        }
    }

    private func handleUpdateDeviceResponse(_ status: RDNAStatusUpdateDeviceDetails) {
        isProcessing = false

        // Check for errors
        if status.error.longErrorCode != 0 {
            showAlert(title: "Error", message: status.error.errorString)
            return
        }

        // Check status code
        let statusCode = status.status.statusCode.rawValue

        if statusCode == 100 || statusCode == 0 {
            // Success
            let message = "Device updated successfully"
            let alert = UIAlertController(title: "Success", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
                self?.navigationController?.popViewController(animated: true)
            })
            present(alert, animated: true)
        } else if statusCode == 146 {
            // Cooling period active
            showAlert(title: "Cooling Period", message: "Device management is currently in cooling period. Please try again later.")
        } else {
            // Other error
            showAlert(title: "Status Error", message:  status.status.message)
        }
    }

    // MARK: - Helper Methods

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
