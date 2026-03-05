//
//  LDATogglingViewController.swift
//  relidcodelab
//
//  Transformed from: reactnative/relid-MFA-lda-toggling/src/tutorial/screens/lda-toggling/LDATogglingScreen.tsx
//  Reference: flutter/relid-MFA-lda-toggling/lib/tutorial/screens/lda_toggling/lda_toggling_screen.dart
//  Purpose: LDA Toggling Screen - Manage device authentication modes
//  UI: Storyboard-based (Main.storyboard)
//

import UIKit
import RELID

/// Authentication Type Mapping
/// Maps RDNALDACapabilities enum values to human-readable names
private let authTypeNames: [Int: String] = [
    0: "None",
    1: "Biometric Authentication",  // RDNA_LDA_FINGERPRINT
    2: "Face ID",                    // RDNA_LDA_FACE
    3: "Pattern Authentication",     // RDNA_LDA_PATTERN
    4: "Biometric Authentication",   // RDNA_LDA_SSKB_PASSWORD
    9: "Biometric Authentication",   // RDNA_DEVICE_LDA
]

class LDATogglingViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var menuButton: UIButton!
    @IBOutlet weak var headerTitle: UILabel!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var loadingContainer: UIView!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var loadingLabel: UILabel!

    // MARK: - Properties

    /// Session data passed from Dashboard
    var userID: String = ""
    var sessionID: String = ""
    var jwtToken: String = ""

    /// Authentication capabilities from SDK
    private var authCapabilities: [RDNADeviceAuthenticationDetails] = []

    /// UI State
    private var isLoading = true
    private var errorMessage: String?
    private var processingAuthType: Int?

    /// Preserved original handlers (for callback preservation pattern)
    private var originalPasswordHandler: ((_ userID: String, _ challengeMode: RDNAChallengeOpMode, _ attemptsLeft: Int, _ response: RDNAChallengeResponse, _ error: RDNAError) -> Void)?
    private var originalConsentHandler: ((_ userID: String, _ challengeMode: RDNAChallengeOpMode, _ authenticationType: RDNALDACapabilities, _ response: RDNAChallengeResponse, _ error: RDNAError) -> Void)?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupTableView()
        MenuViewController.setupSideMenu(for: self)
        setupEventHandlers()
        loadAuthenticationDetails()
    }

    deinit {
        cleanupEventHandlers()
    }

    // MARK: - Setup

    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(AuthCapabilityCell.self, forCellReuseIdentifier: "AuthCapabilityCell")
    }

    private func setupEventHandlers() {
        print("LDATogglingViewController - Setting up event handlers")

        let delegateManager = RDNADelegateManager.shared

        // Preserve original handlers (callback preservation pattern from Flutter)
        originalPasswordHandler = delegateManager.onGetPassword
        originalConsentHandler = delegateManager.onGetUserConsentForLDA

        print("LDATogglingViewController - Preserved original handlers:")
        print("  Password handler: \(originalPasswordHandler != nil ? "exists" : "nil")")
        print("  Consent handler: \(originalConsentHandler != nil ? "exists" : "nil")")

        // Set up handlers for LDA toggling challengeModes
        delegateManager.onDeviceAuthManagementStatus = { [weak self] userID, isEnabled, authType, status, error in
            self?.handleAuthManagementStatusReceived(userID: userID, isEnabled: isEnabled, authType: authType, status: status, error: error)
        }

        delegateManager.onGetPassword = { [weak self] userID, challengeMode, attemptsLeft, response, error in
            self?.handleGetPasswordForLDAToggling(userID: userID, challengeMode: challengeMode, attemptsLeft: attemptsLeft, response: response, error: error)
        }

        delegateManager.onGetUserConsentForLDA = { [weak self] userID, challengeMode, authType, response, error in
            self?.handleGetUserConsentForLDAToggling(userID: userID, challengeMode: challengeMode, authType: authType, response: response, error: error)
        }

        print("LDATogglingViewController - Event handlers registered with callback preservation")
    }

    private func cleanupEventHandlers() {
        print("LDATogglingViewController - Cleaning up event handlers")

        let delegateManager = RDNADelegateManager.shared

        // Clear our handler
        delegateManager.onDeviceAuthManagementStatus = nil

        // Restore preserved handlers
        delegateManager.onGetPassword = originalPasswordHandler
        delegateManager.onGetUserConsentForLDA = originalConsentHandler

        print("LDATogglingViewController - Event handlers restored")
    }

    // MARK: - Data Loading

    private func loadAuthenticationDetails() {
        print("LDATogglingViewController - Calling getDeviceAuthenticationDetails API")

        isLoading = true
        errorMessage = nil
        updateUI()

        // Get authentication details (synchronous)
        let (details, error) = RDNAService.shared.getDeviceAuthenticationDetails()

        print("LDATogglingViewController - getDeviceAuthenticationDetails API response received")
        print("  Error Code: \(error.longErrorCode)")

        if error.longErrorCode != 0 {
            let message = error.errorString
            print("LDATogglingViewController - Authentication details error: \(message)")
            isLoading = false
            errorMessage = message
            updateUI()
            return
        }

        // Success
        print("LDATogglingViewController - Received capabilities: \(details.count)")
        authCapabilities = details
        isLoading = false
        updateUI()
    }

    // MARK: - Event Handlers

    /// Handle auth management status received from onDeviceAuthManagementStatus event
    private func handleAuthManagementStatusReceived(userID: String, isEnabled: Bool, authType: RDNALDACapabilities, status: RDNARequestStatus, error: RDNAError) {
        print("LDATogglingViewController - Received auth management status event")
        print("  UserID: \(userID), IsEnabled: \(isEnabled), AuthType: \(authType.rawValue)")
        print("  Status Code: \(status.statusCode), Error Code: \(error.longErrorCode)")

        processingAuthType = nil

        // Check for errors
        if error.longErrorCode != 0 {
            let errorCode = error.longErrorCode
            let message = error.errorString

            // Error code 217: User cancelled LDA consent - silently refresh, no error alert
            if errorCode == 217 {
                print("LDATogglingViewController - User cancelled LDA consent (error 217), refreshing without alert")
                loadAuthenticationDetails()
                return
            }

            // Other errors: show alert
            print("LDATogglingViewController - Auth management status error: \(message)")
            showAlert(title: "Update Failed", message: message)
            return
        }

        // Check status
        if status.statusCode == 100 {
            let opMode = isEnabled ? "enabled" : "disabled"
            let authTypeName = authTypeNames[Int(authType.rawValue)] ?? "Authentication Type \(authType.rawValue)"

            print("LDATogglingViewController - Auth management status success")

            showAlert(
                title: "Success",
                message: "\(authTypeName) has been \(opMode) successfully.",
                handler: { [weak self] in
                    // Refresh to get updated status
                    self?.loadAuthenticationDetails()
                }
            )
        } else {
            let message = status.statusMessage ?? "Unknown error occurred"
            print("LDATogglingViewController - Auth management status error: \(message)")
            showAlert(
                title: "Update Failed",
                message: message,
                handler: { [weak self] in
                    self?.loadAuthenticationDetails()
                }
            )
        }
    }

    /// Handle getPassword events for LDA toggling (challengeModes 5, 14, 15)
    private func handleGetPasswordForLDAToggling(userID: String, challengeMode: RDNAChallengeOpMode, attemptsLeft: Int, response: RDNAChallengeResponse, error: RDNAError) {
        print("LDATogglingViewController - Get password event received")
        print("  ChallengeMode: \(challengeMode.rawValue), AttemptsLeft: \(attemptsLeft)")

        let mode = Int(challengeMode.rawValue)

        // Only handle LDA toggling password modes (5, 14, 15)
        if mode == 5 || mode == 14 || mode == 15 {
            print("LDATogglingViewController - Handling challengeMode \(mode) for LDA toggling")

            // Show password modal from Storyboard
            LDAToggleAuthViewController.show(
                in: self,
                challengeMode: mode,
                userID: userID,
                attemptsLeft: attemptsLeft,
                passwordData: (response, error),
                onCancelled: { [weak self] in
                    print("LDATogglingViewController - Password dialog cancelled, resetting processing state")
                    self?.processingAuthType = nil
                    self?.tableView.reloadData()
                }
            )
        } else {
            // Other challengeModes: call preserved original handler
            print("LDATogglingViewController - Non-LDA toggling challengeMode \(mode), calling original handler")
            originalPasswordHandler?(userID, challengeMode, attemptsLeft, response, error)
        }
    }

    /// Handle getUserConsentForLDA events for LDA toggling (challengeMode 16)
    private func handleGetUserConsentForLDAToggling(userID: String, challengeMode: RDNAChallengeOpMode, authType: RDNALDACapabilities, response: RDNAChallengeResponse, error: RDNAError) {
        print("LDATogglingViewController - Get user consent for LDA event received")
        print("  ChallengeMode: \(challengeMode.rawValue), AuthType: \(authType.rawValue)")

        let mode = Int(challengeMode.rawValue)

        // Only handle LDA toggling consent mode (16)
        if mode == 16 {
            print("LDATogglingViewController - Handling challengeMode 16 for LDA toggling consent")

            // Show consent modal from Storyboard
            LDAToggleAuthViewController.show(
                in: self,
                challengeMode: mode,
                userID: userID,
                attemptsLeft: 1,
                consentData: (authType, response, error),
                onCancelled: { [weak self] in
                    print("LDATogglingViewController - Consent dialog cancelled, resetting processing state")
                    self?.processingAuthType = nil
                    self?.tableView.reloadData()
                }
            )
        } else {
            // Other challengeModes: call preserved original handler
            print("LDATogglingViewController - Non-LDA toggling challengeMode \(mode), calling original handler")
            originalConsentHandler?(userID, challengeMode, authType, response, error)
        }
    }

    // MARK: - Actions

    @IBAction func refreshTapped(_ sender: UIButton) {
        loadAuthenticationDetails()
    }

    @IBAction func menuButtonTapped(_ sender: UIButton) {
        MenuViewController.presentMenu(from: self)
    }

    private func handleToggleChange(capability: RDNADeviceAuthenticationDetails, newValue: Bool) {
        let authType = capability.authenticationType
        let authTypeName = authTypeNames[Int(authType.rawValue)] ?? "Authentication Type \(authType.rawValue)"

        print("LDATogglingViewController - Toggle change: authType=\(authType.rawValue), authTypeName=\(authTypeName), currentValue=\(capability.isEnabled), newValue=\(newValue)")

        // Prevent multiple operations
        if processingAuthType != nil {
            print("LDATogglingViewController - Another operation is in progress, ignoring toggle")
            return
        }

        processingAuthType = Int(authType.rawValue)
        tableView.reloadData()

        print("LDATogglingViewController - Calling manageDeviceAuthenticationModes API")
        let error = RDNAService.shared.manageDeviceAuthenticationModes(isEnabled: newValue, authenticationType: authType)

        print("LDATogglingViewController - manageDeviceAuthenticationModes API response received")
        print("  Error Code: \(error.longErrorCode)")

        if error.longErrorCode != 0 {
            print("LDATogglingViewController - manageDeviceAuthenticationModes API error: \(error.errorString)")
            processingAuthType = nil
            tableView.reloadData()
            showAlert(title: "Update Failed", message: "Failed to update authentication mode. Please try again.")
            return
        }

        print("LDATogglingViewController - manageDeviceAuthenticationModes API call successful")
        // SDK will trigger getPassword (challengeMode 5/14/15) or getUserConsentForLDA (challengeMode 16)
        // LDAToggleAuthViewController will be shown by this screen's event handlers
        // Response will be handled by handleAuthManagementStatusReceived
    }

    // MARK: - UI Updates

    private func updateUI() {
        if isLoading {
            loadingContainer.isHidden = false
            tableView.isHidden = true
            activityIndicator.startAnimating()
        } else {
            loadingContainer.isHidden = true
            tableView.isHidden = false
            activityIndicator.stopAnimating()
            tableView.reloadData()
        }
    }

    // MARK: - Helper Methods

    private func showAlert(title: String, message: String, handler: (() -> Void)? = nil) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: { _ in
            handler?()
        }))
        present(alert, animated: true)
    }
}

