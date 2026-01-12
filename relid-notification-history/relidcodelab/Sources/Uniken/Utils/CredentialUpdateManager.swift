//
//  CredentialUpdateManager.swift
//  relidcodelab
//
//  Purpose: Track available credentials for update (Password, etc.)
//  Used by MenuViewController to show/hide update options
//

import Foundation

/// Credential Update Manager - Tracks available credentials for update
/// Shared state between DashboardViewController and MenuViewController
class CredentialUpdateManager {

    // MARK: - Singleton

    static let shared = CredentialUpdateManager()

    private init() {}

    // MARK: - Properties

    /// Available credentials that can be updated (e.g., ["Password"])
    /// Populated by onCredentialsAvailableForUpdate callback
    private(set) var availableCredentials: [String] = []

    // MARK: - Methods

    /// Update available credentials from SDK callback
    func setAvailableCredentials(_ credentials: [String]) {
        print("CredentialUpdateManager - Setting available credentials: \(credentials)")
        self.availableCredentials = credentials
    }

    /// Check if password update is available
    var isPasswordUpdateAvailable: Bool {
        return availableCredentials.contains("Password")
    }

    /// Clear credentials (on logout)
    func clear() {
        print("CredentialUpdateManager - Clearing credentials")
        availableCredentials = []
    }
}
