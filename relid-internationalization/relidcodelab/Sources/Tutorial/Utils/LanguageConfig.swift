//
//  LanguageConfig.swift
//  relidcodelab
//
//  Transformed from: reactnative/relid-internationalization/src/tutorial/utils/languageConfig.ts
//  Purpose: Language configuration, default languages, and conversion utilities
//  Architecture: Static utility class
//

import Foundation
import RELID

/// LanguageConfig - Configuration and utilities for language management
class LanguageConfig {

    // MARK: - Default Languages (Before SDK Initialization)

    /// Default supported languages shown before SDK initializes
    /// Matches React Native DEFAULT_SUPPORTED_LANGUAGES
    static let defaultSupportedLanguages: [Language] = [
        Language(
            lang: "en-US",
            displayText: "English",
            nativeName: "English",
            direction: 0,  // LTR
            isRTL: false
        ),
        Language(
            lang: "hi-IN",
            displayText: "Hindi",
            nativeName: "हिन्दी",  // Native Devanagari script
            direction: 0,  // LTR
            isRTL: false
        ),
        Language(
            lang: "ar-SA",
            displayText: "Arabic",
            nativeName: "العربية",  // Native Arabic script
            direction: 1,  // RTL
            isRTL: true
        ),
        Language(
            lang: "es-ES",
            displayText: "Spanish",
            nativeName: "Español",  // Native Spanish name
            direction: 0,  // LTR
            isRTL: false
        ),
        Language(
            lang: "fr-FR",
            displayText: "French",
            nativeName: "Français",  // Native French name
            direction: 0,  // LTR
            isRTL: false
        )
    ]

    /// Default language (English)
    /// Matches React Native DEFAULT_LANGUAGE
    static let defaultLanguage: Language = defaultSupportedLanguages[0]

    // MARK: - Native Language Names Map

    /// Map of language codes to native script names
    /// Used to display language names in their native script
    private static let nativeNameMap: [String: String] = [
        "en": "English",
        "hi": "हिन्दी",     // Hindi in Devanagari
        "ar": "العربية",     // Arabic in Arabic script
        "es": "Español",     // Spanish
        "fr": "Français",    // French
        "de": "Deutsch",     // German
        "it": "Italiano",    // Italian
        "pt": "Português",   // Portuguese
        "ru": "Русский",     // Russian in Cyrillic
        "ja": "日本語",      // Japanese in Kanji/Hiragana
        "ko": "한국어",      // Korean in Hangul
        "zh": "中文",        // Chinese in Hanzi
        "tr": "Türkçe",      // Turkish
        "nl": "Nederlands",  // Dutch
        "pl": "Polski",      // Polish
        "sv": "Svenska",     // Swedish
        "da": "Dansk",       // Danish
        "no": "Norsk",       // Norwegian
        "fi": "Suomi",       // Finnish
        "el": "Ελληνικά",    // Greek in Greek script
        "he": "עברית",       // Hebrew in Hebrew script (RTL)
        "th": "ไทย",         // Thai in Thai script
        "vi": "Tiếng Việt",  // Vietnamese
        "id": "Bahasa Indonesia",  // Indonesian
        "ms": "Bahasa Melayu",     // Malay
        "cs": "Čeština",     // Czech
        "hu": "Magyar",      // Hungarian
        "ro": "Română",      // Romanian
        "uk": "Українська",  // Ukrainian in Cyrillic
        "fa": "فارسی",       // Persian (Farsi) in Arabic script (RTL)
        "bn": "বাংলা",       // Bengali in Bengali script
        "ta": "தமிழ்",       // Tamil in Tamil script
        "te": "తెలుగు",      // Telugu in Telugu script
        "ur": "اردو"         // Urdu in Arabic script (RTL)
    ]

    // MARK: - Conversion Utilities

