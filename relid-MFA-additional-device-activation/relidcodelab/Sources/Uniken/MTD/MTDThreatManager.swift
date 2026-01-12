//
//  MTDThreatManager.swift
//  relidcodelab
//
//  Transformed from: reactnative/relid-MTD/src/uniken/MTDContext/MTDThreatContext.tsx
//  Purpose: Global threat detection state management
//  Architecture: Singleton pattern, manages threat modal and user decisions
//

import Foundation
import UIKit
import RELID

/// MTDThreatManager - Singleton for managing security threats
/// Mirrors: MTDThreatContext functionality from React Native
class MTDThreatManager {

    // MARK: - Singleton

    static let shared = MTDThreatManager()

    private init() {}

    // MARK: - Properties

    /// Currently detected threats
    private var currentThreats: [RDNAThreat] = []

    /// Is this a consent mode (user choice) or terminate mode (forced exit)?
    private var isConsentMode: Bool = false

    /// Track threat IDs for self-triggered exits to avoid duplicate dialogs
    private var pendingExitThreatIds: Set<Int32> = []

    /// Is the threat modal currently visible?
    private var isModalVisible: Bool = false

    /// Is processing user action (shows loading state)?
    private(set) var isProcessing: Bool = false

    /// Weak reference to the threat modal view controller
    private weak var threatModalVC: ThreatDetectionViewController?

    // MARK: - Setup

    /// Initialize MTD threat handlers
    /// Must be called early in app lifecycle (e.g., SceneDelegate)
    func setupThreatHandlers() {
        // Register for consent threats (user choice)
        RDNADelegateManager.shared.onUserConsentThreats = { [weak self] threats in
            self?.handleUserConsentThreats(threats)
        }

        // Register for terminate threats (forced exit)
        RDNADelegateManager.shared.onTerminateWithThreats = { [weak self] threats in
            self?.handleTerminateWithThreats(threats)
        }
    }

    // MARK: - Threat Handlers

    /// Handle non-critical threats requiring user consent
    /// Made internal for testing purposes
    func handleUserConsentThreats(_ threats: [RDNAThreat]) {
        print("MTDThreatManager - User consent threats detected: \(threats.count)")
        currentThreats = threats
        isConsentMode = true
        showThreatModal()
    }

    /// Handle critical threats requiring immediate termination
    /// Made internal for testing purposes
    func handleTerminateWithThreats(_ threats: [RDNAThreat]) {
        print("MTDThreatManager - Terminate with threats detected: \(threats.count)")

        // Check if these are self-triggered (user chose to exit in consent mode)
        let threatIds = Set(threats.map { $0.threatId })
        if !pendingExitThreatIds.isEmpty && threatIds == pendingExitThreatIds {
            // Self-triggered exit - go directly to exit screen without showing dialog
            print("MTDThreatManager - Self-triggered exit, proceeding directly")
            pendingExitThreatIds.removeAll()
            showSecurityExitScreen()
            return
        }

        // Genuinely new critical threats - show dialog
        currentThreats = threats
        isConsentMode = false
        showThreatModal()
    }

    // MARK: - Modal Management

    /// Show the threat detection modal
    private func showThreatModal() {
        guard !isModalVisible else {
            print("MTDThreatManager - Modal already visible, ignoring")
            return
        }

        isModalVisible = true

        // Find the topmost view controller to present from
        guard let topVC = getTopViewController() else {
            print("MTDThreatManager - ERROR: Could not find top view controller")
            return
        }

        // Create and present the threat modal
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let modalVC = storyboard.instantiateViewController(
            withIdentifier: "ThreatDetectionViewController"
        ) as? ThreatDetectionViewController else {
            print("MTDThreatManager - ERROR: Could not instantiate ThreatDetectionViewController")
            return
        }

        // Configure modal
        print("MTDThreatManager - Configuring modal with \(currentThreats.count) threats")
        for (index, threat) in currentThreats.enumerated() {
            print("  Threat \(index + 1): \(threat.threatName) - \(threat.threatCategory) - \(threat.threatSeverity)")
        }

        modalVC.threats = currentThreats
        modalVC.isConsentMode = isConsentMode
        modalVC.onProceed = { [weak self] in
            self?.handleProceed()
        }
        modalVC.onExit = { [weak self] in
            self?.handleExit()
        }

        // Present modally with no dismiss option
        modalVC.modalPresentationStyle = .fullScreen
        modalVC.isModalInPresentation = true

        threatModalVC = modalVC
        topVC.present(modalVC, animated: true)
    }

