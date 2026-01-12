//
//  SessionManager.swift
//  relidcodelab
//
//  Transformed from: reactnative/relid-MFA-session-management/src/uniken/SessionContext/SessionContext.tsx
//  Purpose: Global session state management with timeout alert presentation
//  Architecture: Singleton pattern with simple closure-based callbacks
//
//  Session Management Flow:
//  1. User logged in → Dashboard
//  2. Idle for N minutes → onSessionTimeOutNotification triggered
//  3. SessionManager shows SessionAlertViewController (can extend)
//  4. User clicks "Extend" → extendSessionIdleTimeout() called
//  5. onSessionExtensionResponse triggered → Update UI or dismiss
//
//  Two Types of Session Events:
//  - Hard Timeout (onSessionTimeout): Session expired, user must acknowledge
//  - Idle Timeout (onSessionTimeOutNotification): Warning, user can extend
//

import Foundation
import UIKit
import RELID

/// SessionManager - Global session timeout management
/// Manages session timeout alerts and extension requests
class SessionManager {

    // MARK: - Singleton

    static let shared = SessionManager()

    private init() {}

    // MARK: - Properties

    /// Currently presented alert view controller
    private weak var presentedAlert: SessionAlertViewController?

    /// Processing state for extension request
    private var isProcessingExtension = false

    /// Stores the current operation type to avoid conflicts
    private var currentOperation: Operation = .none

    /// Operation types
    private enum Operation {
        case none
        case extending
    }

    // MARK: - Setup

    /// Register session event handlers with RDNADelegateManager
    /// Call this once during app initialization (e.g., in AppDelegate or SceneDelegate)
    func setupSessionHandlers() {
        print("SessionManager - Setting up session event handlers")

        let delegateManager = RDNADelegateManager.shared

        // Register hard timeout handler
        delegateManager.onSessionTimeout = { [weak self] message in
            print("SessionManager - Hard session timeout received")
            self?.handleHardTimeout(message: message)
        }

        // Register idle timeout notification handler
        delegateManager.onSessionTimeOutNotification = { [weak self] userID, message, timeLeft, canExtend, info in
            print("SessionManager - Idle timeout notification received:")
            print("  UserID: \(userID)")
            print("  Time left: \(timeLeft)s")
            print("  Can extend: \(canExtend == 1)")
            self?.handleIdleTimeoutNotification(
                userID: userID,
                message: message,
                timeLeftInSeconds: timeLeft,
                sessionCanBeExtended: canExtend,
                info: info
            )
        }

        // Register session extension response handler
        delegateManager.onSessionExtensionResponse = { [weak self] userID, info, status, error in
            print("SessionManager - Session extension response received:")
            print("  Status: \(status.statusCode) - \(status.statusMessage)")
            print("  Error: \(error.longErrorCode) - \(error.errorString)")
            self?.handleSessionExtensionResponse(
                userID: userID,
                info: info,
                status: status,
                error: error
            )
        }

        print("SessionManager - Session event handlers registered")
    }

    // MARK: - Event Handlers

    /// Handle hard session timeout (mandatory, cannot extend)
    /// - Parameter message: Timeout message from SDK
    private func handleHardTimeout(message: String) {
        print("SessionManager - Handling hard timeout")

        // Reset state
        isProcessingExtension = false
        currentOperation = .none

        // Dismiss any existing alert first
        dismissAlert {
            // Show hard timeout alert (only OK button)
            self.showTimeoutAlert(
                type: .hardTimeout,
                message: message,
                timeLeftInSeconds: nil,
                canExtend: false
            )
        }
    }

