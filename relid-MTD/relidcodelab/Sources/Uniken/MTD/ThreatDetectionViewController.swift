//
//  ThreatDetectionViewController.swift
//  relidcodelab
//
//  Transformed from: reactnative/relid-MTD/src/uniken/components/modals/ThreatDetectionModal.tsx
//  Purpose: Display security threats and get user decision
//  Architecture: Modal ViewController, cannot be dismissed
//

import UIKit
import RELID

/// ThreatDetectionViewController - Modal for displaying security threats
/// Mirrors: ThreatDetectionModal functionality from React Native
class ThreatDetectionViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var threatsTableView: UITableView!
    @IBOutlet weak var proceedButton: UIButton!
    @IBOutlet weak var exitButton: UIButton!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!

    // MARK: - Properties

    /// Detected threats to display
    var threats: [RDNAThreat] = [] {
        didSet {
            // Reload table when threats are set
            threatsTableView?.reloadData()
            print("ThreatDetectionViewController - Loaded \(threats.count) threats")
        }
    }

    /// Is this consent mode (show Proceed button) or terminate mode (Exit only)?
    var isConsentMode: Bool = false

    /// Closure called when user chooses to proceed (consent mode only)
    var onProceed: (() -> Void)?

    /// Closure called when user chooses to exit
    var onExit: (() -> Void)?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTableView()
        updateButtons()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Reload table in case threats were set before view loaded
        threatsTableView.reloadData()
        print("ThreatDetectionViewController - viewWillAppear, threats count: \(threats.count)")
    }

    // MARK: - Setup

    private func setupUI() {
        // Match RN styles
        view.backgroundColor = UIColor.black.withAlphaComponent(0.5)

        // Title and subtitle
        titleLabel.text = "Security Threat Detected"
        titleLabel.textColor = UIColor(hex: "#dc2626")  // Red
        titleLabel.font = UIFont.boldSystemFont(ofSize: 24)

        if isConsentMode {
            subtitleLabel.text = "The following security threats were detected. You can choose to proceed anyway or exit the application."
        } else {
            subtitleLabel.text = "Critical security threats were detected. The application must exit for your safety."
        }
        subtitleLabel.textColor = UIColor(hex: "#1f2937")  // Dark gray
        subtitleLabel.font = UIFont.systemFont(ofSize: 16)

        // Buttons
        proceedButton.backgroundColor = UIColor(hex: "#f59e0b")  // Yellow/Amber
        proceedButton.setTitleColor(.white, for: .normal)
        proceedButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        proceedButton.layer.cornerRadius = 8
        proceedButton.setTitle("Proceed Anyway", for: .normal)

        exitButton.backgroundColor = UIColor(hex: "#dc2626")  // Red
        exitButton.setTitleColor(.white, for: .normal)
        exitButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        exitButton.layer.cornerRadius = 8
        exitButton.setTitle("Exit Application", for: .normal)

        // Activity indicator
        activityIndicator.hidesWhenStopped = true
        activityIndicator.stopAnimating()
    }

    private func setupTableView() {
        threatsTableView.dataSource = self
        threatsTableView.delegate = self
        threatsTableView.register(ThreatCell.self, forCellReuseIdentifier: "ThreatCell")
        threatsTableView.rowHeight = UITableView.automaticDimension
        threatsTableView.estimatedRowHeight = 100
        threatsTableView.separatorStyle = .none  // No separator lines
        threatsTableView.backgroundColor = UIColor(hex: "#f8fafc")  // Light gray background
        print("ThreatDetectionViewController - TableView setup complete")
    }

    private func updateButtons() {
        // Show/hide Proceed button based on mode
        proceedButton.isHidden = !isConsentMode

        // Update subtitle text based on mode
        if isConsentMode {
            subtitleLabel.text = "The following security threats were detected. You can choose to proceed anyway or exit the application."
        } else {
            subtitleLabel.text = "Critical security threats were detected. The application must exit for your safety."
        }

        print("ThreatDetectionViewController - Mode: \(isConsentMode ? "CONSENT" : "TERMINATE"), Proceed button hidden: \(!isConsentMode)")
    }

    // MARK: - Actions

    @IBAction func proceedButtonTapped(_ sender: UIButton) {
        guard isConsentMode else { return }

        // Show confirmation alert
        let alert = UIAlertController(
            title: "Proceed Despite Threats?",
            message: "Are you sure you want to continue despite the security threats?",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Proceed", style: .destructive) { [weak self] _ in
            self?.showLoading()
            self?.onProceed?()
        })

        present(alert, animated: true)
    }

    @IBAction func exitButtonTapped(_ sender: UIButton) {
        // Show confirmation alert
        let alert = UIAlertController(
            title: "Exit Application?",
            message: "Are you sure you want to exit the application?",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Exit", style: .destructive) { [weak self] _ in
            self?.showLoading()
            self?.onExit?()
        })

        present(alert, animated: true)
    }

    // MARK: - Helpers

    private func showLoading() {
        proceedButton.isEnabled = false
        exitButton.isEnabled = false
        activityIndicator.startAnimating()
    }

    // Block back button / dismiss gestures
    override var modalPresentationStyle: UIModalPresentationStyle {
        get { .fullScreen }
        set {}
    }
}

// MARK: - UITableViewDataSource