    /// Hide the threat detection modal
    private func hideModal(completion: (() -> Void)? = nil) {
        guard isModalVisible else {
            completion?()
            return
        }

        threatModalVC?.dismiss(animated: true) {
            self.isModalVisible = false
            self.threatModalVC = nil
            completion?()
        }
    }

    // MARK: - User Actions

    /// User chose to proceed despite threats (consent mode only)
    func handleProceed() {
        guard isConsentMode else {
            print("MTDThreatManager - ERROR: Proceed called in terminate mode")
            return
        }

        print("MTDThreatManager - User chose to proceed")
        isProcessing = true

        // Modify threats: shouldProceedWithThreats = true
        let modifiedThreats = currentThreats.map { threat -> RDNAThreat in
            threat.shouldProceedWithThreats = true
            threat.rememberActionForSession = true
            return threat
        }

        // Call SDK API
        let error = RDNAService.shared.takeActionOnThreats(modifiedThreats)

        if error.longErrorCode == 0 {
            print("MTDThreatManager - takeActionOnThreats SUCCESS")
            // Hide modal and continue
            hideModal {
                self.isProcessing = false
                self.currentThreats = []
                // Continue initialization flow - SDK will fire onInitialized
            }
        } else {
            print("MTDThreatManager - takeActionOnThreats ERROR: \(error.errorString)")
            isProcessing = false
            // Show error alert
            showErrorAlert(message: "Failed to process threat decision: \(error.errorString)")
        }
    }

    /// User chose to exit the application
    func handleExit() {
        print("MTDThreatManager - User chose to exit")
        isProcessing = true

        if isConsentMode {
            // Consent mode: Report decision to SDK first
            let modifiedThreats = currentThreats.map { threat -> RDNAThreat in
                threat.shouldProceedWithThreats = false
                threat.rememberActionForSession = true
                return threat
            }

            // Track threat IDs to detect self-triggered terminateWithThreats
            pendingExitThreatIds = Set(modifiedThreats.map { $0.threatId })

            // Call SDK API
            let error = RDNAService.shared.takeActionOnThreats(modifiedThreats)

            if error.longErrorCode == 0 {
                print("MTDThreatManager - takeActionOnThreats (exit) SUCCESS")
                // SDK will likely fire onTerminateWithThreats - we'll handle it there
                // But also exit directly just in case
                hideModal {
                    self.showSecurityExitScreen()
                }
            } else {
                print("MTDThreatManager - takeActionOnThreats (exit) ERROR: \(error.errorString)")
                isProcessing = false
                showErrorAlert(message: "Failed to process exit: \(error.errorString)")
            }
        } else {
            // Terminate mode: Exit immediately
            hideModal {
                self.showSecurityExitScreen()
            }
        }
    }

    // MARK: - Exit Handling

    /// Navigate to SecurityExitScreen
    /// iOS HIG-compliant exit (app cannot self-terminate)
    private func showSecurityExitScreen() {
        print("MTDThreatManager - Navigating to SecurityExitScreen")

        AppCoordinator.shared.showSecurityExit()

        // Reset state
        isProcessing = false
        currentThreats = []
        pendingExitThreatIds.removeAll()
    }

    // MARK: - Helpers

    /// Get the topmost view controller to present from
    private func getTopViewController() -> UIViewController? {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first(where: { $0.isKeyWindow }),
              let rootVC = window.rootViewController else {
            return nil
        }

        var topVC = rootVC
        while let presentedVC = topVC.presentedViewController {
            topVC = presentedVC
        }

        if let navVC = topVC as? UINavigationController {
            return navVC.visibleViewController
        }

        return topVC
    }

    /// Show error alert
    private func showErrorAlert(message: String) {
        guard let topVC = getTopViewController() else { return }

        let alert = UIAlertController(
            title: "Error",
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            self.isProcessing = false
        })
        topVC.present(alert, animated: true)
    }
}
