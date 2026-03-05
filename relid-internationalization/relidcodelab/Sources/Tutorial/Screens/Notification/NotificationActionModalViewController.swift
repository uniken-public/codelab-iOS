//
//  NotificationActionModalViewController.swift
//  relidcodelab
//
//  Custom modal for notification actions (matches RN design)
//  Transformed from: RN Modal component in GetNotificationsScreen.tsx (lines 376-421)
//  UI Structure: Defined in Main.storyboard (uses IBOutlets, not programmatic)
//

import UIKit

/// Custom modal view controller for notification actions
/// Matches React Native modal design: slide from bottom, rounded corners, semi-transparent overlay
/// All UI defined in Storyboard - only action buttons added programmatically (since count varies)
class NotificationActionModalViewController: UIViewController {

    // MARK: - IBOutlets (from Storyboard)

    @IBOutlet weak var overlayView: UIView!
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var subjectLabel: UILabel!
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var createdLabel: UILabel!
    @IBOutlet weak var expiryLabel: UILabel!
    @IBOutlet weak var idLabel: UILabel!
    @IBOutlet weak var actionsStack: UIStackView! // Action buttons added here

    // MARK: - Properties

    var notification: NotificationItem?
    var onActionSelected: ((NotificationItem.NotificationAction) -> Void)?
    var isActionLoading: Bool = false {
        didSet {
            updateActionButtons()
        }
    }

    private var actionButtons: [UIButton] = []

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        print("NotificationActionModalViewController - viewDidLoad")
        print("  overlayView: \(overlayView != nil)")
        print("  containerView: \(containerView != nil)")
        print("  subjectLabel: \(subjectLabel != nil)")
        print("  actionsStack: \(actionsStack != nil)")
        setupGestures()
        populateData()

        // Set initial state BEFORE view appears (prevents double animation)
        overlayView.alpha = 0
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        print("NotificationActionModalViewController - viewDidLayoutSubviews")
        print("  containerView frame: \(containerView.frame)")
        print("  actionsStack frame: \(actionsStack.frame)")
        print("  actionsStack arranged subviews: \(actionsStack.arrangedSubviews.count)")
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Set container off-screen BEFORE appearing
        containerView.transform = CGAffineTransform(translationX: 0, y: view.bounds.height)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        animateIn()
    }

    // MARK: - Setup

    private func setupGestures() {
        // Tap on overlay to dismiss
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(overlayTapped))
        overlayView.addGestureRecognizer(tapGesture)

        // Close button action
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
    }

    private func populateData() {
        guard let notification = notification else { return }

        // Populate labels from Storyboard
        subjectLabel.text = notification.subject
        messageLabel.text = notification.message
        createdLabel.text = "Created: \(notification.createTimestamp)"
        idLabel.text = "ID: \(notification.notificationUUID)"

        // Show/hide expiry label
        if let expiryTimestamp = notification.expiryTimestamp {
            expiryLabel.text = "Expires: \(expiryTimestamp)"
            expiryLabel.isHidden = false
        } else {
            expiryLabel.isHidden = true
        }

        // Add action buttons to stack view (dynamic count)
        for action in notification.actions {
            let actionButton = createActionButton(for: action)
            actionsStack.addArrangedSubview(actionButton)
            actionButtons.append(actionButton)
        }
    }

    private func createActionButton(for action: NotificationItem.NotificationAction) -> UIButton {
        let button = UIButton(type: .custom)
        button.setTitle(action.label, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 14)
        button.backgroundColor = UIColor(hex: "#3498db") // Blue from RN
        button.layer.cornerRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false

        // Height constraint (matches RN: paddingVertical 12 + text ≈ 44px)
        button.heightAnchor.constraint(equalToConstant: 44).isActive = true

        // Store action in button (using associated object pattern)
        button.tag = action.action.hashValue
        button.addTarget(self, action: #selector(actionButtonTapped(_:)), for: .touchUpInside)

        return button
    }

    private func updateActionButtons() {
        guard let notification = notification else { return }

        for (index, button) in actionButtons.enumerated() {
            if isActionLoading {
                // Show loading state (matches RN: ActivityIndicator + gray background)
                button.setTitle("", for: .normal)
                button.backgroundColor = UIColor(hex: "#95a5a6") // Gray from RN
                button.alpha = 0.6
                button.isEnabled = false

                // Add activity indicator if not exists
                if button.subviews.first(where: { $0 is UIActivityIndicatorView }) == nil {
                    let indicator = UIActivityIndicatorView(style: .medium)
                    indicator.color = .white
                    indicator.translatesAutoresizingMaskIntoConstraints = false
                    button.addSubview(indicator)
                    NSLayoutConstraint.activate([
                        indicator.centerXAnchor.constraint(equalTo: button.centerXAnchor),
                        indicator.centerYAnchor.constraint(equalTo: button.centerYAnchor)
                    ])
                    indicator.startAnimating()
                }
            } else {
                // Restore normal state
                let action = notification.actions[index]
                button.setTitle(action.label, for: .normal)
                button.backgroundColor = UIColor(hex: "#3498db")
                button.alpha = 1.0
                button.isEnabled = true

                // Remove activity indicator
                button.subviews.compactMap { $0 as? UIActivityIndicatorView }.forEach { $0.removeFromSuperview() }
            }
        }
    }

    // MARK: - Actions

    @objc private func overlayTapped() {
        dismiss()
    }

    @objc private func closeTapped() {
        dismiss()
    }

    @objc private func actionButtonTapped(_ sender: UIButton) {
        guard let notification = notification else { return }

        // Find action by button tag
        if let action = notification.actions.first(where: { $0.action.hashValue == sender.tag }) {
            onActionSelected?(action)
        }
    }

    // MARK: - Animation (matches RN slide from bottom)

    private func animateIn() {
        // Animate from initial state (set in viewWillAppear)
        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseOut, animations: {
            self.containerView.transform = .identity
            self.overlayView.alpha = 1
        })
    }

    func dismiss() {
        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseIn, animations: {
            self.containerView.transform = CGAffineTransform(translationX: 0, y: self.containerView.frame.height)
            self.overlayView.alpha = 0
        }, completion: { _ in
            self.dismiss(animated: false)
        })
    }
}