    /// Handle idle session timeout notification (warning, can extend)
    /// - Parameters:
    ///   - userID: Current user ID
    ///   - message: Warning message from SDK
    ///   - timeLeftInSeconds: Time remaining before timeout
    ///   - sessionCanBeExtended: 1 if extension allowed, 0 otherwise
    ///   - info: General session info
    private func handleIdleTimeoutNotification(
        userID: String,
        message: String,
        timeLeftInSeconds: Int,
        sessionCanBeExtended: Int,
        info: RDNAGeneralInfo
    ) {
        print("SessionManager - Handling idle timeout notification")

        // Reset state
        isProcessingExtension = false
        currentOperation = .none

        let canExtend = sessionCanBeExtended == 1

        // Show idle timeout alert (with extend button if allowed)
        showTimeoutAlert(
            type: .idleTimeout,
            message: message,
            timeLeftInSeconds: timeLeftInSeconds,
            canExtend: canExtend
        )
    }

    /// Handle session extension response
    /// - Parameters:
    ///   - userID: Current user ID
    ///   - info: General session info
    ///   - status: Request status
    ///   - error: Error info
    private func handleSessionExtensionResponse(
        userID: String,
        info: RDNAGeneralInfo,
        status: RDNARequestStatus,
        error: RDNAError
    ) {
        // Only process if we're currently extending
        guard currentOperation == .extending else {
            print("SessionManager - Extension response received but no extend operation in progress, ignoring")
            return
        }

        let isSuccess = error.longErrorCode == 0 && status.statusCode == 100

        if isSuccess {
            print("SessionManager - Session extension successful")
            // Dismiss alert on success
            dismissAlert()
        } else {
            print("SessionManager - Session extension failed:")
            print("  Status: \(status.statusCode) - \(status.statusMessage)")
            print("  Error: \(error.longErrorCode) - \(error.errorString)")

            // Show error alert
            let errorMessage = error.longErrorCode != 0 ? error.errorString : status.statusMessage
            showErrorAlert(
                title: "Extension Failed",
                message: "Failed to extend session:\n\(errorMessage)"
            )

            // Update alert state
            presentedAlert?.setProcessing(false)
            isProcessingExtension = false
            currentOperation = .none
        }
    }

    // MARK: - Alert Presentation

    /// Alert types
    private enum AlertType {
        case hardTimeout    // Session expired (mandatory)
        case idleTimeout    // Session expiring (can extend)
    }

    /// Show session timeout alert
    /// - Parameters:
    ///   - type: Alert type (hard or idle timeout)
    ///   - message: Message to display
    ///   - timeLeftInSeconds: Time remaining (for idle timeout)
    ///   - canExtend: Whether session can be extended
    private func showTimeoutAlert(
        type: AlertType,
        message: String,
        timeLeftInSeconds: Int?,
        canExtend: Bool
    ) {
        // Ensure we're on main thread
        guard Thread.isMainThread else {
            DispatchQueue.main.async {
                self.showTimeoutAlert(
                    type: type,
                    message: message,
                    timeLeftInSeconds: timeLeftInSeconds,
                    canExtend: canExtend
                )
            }
            return
        }

        // Get storyboard and instantiate alert
        // Note: Using separate SessionAlert.storyboard to avoid ID conflicts
        guard let storyboard = UIStoryboard(name: "SessionAlert", bundle: nil).instantiateViewController(
            withIdentifier: "SessionAlertViewController"
        ) as? SessionAlertViewController else {
            print("SessionManager - ERROR: Could not instantiate SessionAlertViewController from SessionAlert.storyboard")
            return
        }

        // Configure alert
        storyboard.configure(
            type: type == .hardTimeout ? .hardTimeout : .idleTimeout,
            message: message,
            timeLeftInSeconds: timeLeftInSeconds ?? 0,
            canExtend: canExtend,
            onExtend: { [weak self] in
                self?.handleExtendSession()
            },
            onDismiss: { [weak self] in
                self?.handleDismissAlert(isHardTimeout: type == .hardTimeout)
            }
        )

        // Present modally
        if let topViewController = getTopViewController() {
            storyboard.modalPresentationStyle = .overFullScreen
            storyboard.modalTransitionStyle = .crossDissolve
            topViewController.present(storyboard, animated: true)
            presentedAlert = storyboard

            print("SessionManager - Session alert presented")
        } else {
            print("SessionManager - ERROR: No top view controller to present alert")
        }
    }