    /// Convert SDK language format to app Language model
    /// Transforms RDNASupportedLanguage → Language
    /// - Parameter sdkLanguage: SDK language object
    /// - Returns: App Language model
    static func convertSDKLanguage(_ sdkLanguage: RDNASupportedLanguage) -> Language {
        // ⚠️ VERIFIED: RDNAStruct.h lines 1025-1029
        // Properties are: language (not lang), displayText (not display_text), direction (enum not string)
        let langCode = sdkLanguage.language ?? "en-US"
        let displayText = sdkLanguage.displayText ?? "English"
        let directionEnum = sdkLanguage.direction

        // Convert direction enum to integer
        // RDNALanguageDirection enum values (RDNAStruct.h line 675-681)
        let direction: Int
        let isRTL: Bool
        switch directionEnum {
        case .LOCALE_RTL:
            direction = 1
            isRTL = true
        case .LOCALE_TBRL:
            direction = 2
            isRTL = false
        case .LOCALE_TBLR:
            direction = 3
            isRTL = false
        case .LOCALE_UNSUPPORTED:
            direction = 4
            isRTL = false
        default: // .LOCALE_LTR or any other
            direction = 0
            isRTL = false
        }

        // Get native name from map
        let shortCode = getShortLanguageCode(langCode)
        let nativeName = getNativeName(shortCode: shortCode, displayText: displayText)

        return Language(
            lang: langCode,
            displayText: displayText,
            nativeName: nativeName,
            direction: direction,
            isRTL: isRTL
        )
    }

    /// Get language by code from a list
    /// Supports both short codes ("en") and full locales ("en-US")
    /// - Parameters:
    ///   - code: Language code to search for
    ///   - languages: List of languages to search in
    /// - Returns: Matching language, or nil if not found
    static func getLanguage(byCode code: String, from languages: [Language]) -> Language? {
        // Try exact match first
        if let exactMatch = languages.first(where: { $0.lang == code }) {
            return exactMatch
        }

        // Try short code match (e.g., "en" matches "en-US")
        let searchShortCode = getShortLanguageCode(code)
        return languages.first { language in
            let langShortCode = getShortLanguageCode(language.lang)
            return langShortCode == searchShortCode
        }
    }

    /// Extract short language code from full locale
    /// Examples: "en-US" → "en", "ar-SA" → "ar", "hi-IN" → "hi"
    /// - Parameter fullLocale: Full locale code
    /// - Returns: Short 2-letter language code
    static func getShortLanguageCode(_ fullLocale: String) -> String {
        return String(fullLocale.prefix(2).lowercased())
    }

    /// Get native script name for a language code
    /// - Parameters:
    ///   - shortCode: Short language code (e.g., "en", "ar", "hi")
    ///   - displayText: Fallback English display text
    /// - Returns: Native name if available, otherwise displayText
    static func getNativeName(shortCode: String, displayText: String) -> String {
        return nativeNameMap[shortCode.lowercased()] ?? displayText
    }

    // MARK: - RDNALanguageDirection Helpers

    /// Convert integer direction to RDNALanguageDirection enum
    /// - Parameter direction: Integer direction (0=LTR, 1=RTL, 2=TBRL, 3=TBLR)
    /// - Returns: RDNALanguageDirection enum value
    static func toRDNALanguageDirection(_ direction: Int) -> RDNALanguageDirection {
        switch direction {
        case 1:
            return .LOCALE_RTL
        case 2:
            return .LOCALE_TBRL
        case 3:
            return .LOCALE_TBLR
        default:
            return .LOCALE_LTR
        }
    }

    /// Convert RDNALanguageDirection enum to integer
    /// - Parameter direction: RDNALanguageDirection enum value
    /// - Returns: Integer direction (0, 1, 2, or 3)
    static func fromRDNALanguageDirection(_ direction: RDNALanguageDirection) -> Int {
        return Int(direction.rawValue)
    }

    /// Get user-friendly direction name
    /// - Parameter direction: RDNALanguageDirection enum value
    /// - Returns: Human-readable direction name
    static func getDirectionName(_ direction: RDNALanguageDirection) -> String {
        switch direction {
        case .LOCALE_LTR:
            return "Left-to-Right"
        case .LOCALE_RTL:
            return "Right-to-Left"
        case .LOCALE_TBRL:
            return "Top-Bottom-Right-Left"
        case .LOCALE_TBLR:
            return "Top-Bottom-Left-Right"
        default:
            return "Unsupported"
        }
    }
}
