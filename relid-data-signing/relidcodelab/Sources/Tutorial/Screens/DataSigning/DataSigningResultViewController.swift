//
//  DataSigningResultViewController.swift
//  relidcodelab
//
//  Transformed from: relid-codelab-react-native/relid-data-signing/src/tutorial/screens/dataSigning/DataSigningResultScreen.tsx
//  Purpose: Display signed data results with signature details
//  Architecture: Simple ViewController displaying signing results
//

import UIKit
import RELID

/// DataSigningResultViewController - Result screen for data signing
/// Maps RN DataSigningResultScreen component to iOS UIViewController
class DataSigningResultViewController: UIViewController {

    // MARK: - IBOutlets (from RN UI elements)

    // Success header
    @IBOutlet weak var successHeaderView: UIView!
    @IBOutlet weak var successIconLabel: UILabel!
    @IBOutlet weak var successTitleLabel: UILabel!
    @IBOutlet weak var successSubtitleLabel: UILabel!

    // Results section
    @IBOutlet weak var sectionTitleLabel: UILabel!
    @IBOutlet weak var sectionSubtitleLabel: UILabel!
    @IBOutlet weak var resultsStackView: UIStackView!

    // Actions
    @IBOutlet weak var signAnotherButton: UIButton!

    // Security info (footer)
    @IBOutlet weak var securityInfoView: UIView!
    @IBOutlet weak var securityInfoTitleLabel: UILabel!
    @IBOutlet weak var securityInfoTextLabel: UILabel!

    // MARK: - Properties

    // Signing result data (passed from input screen)
    var dataSigningDetails: RDNADataSigningDetails!

    // Result items to display
    private var resultItems: [(name: String, value: String, isSignature: Bool)] = []