    /// Handle extend session button tap
    private func handleExtendSession() {
        print("SessionManager - User chose to extend session")

        // Prevent duplicate requests
        guard currentOperation == .none else {
            print("SessionManager - Operation already in progress, ignoring extend request")
            return
        }

        // Update state
        isProcessingExtension = true
        currentOperation = .extending
        presentedAlert?.setProcessing(true)

        // Call SDK method
        let error = RDNAService.shared.extendSessionIdleTimeout()

        if error.longErrorCode != 0 {
            // Immediate error (not the extension result itself)
            print("SessionManager - Session extension API call failed immediately")
            showErrorAlert(
                title: "Extension Failed",
                message: "Failed to extend session:\n\(error.errorString)\n\nError Code: \(error.longErrorCode)"
            )

            // Reset state
            presentedAlert?.setProcessing(false)
            isProcessingExtension = false
            currentOperation = .none
        }
        // else: Wait for onSessionExtensionResponse callback
    }

    /// Handle dismiss alert button tap
    /// - Parameter isHardTimeout: Whether this is a hard timeout (navigate to home)
    private func handleDismissAlert(isHardTimeout: Bool) {
        print("SessionManager - User dismissed session alert")

        dismissAlert {
            if isHardTimeout {
                // For hard timeout, navigate back to home screen
                print("SessionManager - Hard timeout dismissed, navigating to home")
                self.navigateToHome()
            } else {
                // For idle timeout, just dismiss - user chose to let session expire
                print("SessionManager - Idle timeout dismissed, user chose to let session expire")
            }
        }
    }

    /// Dismiss currently presented alert
    /// - Parameter completion: Completion handler
    private func dismissAlert(completion: (() -> Void)? = nil) {
        guard let alert = presentedAlert else {
            completion?()
            return
        }

        // Ensure main thread
        guard Thread.isMainThread else {
            DispatchQueue.main.async {
                self.dismissAlert(completion: completion)
            }
            return
        }

        alert.dismiss(animated: true) {
            self.presentedAlert = nil
            self.isProcessingExtension = false
            self.currentOperation = .none
            completion?()
        }
    }

    // MARK: - Helper Methods

    /// Get the topmost view controller
    /// - Returns: Top view controller or nil
    private func getTopViewController() -> UIViewController? {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first(where: { $0.isKeyWindow }),
              let rootViewController = window.rootViewController else {
            return nil
        }

        return getTopViewController(from: rootViewController)
    }

    /// Recursively find the topmost view controller
    /// - Parameter viewController: Starting view controller
    /// - Returns: Top view controller
    private func getTopViewController(from viewController: UIViewController) -> UIViewController {
        if let presented = viewController.presentedViewController {
            return getTopViewController(from: presented)
        }

        if let navigationController = viewController as? UINavigationController,
           let visible = navigationController.visibleViewController {
            return getTopViewController(from: visible)
        }

        if let tabBarController = viewController as? UITabBarController,
           let selected = tabBarController.selectedViewController {
            return getTopViewController(from: selected)
        }

        return viewController
    }

    /// Navigate to home screen
    private func navigateToHome() {
        DispatchQueue.main.async {
            // Use AppCoordinator to navigate to home
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first(where: { $0.isKeyWindow }),
               let navigationController = window.rootViewController as? UINavigationController {

                // Reset to TutorialHome
                AppCoordinator.shared.configure(with: navigationController)
                AppCoordinator.shared.showTutorialHome()

                print("SessionManager - Navigated to TutorialHome")
            }
        }
    }

    /// Show error alert
    /// - Parameters:
    ///   - title: Alert title
    ///   - message: Alert message
    private func showErrorAlert(title: String, message: String) {
        DispatchQueue.main.async {
            guard let topViewController = self.getTopViewController() else { return }

            let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            topViewController.present(alert, animated: true)
        }
    }
}
