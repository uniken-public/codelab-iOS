//
//  AppCoordinator.swift
//  relidcodelab
//
//  Purpose: Simple navigation coordinator for tutorial screens
//  Architecture: Singleton pattern, closure-based navigation (simple, no Combine)
//

import UIKit
import RELID

/// AppCoordinator - Simple navigation coordinator
/// Mirrors: AppNavigator.tsx + NavigationService.ts functionality
class AppCoordinator {

    // MARK: - Singleton

    static let shared = AppCoordinator()

    // MARK: - Properties

    private weak var navigationController: UINavigationController?
    private let storyboard = UIStoryboard(name: "Main", bundle: nil)

    private init() {}

    // MARK: - Configuration

    /// Configure coordinator with navigation controller
    /// Should be called from SceneDelegate
    /// - Parameter navigationController: Root navigation controller
    func configure(with navigationController: UINavigationController) {
        self.navigationController = navigationController
        setupGlobalCallbackNavigation()
    }

    /// Start navigation flow
    func start() {
        showTutorialHome()
    }

    // MARK: - Navigation Methods

    /// Navigate to TutorialHome screen
    func showTutorialHome() {
        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "TutorialHomeViewController"
        ) as? TutorialHomeViewController else {
            print("AppCoordinator: Failed to instantiate TutorialHomeViewController")
            return
        }

        // Reset to home (RN: initialRouteName)
        navigationController?.setViewControllers([vc], animated: false)
    }

    /// Navigate to TutorialError screen
    /// - Parameters:
    ///   - shortErrorCode: Short error code
    ///   - longErrorCode: Long error code
    ///   - errorString: Error message
    func showTutorialError(shortErrorCode: Int, longErrorCode: Int, errorString: String) {
        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "TutorialErrorViewController"
        ) as? TutorialErrorViewController else {
            print("AppCoordinator: Failed to instantiate TutorialErrorViewController")
            return
        }

        // Pass parameters (RN: route.params)
        vc.shortErrorCode = shortErrorCode
        vc.longErrorCode = longErrorCode
        vc.errorString = errorString

        // Push to stack (RN: navigation.navigate)
        navigationController?.pushViewController(vc, animated: true)
    }

    /// Navigate to TutorialSuccess screen
    /// - Parameters:
    ///   - statusCode: Response status code
    ///   - statusMessage: Response status message
    ///   - sessionId: Session ID
    ///   - sessionType: Session type
    func showTutorialSuccess(statusCode: Int, statusMessage: String, sessionId: String, sessionType: Int) {
        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "TutorialSuccessViewController"
        ) as? TutorialSuccessViewController else {
            print("AppCoordinator: Failed to instantiate TutorialSuccessViewController")
            return
        }

        // Pass parameters (RN: route.params)
        vc.statusCode = statusCode
        vc.statusMessage = statusMessage
        vc.sessionId = sessionId
        vc.sessionType = sessionType

        // Push to stack (RN: navigation.navigate)
        navigationController?.pushViewController(vc, animated: true)
    }

    /// Navigate to SecurityExit screen (MTD-SPECIFIC!)
    /// iOS-compliant exit screen for critical security threats
    /// RN equivalent: NavigationService.reset('SecurityExit')
    func showSecurityExit() {
        guard let vc = storyboard.instantiateViewController(
            withIdentifier: "SecurityExitViewController"
        ) as? SecurityExitViewController else {
            print("AppCoordinator: Failed to instantiate SecurityExitViewController")
            return
        }

        // Reset stack to SecurityExit only (RN: navigation.reset)
        // Cannot go back from this screen
        navigationController?.setViewControllers([vc], animated: true)
    }

    // MARK: - Global Callback Navigation

    /// Setup global SDK callback navigation
    /// Registers onInitialized handler to navigate to success screen
    private func setupGlobalCallbackNavigation() {
        // Register global onInitialized handler
        RDNADelegateManager.shared.onInitialized = { [weak self] response in
            print("AppCoordinator - Global onInitialized handler called")
            print("Session ID: \(response.sessionInfo.sessionID)")
            print("Session Type: \(response.sessionInfo.sessionType.rawValue)")
            print("Status Code: \(response.status.statusCode)")

            self?.showTutorialSuccess(
                statusCode: Int(response.status.statusCode),
                statusMessage: response.status.statusMessage,
                sessionId: response.sessionInfo.sessionID,
                sessionType: Int(response.sessionInfo.sessionType.rawValue)
            )
        }
    }

    // MARK: - Utility Methods

    /// Check if navigation is ready
    func isReady() -> Bool {
        return navigationController != nil
    }

    /// Get current view controller
    /// RN equivalent: navigationRef.getCurrentRoute()
    func getCurrentViewController() -> UIViewController? {
        return navigationController?.topViewController
    }
}