extension ThreatDetectionViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        print("ThreatDetectionViewController - numberOfRowsInSection: \(threats.count)")
        return threats.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        print("ThreatDetectionViewController - cellForRowAt: \(indexPath.row)")

        guard let cell = tableView.dequeueReusableCell(withIdentifier: "ThreatCell", for: indexPath) as? ThreatCell else {
            // Fallback to basic cell if custom cell fails
            print("ThreatDetectionViewController - WARNING: Failed to dequeue ThreatCell, using basic cell")
            let basicCell = UITableViewCell(style: .subtitle, reuseIdentifier: "BasicCell")
            let threat = threats[indexPath.row]
            basicCell.textLabel?.text = threat.threatName
            basicCell.detailTextLabel?.text = "\(threat.threatCategory) - \(threat.threatSeverity)"
            basicCell.textLabel?.numberOfLines = 0
            basicCell.detailTextLabel?.numberOfLines = 0
            return basicCell
        }

        let threat = threats[indexPath.row]
        print("ThreatDetectionViewController - Configuring cell with threat: \(threat.threatName)")
        cell.configure(with: threat)
        return cell
    }
}

// MARK: - UITableViewDelegate

extension ThreatDetectionViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
}

// MARK: - ThreatCell

/// Custom cell for displaying individual threat information
class ThreatCell: UITableViewCell {

    private let containerView = UIView()
    private let iconImageView = UIImageView()
    private let nameLabel = UILabel()
    private let categoryLabel = UILabel()
    private let severityBadge = UILabel()
    private let messageLabel = UILabel()
    private let detailsLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }

    private func setupViews() {
        selectionStyle = .none
        backgroundColor = .clear

        // Container view (white card)
        containerView.backgroundColor = .white
        containerView.layer.cornerRadius = 12
        containerView.layer.borderWidth = 1
        containerView.layer.borderColor = UIColor(hex: "#e5e7eb")?.cgColor
        contentView.addSubview(containerView)

        containerView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16)
        ])

        // Icon (threat category icon)
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.tintColor = UIColor(hex: "#dc2626")
        containerView.addSubview(iconImageView)

        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            iconImageView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            iconImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            iconImageView.widthAnchor.constraint(equalToConstant: 24),
            iconImageView.heightAnchor.constraint(equalToConstant: 24)
        ])

        // Severity badge (top-right corner)
        severityBadge.font = UIFont.boldSystemFont(ofSize: 12)
        severityBadge.textColor = .white
        severityBadge.layer.cornerRadius = 4
        severityBadge.layer.masksToBounds = true
        severityBadge.textAlignment = .center
        containerView.addSubview(severityBadge)

        severityBadge.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            severityBadge.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            severityBadge.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            severityBadge.widthAnchor.constraint(greaterThanOrEqualToConstant: 60),
            severityBadge.heightAnchor.constraint(equalToConstant: 24)
        ])

        // Name label (leave space for severity badge)
        nameLabel.font = UIFont.boldSystemFont(ofSize: 16)
        nameLabel.textColor = UIColor(hex: "#1f2937")
        nameLabel.numberOfLines = 0
        containerView.addSubview(nameLabel)

        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            nameLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            nameLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 12),
            nameLabel.trailingAnchor.constraint(equalTo: severityBadge.leadingAnchor, constant: -8)
        ])

        // Category label
        categoryLabel.font = UIFont.systemFont(ofSize: 14)
        categoryLabel.textColor = UIColor(hex: "#6b7280")
        containerView.addSubview(categoryLabel)

        categoryLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            categoryLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            categoryLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 12)
        ])

        // Message label
        messageLabel.font = UIFont.systemFont(ofSize: 14)
        messageLabel.textColor = UIColor(hex: "#374151")
        messageLabel.numberOfLines = 0
        containerView.addSubview(messageLabel)

        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            messageLabel.topAnchor.constraint(equalTo: categoryLabel.bottomAnchor, constant: 8),
            messageLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 12),
            messageLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16)
        ])

        // Details label (technical info)
        detailsLabel.font = UIFont.systemFont(ofSize: 12, weight: .light)
        detailsLabel.textColor = UIColor(hex: "#6b7280")
        detailsLabel.numberOfLines = 0
        containerView.addSubview(detailsLabel)

        detailsLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            detailsLabel.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 8),
            detailsLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 12),
            detailsLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            detailsLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16)
        ])
    }

    func configure(with threat: RDNAThreat) {
        // Icon based on category
        let iconName: String
        switch threat.threatCategory.uppercased() {
        case "SYSTEM":
            iconName = "exclamationmark.shield.fill"
        case "NETWORK":
            iconName = "wifi.exclamationmark"
        case "APP":
            iconName = "app.badge.fill"
        default:
            iconName = "exclamationmark.triangle.fill"
        }
        iconImageView.image = UIImage(systemName: iconName)

        // Name and category
        nameLabel.text = threat.threatName
        categoryLabel.text = threat.threatCategory

        // Severity badge
        let severityUpper = threat.threatSeverity.uppercased()
        severityBadge.text = " \(severityUpper) "
        switch severityUpper {
        case "HIGH":
            severityBadge.backgroundColor = UIColor(hex: "#dc2626")  // Red
        case "MEDIUM":
            severityBadge.backgroundColor = UIColor(hex: "#f59e0b")  // Yellow
        case "LOW":
            severityBadge.backgroundColor = UIColor(hex: "#10b981")  // Green
        default:
            severityBadge.backgroundColor = UIColor(hex: "#6b7280")  // Gray
        }

        // Message
        messageLabel.text = threat.threatMsg

    }
}
