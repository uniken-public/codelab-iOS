//
//  SecurityExitViewController.swift
//  relidcodelab
//
//  Transformed from: reactnative/relid-MTD/src/tutorial/screens/tutorial/SecurityExitScreen.tsx
//  Purpose: iOS-compliant security exit screen (HIG-compliant - app cannot self-terminate)
//  Architecture: Simple ViewController, cannot be dismissed
//

import UIKit

/// SecurityExitViewController - iOS-compliant exit screen for security threats
/// Mirrors: SecurityExitScreen functionality from React Native
class SecurityExitViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var instructionsLabel: UILabel!

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        blockBackButton()
    }

    // MARK: - Setup

    private func setupUI() {
        // Red background (security warning)
        view.backgroundColor = UIColor(hex: "#dc2626")  // Red

        // Icon
        iconImageView.image = UIImage(systemName: "exclamationmark.triangle.fill")
        iconImageView.tintColor = .white
        iconImageView.contentMode = .scaleAspectFit

        // Title
        titleLabel.text = "Security Threat Detected"
        titleLabel.textColor = .white
        titleLabel.font = UIFont.boldSystemFont(ofSize: 28)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0

        // Message
        messageLabel.text = "Critical security threats were detected.\nThe application must close for your safety."
        messageLabel.textColor = .white
        messageLabel.font = UIFont.systemFont(ofSize: 18)
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0

        // Platform-specific instructions
        instructionsLabel.text = """
        How to close this app on iOS:

        1. Swipe up from the bottom of the screen and pause in the middle (or double-click the Home button on older devices)

        2. Swipe left or right to find this app

        3. Swipe up on the app preview to close it
        """
        instructionsLabel.textColor = .white
        instructionsLabel.font = UIFont.systemFont(ofSize: 16)
        instructionsLabel.textAlignment = .left
        instructionsLabel.numberOfLines = 0
    }

    // MARK: - Navigation Blocking

    private func blockBackButton() {
        // Disable interactive pop gesture (swipe back)
        navigationController?.interactivePopGestureRecognizer?.isEnabled = false

        // Hide navigation bar
        navigationController?.setNavigationBarHidden(true, animated: false)
    }

    // Block any attempt to dismiss
    override var modalPresentationStyle: UIModalPresentationStyle {
        get { .fullScreen }
        set {}
    }
}
