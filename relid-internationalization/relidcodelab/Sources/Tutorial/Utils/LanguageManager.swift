//
//  LanguageManager.swift
//  relidcodelab
//
//  Transformed from: reactnative/relid-internationalization/src/tutorial/context/LanguageContext.tsx
//  Purpose: Centralized language state management for internationalization
//  Architecture: Singleton pattern with NotificationCenter for state updates
//

import Foundation
import RELID

/// Language model representing a supported language
/// Transformed from: src/tutorial/types/language.ts
struct Language: Codable, Equatable {
    let lang: String              // Full locale code: "en-US", "hi-IN", "ar-SA"
    let displayText: String        // English display name: "English", "Hindi", "Arabic"
    let nativeName: String         // Native script name: "English", "हिन्दी", "العربية"
    let direction: Int             // 0 = LTR, 1 = RTL
    let isRTL: Bool               // Helper flag for RTL detection

    /// Computed property for RDNALanguageDirection
    var languageDirection: RDNALanguageDirection {
        return direction == 1 ? .LOCALE_RTL : .LOCALE_LTR
    }

    /// Short locale code (e.g., "en-US" → "en")
    var shortCode: String {
        return String(lang.prefix(2))
    }
}

/// LanguageManager - Centralized language state management
/// Singleton that manages current language, supported languages, and SDK interactions
class LanguageManager {

    // MARK: - Singleton

    static let shared = LanguageManager()

    // MARK: - Notification Names

    /// Posted when language state changes (current language or supported languages)
    static let languageDidChangeNotification = Notification.Name("LanguageManagerDidChangeLanguage")

    /// Posted when language change fails
    static let languageChangeFailedNotification = Notification.Name("LanguageManagerChangeLanguageFailed")

    // MARK: - Properties

    /// Current selected language
    private(set) var currentLanguage: Language {
        didSet {
            postLanguageDidChangeNotification()
        }
    }

    /// All supported languages (from SDK after initialization)
    private(set) var supportedLanguages: [Language] {
        didSet {
            postLanguageDidChangeNotification()
        }
    }

    /// Loading state for language operations
    private(set) var isLoading: Bool = false

    // MARK: - Initialization

    private init() {
        // Set default language (English)
        self.currentLanguage = LanguageConfig.defaultLanguage
        self.supportedLanguages = LanguageConfig.defaultSupportedLanguages

        // Load saved language preference
        if let savedLangCode = LanguageStorage.load() {
            if let savedLanguage = LanguageConfig.getLanguage(byCode: savedLangCode, from: supportedLanguages) {
                self.currentLanguage = savedLanguage
                print("LanguageManager - Loaded saved language: \(savedLanguage.displayText)")
            }
        }

        // Register for SDK language response callback
        registerForSDKCallbacks()
    }

    // MARK: - Public Methods

    /// Select language BEFORE SDK initialization
    /// Only updates local state, does NOT call SDK API
    /// Use this in TutorialHomeViewController (pre-initialization)
    /// - Parameter language: Language to select
    func selectLanguage(_ language: Language) {
        print("LanguageManager - Selecting language (pre-init): \(language.displayText)")

        // Update local state
        self.currentLanguage = language

        // Save to persistent storage
        LanguageStorage.save(language.lang)

        print("LanguageManager - Language selected. Will be passed to SDK during initialization.")

        // Note: Notification is posted automatically via currentLanguage didSet observer
    }

    /// Change language dynamically AFTER SDK initialization
    /// Calls SDK setSDKLanguage() and awaits onSetLanguageResponse callback
    /// Use this in MenuViewController (post-initialization)
    /// - Parameter language: Language to switch to
    func changeLanguage(_ language: Language) {
        print("LanguageManager - Changing language (post-init): \(language.displayText)")

        isLoading = true

        // Call SDK setSDKLanguage
        let error = RDNAService.shared.setSDKLanguage(language.lang, direction: language.languageDirection)

        if error.longErrorCode != 0 {
            // Immediate error (before callback)
            print("LanguageManager - setSDKLanguage failed immediately: \(error.errorString)")
            isLoading = false
            postLanguageChangeFailedNotification(error: error.errorString)
        } else {
            print("LanguageManager - setSDKLanguage called successfully, awaiting callback")
            // Success will come via onSetLanguageResponse callback
        }
    }

