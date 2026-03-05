//
//  LanguageStorage.swift
//  relidcodelab
//
//  Transformed from: reactnative/relid-internationalization/src/tutorial/utils/languageStorage.ts
//  Purpose: UserDefaults persistence for language preference
//  Architecture: Simple static utility class
//

import Foundation

/// LanguageStorage - Persistent storage for language preference
/// Transformed from AsyncStorage in React Native to UserDefaults in iOS
class LanguageStorage {

    // MARK: - Storage Key

    /// UserDefaults key for language preference
    /// Matches React Native: "@app_language_preference"
    private static let storageKey = "app_language_preference"

    // MARK: - Public Methods

    /// Save language preference to UserDefaults
    /// - Parameter languageCode: Full locale code to save (e.g., "en-US", "ar-SA")
    static func save(_ languageCode: String) {
        print("LanguageStorage - Saving language: \(languageCode)")
        UserDefaults.standard.set(languageCode, forKey: storageKey)
        UserDefaults.standard.synchronize() // Force immediate write
    }

    /// Load language preference from UserDefaults
    /// - Returns: Saved language code, or nil if not found
    static func load() -> String? {
        let savedLanguage = UserDefaults.standard.string(forKey: storageKey)
        if let language = savedLanguage {
            print("LanguageStorage - Loaded language: \(language)")
        } else {
            print("LanguageStorage - No saved language found")
        }
        return savedLanguage
    }

    /// Clear language preference from UserDefaults
    static func clear() {
        print("LanguageStorage - Clearing language preference")
        UserDefaults.standard.removeObject(forKey: storageKey)
        UserDefaults.standard.synchronize()
    }
}