// MARK: - UITableViewDataSource

extension LDATogglingViewController: UITableViewDataSource {

    func numberOfSections(in tableView: UITableView) -> Int {
        if errorMessage != nil {
            return 1 // Error section
        } else if authCapabilities.isEmpty && !isLoading {
            return 1 // Empty state section
        } else {
            return 2 // Capabilities + Footer
        }
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if errorMessage != nil || (authCapabilities.isEmpty && !isLoading) {
            return 1
        }

        if section == 0 {
            return authCapabilities.count
        } else {
            return 1 // Footer
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        // Error state
        if let errorMsg = errorMessage {
            return createErrorCell(message: errorMsg)
        }

        // Empty state
        if authCapabilities.isEmpty && !isLoading {
            return createEmptyStateCell()
        }

        // Footer
        if indexPath.section == 1 {
            return createFooterCell()
        }

        // Auth capability cell
        let cell = tableView.dequeueReusableCell(withIdentifier: "AuthCapabilityCell", for: indexPath) as! AuthCapabilityCell
        let capability = authCapabilities[indexPath.row]
        let isProcessing = processingAuthType == Int(capability.authenticationType.rawValue)

        cell.configure(
            capability: capability,
            isProcessing: isProcessing,
            onToggleChange: { [weak self] newValue in
                self?.handleToggleChange(capability: capability, newValue: newValue)
            }
        )

        return cell
    }

    private func createErrorCell(message: String) -> UITableViewCell {
        let cell = UITableViewCell()
        cell.selectionStyle = .none
        cell.backgroundColor = .clear

        let containerView = UIView()
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.backgroundColor = .white
        containerView.layer.cornerRadius = 12
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOpacity = 0.1
        containerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        containerView.layer.shadowRadius = 4

        let errorLabel = UILabel()
        errorLabel.translatesAutoresizingMaskIntoConstraints = false
        errorLabel.text = message
        errorLabel.font = UIFont.systemFont(ofSize: 16)
        errorLabel.textColor = UIColor(hex: "#e74c3c")
        errorLabel.textAlignment = .center
        errorLabel.numberOfLines = 0

        let retryButton = UIButton(type: .system)
        retryButton.translatesAutoresizingMaskIntoConstraints = false
        retryButton.setTitle("Retry", for: .normal)
        retryButton.backgroundColor = UIColor(hex: "#3498db")
        retryButton.setTitleColor(.white, for: .normal)
        retryButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        retryButton.layer.cornerRadius = 8
        retryButton.addTarget(self, action: #selector(refreshTapped), for: .touchUpInside)

        containerView.addSubview(errorLabel)
        containerView.addSubview(retryButton)
        cell.contentView.addSubview(containerView)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 16),
            containerView.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -16),

            errorLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 20),
            errorLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            errorLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),

            retryButton.topAnchor.constraint(equalTo: errorLabel.bottomAnchor, constant: 16),
            retryButton.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            retryButton.widthAnchor.constraint(equalToConstant: 100),
            retryButton.heightAnchor.constraint(equalToConstant: 44),
            retryButton.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -20),
        ])

        return cell
    }

    private func createEmptyStateCell() -> UITableViewCell {
        let cell = UITableViewCell()
        cell.selectionStyle = .none
        cell.backgroundColor = .clear

        let containerView = UIView()
        containerView.translatesAutoresizingMaskIntoConstraints = false

        let iconLabel = UILabel()
        iconLabel.translatesAutoresizingMaskIntoConstraints = false
        iconLabel.text = "🔐"
        iconLabel.font = UIFont.systemFont(ofSize: 64)
        iconLabel.textAlignment = .center

        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "No LDA Available"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 20)
        titleLabel.textColor = UIColor(hex: "#2c3e50")
        titleLabel.textAlignment = .center

        let messageLabel = UILabel()
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.text = "No Local Device Authentication (LDA) capabilities are available for this device."
        messageLabel.font = UIFont.systemFont(ofSize: 16)
        messageLabel.textColor = UIColor(hex: "#7f8c8d")
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0

        let refreshButton = UIButton(type: .system)
        refreshButton.translatesAutoresizingMaskIntoConstraints = false
        refreshButton.setTitle("🔄 Refresh", for: .normal)
        refreshButton.backgroundColor = UIColor(hex: "#3498db")
        refreshButton.setTitleColor(.white, for: .normal)
        refreshButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        refreshButton.layer.cornerRadius = 8
        refreshButton.addTarget(self, action: #selector(refreshTapped), for: .touchUpInside)

        containerView.addSubview(iconLabel)
        containerView.addSubview(titleLabel)
        containerView.addSubview(messageLabel)
        containerView.addSubview(refreshButton)
        cell.contentView.addSubview(containerView)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 40),
            containerView.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 40),
            containerView.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -40),
            containerView.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -40),

            iconLabel.topAnchor.constraint(equalTo: containerView.topAnchor),
            iconLabel.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),

            titleLabel.topAnchor.constraint(equalTo: iconLabel.bottomAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),

            messageLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            messageLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            messageLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),

            refreshButton.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 24),
            refreshButton.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            refreshButton.widthAnchor.constraint(equalToConstant: 120),
            refreshButton.heightAnchor.constraint(equalToConstant: 44),
            refreshButton.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
        ])

        return cell
    }

    private func createFooterCell() -> UITableViewCell {
        let cell = UITableViewCell()
        cell.selectionStyle = .none
        cell.backgroundColor = .clear

        let containerView = UIView()
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.backgroundColor = UIColor(hex: "#e3f2fd")
        containerView.layer.cornerRadius = 8

        // Left border
        let leftBorder = UIView()
        leftBorder.translatesAutoresizingMaskIntoConstraints = false
        leftBorder.backgroundColor = UIColor(hex: "#2196f3")

        let messageLabel = UILabel()
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.text = "When biometric has been set up, you will be able to login into the application via configured authentication mode."
        messageLabel.font = UIFont.systemFont(ofSize: 14)
        messageLabel.textColor = UIColor(hex: "#1565c0")
        messageLabel.numberOfLines = 0

        containerView.addSubview(leftBorder)
        containerView.addSubview(messageLabel)
        cell.contentView.addSubview(containerView)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 16),
            containerView.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor),

            leftBorder.topAnchor.constraint(equalTo: containerView.topAnchor),
            leftBorder.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            leftBorder.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
            leftBorder.widthAnchor.constraint(equalToConstant: 4),

            messageLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            messageLabel.leadingAnchor.constraint(equalTo: leftBorder.trailingAnchor, constant: 12),
            messageLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            messageLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16),
        ])

        return cell
    }
}