    // Copy state tracking
    private var copiedItems: Set<String> = []

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
        prepareResultItems()
        displayResults()
    }

    // MARK: - Setup

    private func setupUI() {
        // Apply RN styles from StyleSheet

        // Background
        view.backgroundColor = UIColor(hex: "#f8f9fa")

        // Success header view
        successHeaderView.backgroundColor = .clear

        // Success icon (40pt fontSize, 80x80 circle, #e8f5e8 background)
        successIconLabel.text = "✅"
        successIconLabel.font = UIFont.systemFont(ofSize: 40)
        successIconLabel.backgroundColor = UIColor(hex: "#e8f5e8")
        successIconLabel.layer.cornerRadius = 40
        successIconLabel.clipsToBounds = true
        successIconLabel.textAlignment = .center

        // Success title (fontSize: 24, fontWeight: 700)
        successTitleLabel.text = "Data Signing Successful!"
        successTitleLabel.font = UIFont.boldSystemFont(ofSize: 24)
        successTitleLabel.textColor = UIColor(hex: "#1a1a1a")
        successTitleLabel.textAlignment = .center

        // Success subtitle (fontSize: 16, color: #666)
        successSubtitleLabel.text = "Your data has been cryptographically signed"
        successSubtitleLabel.font = UIFont.systemFont(ofSize: 16)
        successSubtitleLabel.textColor = UIColor(hex: "#666")
        successSubtitleLabel.textAlignment = .center

        // Section title (fontSize: 20, fontWeight: 700)
        sectionTitleLabel.text = "Signing Results"
        sectionTitleLabel.font = UIFont.boldSystemFont(ofSize: 20)
        sectionTitleLabel.textColor = UIColor(hex: "#1a1a1a")

        // Section subtitle (fontSize: 14, color: #666)
        sectionSubtitleLabel.text = "All values below have been cryptographically verified"
        sectionSubtitleLabel.font = UIFont.systemFont(ofSize: 14)
        sectionSubtitleLabel.textColor = UIColor(hex: "#666")
        sectionSubtitleLabel.numberOfLines = 0

        // Results stack view
        resultsStackView.axis = .vertical
        resultsStackView.spacing = 16
        resultsStackView.distribution = .fill

        // Sign another button (backgroundColor: #007AFF, borderRadius: 12)
        signAnotherButton.backgroundColor = UIColor(hex: "#007AFF") ?? UIColor.systemBlue
        signAnotherButton.setTitle("🔐 Sign Another Document", for: .normal)
        signAnotherButton.setTitleColor(.white, for: .normal)
        signAnotherButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        signAnotherButton.layer.cornerRadius = 12
        signAnotherButton.layer.shadowColor = (UIColor(hex: "#007AFF") ?? UIColor.systemBlue).cgColor
        signAnotherButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        signAnotherButton.layer.shadowOpacity = 0.2
        signAnotherButton.layer.shadowRadius = 4

        // Security info view (backgroundColor: #e8f4fd, borderLeftColor: #007AFF)
        securityInfoView.backgroundColor = UIColor(hex: "#e8f4fd")
        securityInfoView.layer.cornerRadius = 12
        securityInfoView.layer.borderWidth = 4
        securityInfoView.layer.borderColor = (UIColor(hex: "#007AFF") ?? UIColor.systemBlue).cgColor
        securityInfoView.clipsToBounds = true

        // Security info title (fontSize: 16, fontWeight: 600)
        securityInfoTitleLabel.text = "🛡️ Security Information"
        securityInfoTitleLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        securityInfoTitleLabel.textColor = UIColor(hex: "#555")

        // Security info text (fontSize: 14, lineHeight: 20)
        let securityText = """
        • Your signature is cryptographically secure and tamper-proof
        • The signature ID uniquely identifies this signing operation
        • Data integrity is mathematically guaranteed
        • This signature can be verified independently
        """
        securityInfoTextLabel.text = securityText
        securityInfoTextLabel.font = UIFont.systemFont(ofSize: 14)
        securityInfoTextLabel.textColor = UIColor(hex: "#555")
        securityInfoTextLabel.numberOfLines = 0
    }

    private func prepareResultItems() {
        // Extract result items from dataSigningDetails
        // Matches RN result items array

        resultItems = [
            (name: "Data Payload", value: dataSigningDetails.dataPayload ?? "N/A", isSignature: false),
            (name: "Payload Signature", value: dataSigningDetails.payloadSignature ?? "N/A", isSignature: true),
            (name: "Signature ID", value: dataSigningDetails.dataSignatureID ?? "N/A", isSignature: false),
            (name: "Authentication Level", value: getAuthLevelName(dataSigningDetails.authLevel), isSignature: false),
            (name: "Authenticator Type", value: getAuthenticatorTypeName(dataSigningDetails.authenticatorType), isSignature: false),
            (name: "Signing Reason", value: dataSigningDetails.reason ?? "N/A", isSignature: false)
        ]
    }

    private func displayResults() {
        // Create result item cards dynamically
        // Matches RN result item rendering

        for item in resultItems {
            let resultCard = createResultCard(item: item)
            resultsStackView.addArrangedSubview(resultCard)
        }
    }

    private func createResultCard(item: (name: String, value: String, isSignature: Bool)) -> UIView {
        // Create card view (matches RN resultItem style)
        let cardView = UIView()
        cardView.backgroundColor = .white
        cardView.layer.cornerRadius = 12
        cardView.layer.shadowColor = (UIColor(hex: "#000000") ?? UIColor.black).cgColor
        cardView.layer.shadowOffset = CGSize(width: 0, height: 1)
        cardView.layer.shadowOpacity = 0.1
        cardView.layer.shadowRadius = 3
        cardView.translatesAutoresizingMaskIntoConstraints = false

        // Container for padding
        let containerView = UIView()
        containerView.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(containerView)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 16),
            containerView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -16)
        ])

        // Header (label + copy button)
        let headerView = UIView()
        headerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(headerView)

        // Label (fontSize: 14, color: #666, fontWeight: 500)
        let nameLabel = UILabel()
        nameLabel.text = item.name
        nameLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        nameLabel.textColor = UIColor(hex: "#666")
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(nameLabel)

        // Copy button (only if value is not N/A)
        var copyButton: UIButton?
        if item.value != "N/A" {
            let button = UIButton(type: .system)
            button.setTitle("📋 Copy", for: .normal)
            button.setTitle("✓ Copied", for: .selected)
            button.titleLabel?.font = UIFont.systemFont(ofSize: 12)
            button.backgroundColor = UIColor(hex: "#f0f8ff")
            button.setTitleColor(UIColor(hex: "#007AFF"), for: .normal)
            button.layer.cornerRadius = 6
            button.contentEdgeInsets = UIEdgeInsets(top: 6, left: 12, bottom: 6, right: 12)
            button.translatesAutoresizingMaskIntoConstraints = false
            button.tag = resultItems.firstIndex(where: { $0.name == item.name }) ?? 0
            button.addTarget(self, action: #selector(copyButtonTapped(_:)), for: .touchUpInside)
            headerView.addSubview(button)
            copyButton = button
        }

        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: containerView.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),

            nameLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor),
            nameLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor)
        ])

        if let copyButton = copyButton {
            NSLayoutConstraint.activate([
                copyButton.trailingAnchor.constraint(equalTo: headerView.trailingAnchor),
                copyButton.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
                copyButton.leadingAnchor.constraint(greaterThanOrEqualTo: nameLabel.trailingAnchor, constant: 8),
                headerView.heightAnchor.constraint(equalToConstant: 32)
            ])
        } else {
            headerView.heightAnchor.constraint(equalToConstant: 20).isActive = true
        }

        // Value container (backgroundColor: #f8f9fa, borderRadius: 8)
        let valueContainerView = UIView()
        valueContainerView.backgroundColor = UIColor(hex: "#f8f9fa")
        valueContainerView.layer.cornerRadius = 8
        valueContainerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(valueContainerView)

        // Special styling for signature
        if item.isSignature {
            valueContainerView.backgroundColor = UIColor(hex: "#fff5e6") ?? UIColor.systemYellow.withAlphaComponent(0.1)
            valueContainerView.layer.borderWidth = 4
            valueContainerView.layer.borderColor = (UIColor(hex: "#ff9500") ?? UIColor.systemOrange).cgColor
        }

        // Value label
        let valueLabel = UILabel()
        valueLabel.text = truncateValue(item.value, maxLength: 100)
        valueLabel.font = item.isSignature ? UIFont(name: "Menlo", size: 12) : UIFont.systemFont(ofSize: 16)
        valueLabel.textColor = item.isSignature ? UIColor(hex: "#333") : UIColor(hex: "#1a1a1a")
        valueLabel.numberOfLines = 0
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        valueContainerView.addSubview(valueLabel)

        NSLayoutConstraint.activate([
            valueContainerView.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 8),
            valueContainerView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            valueContainerView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            valueContainerView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),

            valueLabel.topAnchor.constraint(equalTo: valueContainerView.topAnchor, constant: 12),
            valueLabel.leadingAnchor.constraint(equalTo: valueContainerView.leadingAnchor, constant: 12),
            valueLabel.trailingAnchor.constraint(equalTo: valueContainerView.trailingAnchor, constant: -12),
            valueLabel.bottomAnchor.constraint(equalTo: valueContainerView.bottomAnchor, constant: -12)
        ])

        return cardView
    }

    // MARK: - Actions

    @IBAction func signAnotherButtonTapped(_ sender: UIButton) {
        // Navigate back to input screen (no need to reset state)
        print("DataSigningResultViewController - Navigating back to input screen")
        AppCoordinator.shared.showDataSigningInput()
    }

    @objc private func copyButtonTapped(_ sender: UIButton) {
        let index = sender.tag
        guard index < resultItems.count else { return }

        let item = resultItems[index]

        // Copy to clipboard
        UIPasteboard.general.string = item.value

        // Update button state
        sender.isSelected = true
        copiedItems.insert(item.name)

        // Reset after 2 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            sender.isSelected = false
            self.copiedItems.remove(item.name)
        }

        // Show feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }

    // MARK: - Helpers

    private func getAuthLevelName(_ level: RDNAAuthLevel) -> String {
        // Use rawValue approach to avoid Swift enum naming issues
        switch level.rawValue {
        case 0:
            return "None (0)"
        case 1:
            return "Level 1 - Logging Credentials"
        case 2:
            return "Level 2 - NA"
        case 3:
            return "Level 3 - Other Authenticators"
        case 4:
            return "Level 4 - Strong Authenticator"
        default:
            return "Unknown (\(level.rawValue))"
        }
    }

    private func getAuthenticatorTypeName(_ type: RDNAAuthenticatorType) -> String {
        // Use rawValue approach to avoid Swift enum naming issues
        switch type.rawValue {
        case 0:
            return "None (0)"
        case 1:
            return "IDV Server Biometric (1)"
        case 2:
            return "Manual Password (2)"
        case 3:
            return "Local Device Authentication (3)"
        default:
            return "Unknown (\(type.rawValue))"
        }
    }

    private func truncateValue(_ value: String, maxLength: Int) -> String {
        if value.count > maxLength {
            let truncated = String(value.prefix(maxLength))
            return truncated + "..."
        }
        return value
    }
}
