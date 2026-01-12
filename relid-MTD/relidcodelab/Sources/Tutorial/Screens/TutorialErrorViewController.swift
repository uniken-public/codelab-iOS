//
//  TutorialErrorViewController.swift
//  relidcodelab
//
//  Purpose: Display initialization error details with error codes and troubleshooting
//  Architecture: Simple ViewController, display-only (no SDK calls)
//

import UIKit

/// TutorialErrorViewController - Error result screen
/// Mirrors: TutorialErrorScreen.tsx functionality
class TutorialErrorViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var shortErrorCodeLabel: UILabel!
    @IBOutlet weak var longErrorCodeLabel: UILabel!
    @IBOutlet weak var errorDescriptionLabel: UILabel!

    // MARK: - Properties (from RN route.params)

    var shortErrorCode: Int = 0
    var longErrorCode: Int = 0
    var errorString: String = ""

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        displayErrorDetails()
    }

    // MARK: - Setup

    private func setupUI() {
        // Match RN styles - Error theme (red)
        view.backgroundColor = UIColor(hex: "#f8fafc")

        // Monospace font for error codes (RN: line 213)
        if #available(iOS 13.0, *) {
            shortErrorCodeLabel?.font = UIFont.monospacedSystemFont(ofSize: 16, weight: .semibold)
            longErrorCodeLabel?.font = UIFont.monospacedSystemFont(ofSize: 16, weight: .semibold)
        } else {
            shortErrorCodeLabel?.font = UIFont(name: "Courier", size: 16)
            longErrorCodeLabel?.font = UIFont(name: "Courier", size: 16)
        }
    }

    private func displayErrorDetails() {
        // Display error information (RN: lines 22-24, 46)
        shortErrorCodeLabel?.text = "\(shortErrorCode)"
        longErrorCodeLabel?.text = "\(longErrorCode)"
        errorDescriptionLabel?.text = errorString
    }
}