    /// Update language state from SDK initialization response
    /// Called after SDK initialize() completes successfully
    /// - Parameters:
    ///   - sdkLanguages: Supported languages array from SDK
    ///   - selectedLanguageCode: Currently selected language code from SDK
    func updateFromSDKInitialization(sdkLanguages: [RDNASupportedLanguage], selectedLanguageCode: String) {
        print("LanguageManager - Updating from SDK initialization")
        print("  SDK Languages count: \(sdkLanguages.count)")
        print("  Selected: \(selectedLanguageCode)")

        // Convert SDK languages to app Language model
        let convertedLanguages = sdkLanguages.map { sdkLang in
            LanguageConfig.convertSDKLanguage(sdkLang)
        }

        // Update supported languages
        self.supportedLanguages = convertedLanguages

        // Update current language to match SDK selection
        if let matchedLanguage = LanguageConfig.getLanguage(byCode: selectedLanguageCode, from: convertedLanguages) {
            self.currentLanguage = matchedLanguage

            // Save to persistent storage
            LanguageStorage.save(matchedLanguage.lang)

            print("LanguageManager - Synced with SDK: \(matchedLanguage.displayText)")
        } else {
            print("LanguageManager - ⚠️ SDK language not found in supported list: \(selectedLanguageCode)")
        }

        // Note: Notifications are posted automatically via property didSet observers
    }

    // MARK: - Private Methods

    /// Register for SDK language response callbacks
    private func registerForSDKCallbacks() {
        RDNADelegateManager.shared.onSetLanguageResponse = { [weak self] localeCode, localeName, languageDirection, supportedLanguages, appMessages, status, error in
            self?.handleSetLanguageResponse(
                localeCode: localeCode,
                localeName: localeName,
                languageDirection: languageDirection,
                supportedLanguages: supportedLanguages,
                appMessages: appMessages,
                status: status,
                error: error
            )
        }
    }

    /// Handle SDK language response callback
    private func handleSetLanguageResponse(
        localeCode: String,
        localeName: String,
        languageDirection: RDNALanguageDirection,
        supportedLanguages: [RDNASupportedLanguage],
        appMessages: [String: String],
        status: RDNARequestStatus,
        error: RDNAError
    ) {
        print("LanguageManager - Received onSetLanguageResponse")
        print("  Status Code: \(status.statusCode)")
        print("  Error Code: \(error.longErrorCode)")

        isLoading = false

        // Check for errors
        if error.longErrorCode != 0 {
            print("LanguageManager - Language change failed: \(error.errorString)")
            postLanguageChangeFailedNotification(error: error.errorString)
            return
        }

        // Check status code (100 or 0 = success)
        guard status.statusCode == 100 || status.statusCode == 0 else {
            print("LanguageManager - Language change failed with status: \(status.statusCode)")
            postLanguageChangeFailedNotification(error: status.statusMessage ?? "Unknown error")
            return
        }

        // Success! Update state
        print("LanguageManager - Language change successful!")

        // Convert SDK languages to app model
        let convertedLanguages = supportedLanguages.map { sdkLang in
            LanguageConfig.convertSDKLanguage(sdkLang)
        }

        // Update supported languages
        self.supportedLanguages = convertedLanguages

        // Update current language
        if let newLanguage = LanguageConfig.getLanguage(byCode: localeCode, from: convertedLanguages) {
            self.currentLanguage = newLanguage

            // Persist to storage
            LanguageStorage.save(newLanguage.lang)

            print("LanguageManager - Updated to: \(newLanguage.displayText) (\(newLanguage.lang))")
        } else {
            print("LanguageManager - ⚠️ New language not found in supported list: \(localeCode)")
        }

        // Log app messages (for debugging)
        if !appMessages.isEmpty {
            print("LanguageManager - Received \(appMessages.count) app messages")
        }

        // Note: Notification is posted automatically via currentLanguage didSet observer
    }

    /// Post notification that language state changed
    private func postLanguageDidChangeNotification() {
        NotificationCenter.default.post(
            name: LanguageManager.languageDidChangeNotification,
            object: self,
            userInfo: [
                "currentLanguage": currentLanguage,
                "supportedLanguages": supportedLanguages
            ]
        )
    }

    /// Post notification that language change failed
    private func postLanguageChangeFailedNotification(error: String) {
        NotificationCenter.default.post(
            name: LanguageManager.languageChangeFailedNotification,
            object: self,
            userInfo: ["error": error]
        )
    }
}

// MARK: - Convenience Extensions

extension LanguageManager {

    /// Get language by locale code
    func getLanguage(byCode code: String) -> Language? {
        return LanguageConfig.getLanguage(byCode: code, from: supportedLanguages)
    }

    /// Check if a language code is supported
    func isLanguageSupported(_ code: String) -> Bool {
        return getLanguage(byCode: code) != nil
    }
}
