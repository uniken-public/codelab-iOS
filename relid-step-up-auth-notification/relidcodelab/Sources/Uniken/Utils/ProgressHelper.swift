//
//  ProgressHelper.swift
//  relidcodelab
//
//  Purpose: Format progress messages from initialization status
//

import Foundation
import RELID

/// Progress Helper - Formats initialization progress messages
class ProgressHelper {

    /// Get user-friendly progress message from RDNAInitProgressStatus
    /// Transformed from: getProgressMessage() in progressHelper.ts
    /// - Parameter status: RDNAInitProgressStatus from SDK
    /// - Returns: Formatted progress message
    static func getProgressMessage(from status: RDNAInitProgressStatus) -> String {

        // Check for failed status first
        if status.initializeStatus == .INIT_FAILED {
            return "Initialization failed - Please check logs"
        }

        // Primary message based on initializeStatus
        var primaryMessage = ""
        switch status.initializeStatus {
        case .STARTED:
            primaryMessage = "RDNA initialization started..."
        case .COMPLETED:
            primaryMessage = "RDNA initialization completed!"
        case .NOT_STARTED:
            primaryMessage = "Waiting to start initialization..."
        case .NOT_APPLICABLE:
            primaryMessage = "Initialization not required"
        case .INIT_FAILED:
            primaryMessage = "Initialization failed"
        @unknown default:
            primaryMessage = "Initialization: \(getStatusText(status.initializeStatus))"
        }

        // Build detailed status for threat checks
        var threatChecks: [String] = []

        if status.systemThreatCheckStatus != .NOT_APPLICABLE {
            threatChecks.append("System Threat Checks: \(getStatusText(status.systemThreatCheckStatus))")
        }

        if status.appThreatCheckStatus != .NOT_APPLICABLE {
            threatChecks.append("App Threat Checks: \(getStatusText(status.appThreatCheckStatus))")
        }

        if status.networkThreatCheckStatus != .NOT_APPLICABLE {
            threatChecks.append("Network Threat Checks: \(getStatusText(status.networkThreatCheckStatus))")
        }

        // Combine primary message with threat check details
        if !threatChecks.isEmpty {
            return "\(primaryMessage)\n\(threatChecks.joined(separator: " • "))"
        }

        return primaryMessage
    }

    /// Get user-friendly text for RDNAInitState enum
    /// - Parameter status: RDNAInitState enum value
    /// - Returns: User-friendly status text
    private static func getStatusText(_ status: RDNAInitState) -> String {
        switch status {
        case .STARTED:
            return "In Progress"
        case .COMPLETED:
            return "Completed"
        case .NOT_STARTED:
            return "Pending"
        case .NOT_APPLICABLE:
            return "Not Required"
        case .INIT_FAILED:
            return "Failed"
        @unknown default:
            return "Unknown"
        }
    }
}
