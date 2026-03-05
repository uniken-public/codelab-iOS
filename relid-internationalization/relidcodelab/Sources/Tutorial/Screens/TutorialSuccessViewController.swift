//
//  TutorialSuccessViewController.swift
//  relidcodelab
//
//  Purpose: Display successful initialization with session details
//  Architecture: Simple ViewController, display-only (no SDK calls)
//

import UIKit
import RELID

/// TutorialSuccessViewController - Success result screen
/// Mirrors: TutorialSuccessScreen.tsx functionality
class TutorialSuccessViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var statusCodeLabel: UILabel!
    @IBOutlet weak var sessionTypeLabel: UILabel!
    @IBOutlet weak var sessionIdLabel: UILabel!

    // MARK: - Properties (from RN route.params)

    var statusCode: Int = 0
    var statusMessage: String = ""
    var sessionId: String = ""
    var sessionType: Int = 0

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        displaySessionDetails()
    }

    // MARK: - Setup

    private func setupUI() {
        // Match RN styles - Success theme (green)
        view.backgroundColor = UIColor(hex: "#f8fafc")

        // Monospace font for session ID and codes (RN: lines 244, 263, 276)
        if #available(iOS 13.0, *) {
            statusCodeLabel?.font = UIFont.monospacedSystemFont(ofSize: 16, weight: .regular)
            sessionTypeLabel?.font = UIFont.monospacedSystemFont(ofSize: 16, weight: .semibold)
            sessionIdLabel?.font = UIFont.monospacedSystemFont(ofSize: 14, weight: .semibold)
        } else {
            statusCodeLabel?.font = UIFont(name: "Courier", size: 16)
            sessionTypeLabel?.font = UIFont(name: "Courier", size: 16)
            sessionIdLabel?.font = UIFont(name: "Courier", size: 14)
        }
    }

    private func displaySessionDetails() {
        // Display session information (RN: lines 22, 41, 76, 81, 88)
        statusCodeLabel?.text = "\(statusCode)"
        sessionTypeLabel?.text = getSessionTypeDescription(sessionType)
        sessionIdLabel?.text = formatSessionId(sessionId)
    }

    // MARK: - Helper Methods

    /// Get session type description
    /// Transformed from: getSessionTypeDescription() in RN (lines 24-31)
    /// - Parameter type: Session type number
    /// - Returns: Human-readable session type
    private func getSessionTypeDescription(_ type: Int) -> String {
        // RDNASessionType enum values (from SDK_TYPE_MAPPINGS.md)
        switch type {
        case 0:  // RDNA_APP_SESSION
            return "App Session"
        case 1:  // RDNA_USER_SESSION
            return "User Session"
        default:
            return "Session Type \(type)"
        }
    }

    /// Format session ID for readability
    /// Transformed from: formatSessionId() in RN (lines 33-39)
    /// - Parameter sessionIdParam: Full session ID
    /// - Returns: Formatted session ID
    private func formatSessionId(_ sessionIdParam: String) -> String {
        // Format session ID for better readability (RN: lines 35-37)
        if sessionIdParam.count > 16 {
            let start = sessionIdParam.prefix(8)
            let middle = sessionIdParam.dropFirst(8).prefix(8)
            let end = sessionIdParam.dropFirst(16).prefix(8)
            return "\(start)-\(middle)-\(end)..."
        }
        return sessionIdParam
    }
}