// MARK: - UITableViewDelegate

extension LDATogglingViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}

// MARK: - AuthCapabilityCell

private class AuthCapabilityCell: UITableViewCell {

    // MARK: - UI Components

    private let containerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .white
        view.layer.cornerRadius = 12
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.1
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 4
        return view
    }()

    private let authTypeNameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.boldSystemFont(ofSize: 16)
        label.textColor = UIColor(hex: "#2c3e50")
        return label
    }()

    private let authTypeIdLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = UIColor(hex: "#7f8c8d")
        return label
    }()

    private let statusLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        return label
    }()

    private let toggleSwitch: UISwitch = {
        let toggle = UISwitch()
        toggle.translatesAutoresizingMaskIntoConstraints = false
        toggle.onTintColor = UIColor(hex: "#3498db")
        return toggle
    }()

    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.color = UIColor(hex: "#3498db")
        return indicator
    }()

    private var onToggleChange: ((Bool) -> Void)?

    // MARK: - Initialization

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        let infoStack = UIStackView(arrangedSubviews: [authTypeNameLabel, authTypeIdLabel, statusLabel])
        infoStack.translatesAutoresizingMaskIntoConstraints = false
        infoStack.axis = .vertical
        infoStack.spacing = 4

        containerView.addSubview(infoStack)
        containerView.addSubview(toggleSwitch)
        containerView.addSubview(activityIndicator)
        contentView.addSubview(containerView)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),

            infoStack.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            infoStack.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            infoStack.trailingAnchor.constraint(equalTo: toggleSwitch.leadingAnchor, constant: -16),
            infoStack.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16),

            toggleSwitch.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            toggleSwitch.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),

            activityIndicator.centerXAnchor.constraint(equalTo: toggleSwitch.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: toggleSwitch.centerYAnchor),
        ])

        toggleSwitch.addTarget(self, action: #selector(toggleChanged), for: .valueChanged)
    }

    // MARK: - Configuration

    func configure(capability: RDNADeviceAuthenticationDetails, isProcessing: Bool, onToggleChange: @escaping (Bool) -> Void) {
        let authType = Int(capability.authenticationType.rawValue)
        let authTypeName = authTypeNames[authType] ?? "Authentication Type \(authType)"
        let isEnabled = capability.isEnabled

        authTypeNameLabel.text = authTypeName
        authTypeIdLabel.text = "Type ID: \(authType)"
        statusLabel.text = isEnabled ? "Enabled" : "Disabled"
        statusLabel.textColor = isEnabled ? UIColor(hex: "#27ae60") : UIColor(hex: "#95a5a6")

        toggleSwitch.isOn = isEnabled
        self.onToggleChange = onToggleChange

        if isProcessing {
            toggleSwitch.isHidden = true
            activityIndicator.isHidden = false
            activityIndicator.startAnimating()
        } else {
            toggleSwitch.isHidden = false
            activityIndicator.isHidden = true
            activityIndicator.stopAnimating()
        }
    }

    @objc private func toggleChanged() {
        onToggleChange?(toggleSwitch.isOn)
    }
}
