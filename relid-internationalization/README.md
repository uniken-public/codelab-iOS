# REL-ID iOS Codelab: Internationalization

[![Swift](https://img.shields.io/badge/Swift-5.9%2B-orange.svg)](https://swift.org/)
[![REL-ID SDK](https://img.shields.io/badge/REL--ID%20SDK-Latest-green.svg)](https://developer.uniken.com/)
[![Internationalization](https://img.shields.io/badge/i18n-Multi--Language-orange.svg)]()
[![Dynamic Language Switch](https://img.shields.io/badge/Language%20Switch-Runtime-purple.svg)]()
[![Native Localization](https://img.shields.io/badge/Native%20Strings-iOS-red.svg)]()

> **Codelab Advanced:** Master internationalization and localization with REL-ID SDK language management and dynamic runtime language switching

This folder contains the source code for the solution demonstrating [REL-ID Internationalization](https://codelab.uniken.com/codelabs/ios-internationalization/index.html?index=..%2F..index#0) with comprehensive multi-language support, SDK integration, and native platform localization.

## ✨ Key Implementation Highlights

This implementation includes several production-ready improvements:

1. **Storyboard-Based Language Picker** - `LanguagePickerViewController` UI designed in Interface Builder for visual editing and cleaner code separation
2. **Consistent Left-Aligned Layout** - All language rows display text on the left side for uniform appearance across LTR and RTL languages
3. **Current Language Subtitle in Menu** - Menu items show "Change Language" with subtitle displaying current selection (e.g., "Hindi (हिन्दी)")
4. **Optimized Notification Flow** - Single notification broadcast per language change, eliminating duplicate log messages
5. **IBOutlet Connections** - All UI elements connected via Storyboard for maintainability and Interface Builder preview

## 🌐 What You'll Learn

In this advanced internationalization codelab, you'll master production-ready multi-language patterns:

- ✅ **SDK Language Initialization**: Configure language preference during `initialize()` with `initOptions`
- ✅ **Dynamic Language Switching**: `setSDKLanguage()` API with runtime language updates
- ✅ **Language Response Events**: Handle `onSetLanguageResponse` delegate callback for language changes
- ✅ **Two-Phase Language Loading**: Default languages → SDK languages after initialization
- ✅ **Native Platform Localization**: iOS `.strings` files for error codes
- ✅ **Language State Management**: Singleton pattern with NotificationCenter for centralized language state
- ✅ **UserDefaults Persistence**: Save and restore user language preferences
- ✅ **LTR/RTL Support**: Handle bidirectional text with `RDNALanguageDirection` enum
- ✅ **Native Script Display**: Show languages in their native scripts (हिन्दी, العربية, Español)

## 🎯 Learning Objectives

By completing this Internationalization codelab, you'll be able to:

1. **Implement SDK language initialization** during app startup with proper fallback handling
2. **Build language selector interfaces** with native script display and modal interactions
3. **Handle dynamic language switching** at runtime without app restart
4. **Design two-phase language loading** for optimal user experience during initialization
5. **Create native localization files** for iOS error code mapping
6. **Implement language persistence** with UserDefaults for preference restoration
7. **Support bidirectional text** with LTR and RTL language configurations
8. **Integrate SDK language events** with application state management patterns
9. **Debug language-related issues** and troubleshoot SDK initialization problems

## 🏗️ Prerequisites

Before starting this codelab, ensure you've completed:

- **[REL-ID MFA Codelab](https://codelab.uniken.com/codelabs/ios-mfa-activation-login-flow/index.html?index=..%2F..index#0)** - Complete MFA implementation required
- Understanding of Swift Singleton pattern for state management
- Experience with UIViewController and modal presentations
- Knowledge of UserDefaults for local data persistence
- Familiarity with Swift Protocols and Closures
- Basic understanding of internationalization (i18n) concepts
- Experience with iOS native resource files (Localizable.strings)

## 📁 Internationalization Project Structure

```
relid-internationalization/
├── 📱 Enhanced iOS MFA + Internationalization App
│   ├── relidcodelab.xcodeproj/  # Xcode project
│   ├── relidcodelab.xcworkspace/ # CocoaPods workspace
│   ├── Podfile                   # CocoaPods dependencies
│   └── RELID.xcframework/        # REL-ID SDK framework
│       ├── ios-arm64/            # Device architecture
│       │   └── RELID.framework/
│       │       ├── en.lproj/     # 🆕 English localization
│       │       │   ├── MTD.strings        # MTD error codes in English
│       │       │   └── RELID.strings      # REL-ID error codes in English
│       │       ├── es.lproj/     # 🆕 Spanish localization
│       │       │   ├── MTD.strings        # MTD error codes in Spanish
│       │       │   └── RELID.strings      # REL-ID error codes in Spanish
│       │       └── hi.lproj/     # 🆕 Hindi localization
│       │           ├── MTD.strings        # MTD error codes in Hindi
│       │           └── RELID.strings      # REL-ID error codes in Hindi
│       └── ios-arm64_x86_64-simulator/   # Simulator architecture
│
├── 📦 Internationalization Source Architecture
│   └── relidcodelab/
│       └── Sources/
│           ├── Tutorial/         # 🌐 Internationalization Implementation
│           │   ├── Models/       # 🆕 Language models
│           │   │   └── Language.swift         # Language struct definition
│           │   │                             # - lang (locale code)
│           │   │                             # - displayText (English name)
│           │   │                             # - nativeName (native script)
│           │   │                             # - direction (LTR/RTL)
│           │   ├── Utils/        # 🆕 Language utilities
│           │   │   ├── LanguageConfig.swift   # Default languages and conversions
│           │   │   │                         # - defaultSupportedLanguages
│           │   │   │                         # - convertSDKLanguage()
│           │   │   │                         # - getNativeName()
│           │   │   ├── LanguageStorage.swift  # UserDefaults persistence
│           │   │   │                         # - save(languageCode)
│           │   │   │                         # - load() language preference
│           │   │   └── LanguageManager.swift  # 🆕 Singleton state manager
│           │   │                             # - currentLanguage property
│           │   │                             # - supportedLanguages array
│           │   │                             # - changeLanguage(language)
│           │   │                             # - updateFromSDK() sync method
│           │   │                             # - NotificationCenter broadcasts
│           │   ├── Navigation/   # Enhanced navigation
│           │   │   └── DrawerViewController.swift # Drawer with language menu
│           │   └── Screens/      # Enhanced screens with i18n
│           │       ├── Components/ # 🆕 Language UI components
│           │       │   ├── LanguagePickerViewController.swift
│           │       │   │                     # Language picker modal (Storyboard-based)
│           │       │   │                     # - Native script display
│           │       │   │                     # - Current language checkmark
│           │       │   │                     # - Consistent left-aligned text layout
│           │       │   └── DrawerContentView.swift # 🆕 Language change menu item with subtitle
│           │       └── Tutorial/
│           │           └── TutorialHomeViewController.swift
│           │                                 # 🆕 Language selector integration
│           └── Uniken/           # 🛡️ Enhanced REL-ID Integration
│               ├── Session/      # Enhanced session management
│               │   └── SDKEventHandler.swift     # 🆕 Language event handling
│               │                                 # - handleSetLanguageResponse
│               │                                 # - SDK language sync to Manager
│               ├── Services/     # 🆕 Enhanced SDK service layer
│               │   └── RELIDService.swift        # 🆕 Language APIs
│               │                                 # - setSDKLanguage(localeCode, direction)
│               │                                 # - RDNADelegate language methods
│               └── Models/       # 📝 Enhanced Swift models
│                   └── RDNAModels.swift          # 🆕 Language model types
│                                                 # - RDNASetLanguageResponse
│                                                 # - RDNASupportedLanguage
│
└── 📚 Production Configuration
    ├── AppDelegate.swift        # 🆕 LanguageManager initialization
    ├── Podfile                  # Dependencies (REL-ID SDK)
    └── Info.plist
```

## 🚀 Quick Start

### Installation & Setup

```bash
# Navigate to the codelab folder
cd relid-internationalization

# Place the RELID.xcframework in the project root
# (refer to Project Structure above for more info)

# Install CocoaPods dependencies
pod install

# Open the workspace (NOT the .xcodeproj)
open relidcodelab.xcworkspace

# Build and run from Xcode
# Select target device/simulator and press Cmd+R
```

### Verify Internationalization Features

Once the app launches, verify these internationalization capabilities:

1. ✅ Complete MFA flow available (prerequisite from previous codelab)
2. ✅ Language selector accessible from home screen
3. ✅ Language change menu item in drawer navigation
4. ✅ Default languages displayed before SDK initialization
5. ✅ SDK languages synchronized after initialization completes
6. ✅ `setSDKLanguage()` API integration with dynamic language switching
7. ✅ Native script display (English, हिन्दी, Español)
8. ✅ Language preference persisted in UserDefaults
9. ✅ Error messages mapped from native localization files

## 🌍 REL-ID SDK Language Lifecycle

### Internationalization Behavior by SDK Lifecycle Phase

> **⚠️ Critical**: Understanding the two-phase language lifecycle is essential for correct error handling and user experience.

#### **Phase 1: Language During SDK Initialization**

During initialization, the SDK `initialize()` API with `initOptions` parameter sets the initial language preference:

```swift
let initOptions = RDNAInitOptions()
initOptions.locale = "en"  // Short language code: "en", "hi", "es"
initOptions.localeDirection = .RDNA_LOCALE_LTR

RELIDService.shared.initialize(serverConfig: serverConfig, initOptions: initOptions) { result in
    // Handle initialization response
}
```

**Key Behaviors:**
- If `locale` is provided in `initOptions`, SDK uses that language
- If `locale` is NOT provided or invalid, SDK automatically falls back to English
- At this stage, SDK has **NOT yet fetched** localization strings from server
- If initialization error occurs, SDK returns an **error code** (not localized text)
- **Host iOS app is responsible** for mapping error codes to localized strings

**Error Code Mapping Pattern:**

```
SDK Returns: { error: { longErrorCode: 12345 } }
              ↓
App Looks Up: iOS: es.lproj/RELID.strings
              ↓
App Displays: "Error de inicialización del SDK" (Spanish localized message)
```

**Where Localization Files Are Used:**
- **iOS**: `RELID.xcframework/ios-arm64/RELID.framework/{language}.lproj/*.strings`

These files contain mappings like:
```
/* RELID.strings */
"RDNA_ERR_12345" = "SDK initialization error";
```

#### **Phase 2: Language After Successful Initialization**

After SDK initialization completes successfully, the application can change language **dynamically at runtime** using:

```swift
RELIDService.shared.setSDKLanguage(
    localeCode: "es-ES",
    languageDirection: .RDNA_LOCALE_LTR
) { response in
    // Handle sync response
}
// Wait for onSetLanguageResponse delegate callback
```

**Key Behaviors:**
- Language changes do **NOT require app restart** or re-initialization
- SDK updates all internal UI strings and messages dynamically
- `onSetLanguageResponse` delegate callback indicates success/failure
- SDK provides updated `supportedLanguages` array with available languages
- App synchronizes SDK languages with `LanguageManager` state

**Language Update Flow:**

```
1. User selects language → calls setSDKLanguage()
                              ↓
2. SDK processes request → validates language availability
                              ↓
3. SDK fires delegate → onSetLanguageResponse with updated data
                              ↓
4. App updates Manager → LanguageManager.updateFromSDK()
                              ↓
5. NotificationCenter posts → languageDidChange notification
                              ↓
6. UI re-renders → all language-dependent views update
```

### Official REL-ID Language API Mapping

| API Method | Lifecycle Phase | Purpose | Documentation |
|------------|----------------|---------|---------------|
| `initialize()` with `initOptions.locale` | **Initialization** | Set initial language preference with fallback | [📖 Init Docs](https://developer.uniken.com/docs/initialize-1) |
| `setSDKLanguage()` | **Post-Initialization** | Change language dynamically at runtime | [📖 Language API Docs](https://developer.uniken.com/docs/internationalization) |
| `onSetLanguageResponse` | **Post-Initialization** | Delegate callback with updated language data | [📖 Event Docs](https://developer.uniken.com/docs/internationalization) |

> **🎯 Production Recommendation**: Always implement native localization files for initialization error codes, and use SDK delegate callbacks for post-initialization language management.

## 🔑 REL-ID Language Management Operations

### How to Use Language APIs

REL-ID internationalization supports two primary operations:

#### **1. Initialize with Language Preference** - Set Language at Startup
```swift
import RELID

// Get short language code from user preference (UserDefaults)
let shortCode = LanguageConfig.getShortLanguageCode(from: currentLanguage.lang) // "en-US" → "en"

let initOptions = RDNAInitOptions()
initOptions.locale = shortCode
initOptions.localeDirection = currentLanguage.direction

RELIDService.shared.initialize(serverConfig: serverConfig, initOptions: initOptions) { result in
    switch result {
    case .success(let response):
        // SDK uses 'en' if locale is invalid or missing
        print("SDK initialized successfully")
    case .failure(let error):
        // Map error codes to localized strings from native files
        print("Initialization failed: \(error)")
    }
}
```

- **Use Case**: Set user's preferred language on app startup
- **Fallback**: SDK automatically uses English if locale is invalid
- **Error Handling**: Map error codes to localized strings from native files
- **Timing**: Called once during app initialization
- **📖 Official Documentation**: [SDK Initialization API](https://developer.uniken.com/docs/sdk-initialization)

#### **2. Change Language Dynamically** - Runtime Language Switching

```swift
import RELID

// User selects Spanish from language selector
let selectedLanguage = Language(
    lang: "es-ES",
    displayText: "Spanish",
    nativeName: "Español",
    direction: .RDNA_LOCALE_LTR
)

// Call setSDKLanguage API
RELIDService.shared.setSDKLanguage(
    localeCode: selectedLanguage.lang,
    languageDirection: selectedLanguage.direction
) { response in
    // Sync response indicates if request was accepted
    print("SetSDKLanguage sync response received")
}
// Wait for onSetLanguageResponse delegate callback
```

- **Use Case**: Change language after initialization without app restart
- **Delegate Callback**: `onSetLanguageResponse` provides updated language data
- **Success Indicators**: `statusCode == 100 || 0` AND `longErrorCode == 0`
- **Failure Handling**: Show error alert if language change fails
- **Manager Update**: Update `LanguageManager` only on successful response
- **📖 Official Documentation**: [Set SDK Language API](https://developer.uniken.com/docs/internationalization)

#### **3. Handle Language Response Event** - Process SDK Language Updates

```swift
// Implement RDNADelegate method in RELIDService
extension RELIDService: RDNADelegate {
    func onSetLanguageResponse(_ response: RDNASetLanguageResponse) {
        // Early error check
        if response.error.longErrorCode != 0 {
            DispatchQueue.main.async {
                self.showAlert(title: "Language Change Failed",
                              message: response.error.errorString)
            }
            return
        }

        // Check success status
        if response.status.statusCode == 100 || response.status.statusCode == 0 {
            // Update LanguageManager with SDK's supported languages
            LanguageManager.shared.updateFromSDK(
                sdkLanguages: response.supportedLanguages,
                selectedLanguageCode: response.localeCode
            )

            DispatchQueue.main.async {
                self.showAlert(title: "Success",
                              message: "Language changed to \(response.localeName)")
            }
        } else {
            DispatchQueue.main.async {
                self.showAlert(title: "Failed",
                              message: response.status.statusMessage)
            }
        }
    }
}
```

- **Use Case**: Process language change results and update UI
- **Response Data**: Includes `supportedLanguages`, `localeCode`, `localeName`, `direction`
- **Error Check Order**: 1) `longErrorCode != 0`, 2) `statusCode == 100/0`
- **Manager Sync**: Update `LanguageManager` with SDK's latest language data
- **📖 Official Documentation**: [Language Events API](https://developer.uniken.com/docs/internationalization)

## 🎓 Learning Checkpoints

### Checkpoint 1: SDK Language Lifecycle Understanding
- [ ] I understand the difference between initialization-time and runtime language setting
- [ ] I know why error codes (not text) are returned during initialization
- [ ] I can implement native localization files for iOS
- [ ] I understand when to use `locale` in `initOptions` vs `setSDKLanguage()` API
- [ ] I know how SDK falls back to English when locale is invalid

### Checkpoint 2: Two-Phase Language Loading Pattern
- [ ] I can implement default hardcoded languages for pre-initialization state
- [ ] I understand why SDK languages are synchronized after initialization
- [ ] I know how to use `LanguageManager.updateFromSDK()` for sync
- [ ] I can handle the transition from default to SDK languages smoothly
- [ ] I understand the purpose of `RDNASupportedLanguage` vs `Language` structs

### Checkpoint 3: Language Selector UI Implementation
- [ ] I can create a Storyboard-based language picker modal
- [ ] I know how to show language names in their native scripts (हिन्दी, العربية)
- [ ] I can implement consistent left-aligned layout for all languages
- [ ] I understand how to highlight the currently selected language with checkmark
- [ ] I can integrate language picker in both home screen and drawer menu
- [ ] I can instantiate view controllers from Storyboard with custom IDs

### Checkpoint 4: Dynamic Language Switching
- [ ] I can implement `setSDKLanguage()` API calls with proper parameters
- [ ] I understand the sync+async pattern (API call + delegate callback)
- [ ] I know how to handle `onSetLanguageResponse` delegate method correctly
- [ ] I can validate success using `statusCode` and `longErrorCode`
- [ ] I understand when to update `LanguageManager` state (success only)

### Checkpoint 5: Language Persistence & State Management
- [ ] I can persist user language preference using UserDefaults
- [ ] I know how to restore language preference on app startup
- [ ] I understand Singleton pattern for language state management
- [ ] I can use NotificationCenter for broadcasting language changes
- [ ] I know how to observe language change notifications in ViewControllers

### Checkpoint 6: Bidirectional Text Support (LTR/RTL)
- [ ] I understand `RDNALanguageDirection` enum values (LTR=0, RTL=1)
- [ ] I know how to pass language direction to `setSDKLanguage()` API
- [ ] I can detect RTL languages and display appropriate UI indicators
- [ ] I understand the difference between `direction` (enum) and `isRTL` (boolean)
- [ ] I can implement RTL-aware layouts if needed

### Checkpoint 7: Error Handling & Validation
- [ ] I can map SDK error codes to localized strings from native files
- [ ] I know how to handle sync response errors vs delegate response errors
- [ ] I understand early return pattern (check `longErrorCode` first)
- [ ] I can show user-friendly error alerts for language change failures
- [ ] I know when to prevent language updates (error cases)

## 🔄 Internationalization User Flow

### Scenario 1: App Startup with Language Preference
1. **App launches** → LanguageManager initializes with default languages
2. **Load persisted preference** → UserDefaults retrieves saved language code ('es-ES')
3. **Set current language** → LanguageManager updates to Spanish
4. **SDK initialization starts** → Extract short code 'es' from 'es-ES'
5. **Pass to initOptions** → `initialize()` called with `locale: 'es'`
6. **SDK initializes** → Uses Spanish for internal messages
7. **Initialization completes** → Delegate callback fires
8. **SDK languages received** → Extract `supportedLanguages` from response
9. **Sync to Manager** → Call `updateFromSDK()` to replace default languages
10. **UI updates** → All language selectors now show SDK's supported languages

### Scenario 2: Dynamic Language Change from Home Screen
1. **User on home screen** → Sees language selector button with current language
2. **User taps selector** → LanguagePickerViewController modal presents from Storyboard
3. **Modal displays languages** → Shows all `supportedLanguages` with native names, consistent left-aligned layout
4. **User selects Hindi** → Taps on "हिन्दी (Hindi)" option
5. **Modal dismisses** → Delegate method called with Hindi language object
6. **Validation check** → If same language, skip API call
7. **API call initiated** → `setSDKLanguage('hi-IN', RDNA_LOCALE_LTR)` called
8. **Loading state shown** → Button shows activity indicator
9. **Sync response received** → API acknowledges request (doesn't indicate final success)
10. **Wait for delegate** → `onSetLanguageResponse` delegate method fires
11. **Delegate validation** → Check `longErrorCode == 0` and `statusCode == 100`
12. **Success handling** → Update LanguageManager, post notification, show success alert
13. **UI updates immediately** → All language-dependent text re-renders
14. **Preference saved** → UserDefaults persists 'hi-IN' for next app launch

### Scenario 3: Language Change from Drawer Menu
1. **User opens drawer** → Drawer menu displays with language menu item
2. **Current language shown** → Menu item shows "🌐 Change Language" with subtitle "Hindi (हिन्दी)"
3. **User taps menu item** → LanguagePickerViewController modal presents from Storyboard
4. **User selects Spanish** → Taps "Español (Spanish)"
5. **Loading indicator** → Menu item shows activity indicator
6. **API processing** → Same flow as Scenario 2 (steps 7-13)
7. **Manager updated** → Current language changes to Spanish
8. **Notification posted** → NotificationCenter broadcasts languageDidChange (single notification, no duplicates)
9. **Menu updates** → Menu item subtitle now shows "Spanish (Español)"
10. **Drawer remains open** → User can see updated language immediately

### Scenario 4: Error Handling - Invalid Language Request
1. **User selects language** → Taps language in selector
2. **API call initiated** → `setSDKLanguage()` called with language code
3. **Sync response error** → `longErrorCode != 0` in sync response
4. **Closure triggered** → Completion handler receives error
5. **Error alert displayed** → "Language Change Error: [error message]"
6. **Loading state cleared** → Button returns to normal state
7. **Manager NOT updated** → Language remains unchanged
8. **User can retry** → Opens selector again for new attempt

### Scenario 5: Error Handling - Delegate Response Failure
1. **User selects language** → Language change initiated
2. **Sync response success** → `longErrorCode == 0` (request accepted)
3. **Delegate fires** → `onSetLanguageResponse` delegate method called
4. **Delegate error detected** → `longErrorCode != 0` OR `statusCode != 100`
5. **Early return triggered** → Method exits without updating manager
6. **Error alert shown** → "Language Change Failed: [error details]"
7. **Language unchanged** → LanguageManager retains previous language
8. **UI remains consistent** → All displays show previous language

### Scenario 6: Initialization Error Code Localization
1. **App starts with Spanish** → User's preference is 'es-ES'
2. **Initialize called** → `initOptions.locale = 'es'`
3. **Initialization fails** → SDK returns error code 12345
4. **SDK returns code only** → No localized text available yet
5. **App checks platform** → iOS
6. **Load native file** → iOS: `es.lproj/RELID.strings`
7. **Look up error code** → Find string resource for code 12345
8. **Display localized error** → Show Spanish error message to user
9. **Fallback handling** → If no translation exists, show English default

## 💡 Pro Tips

### Language Management Best Practices
1. **Use two-phase loading** - Show default languages immediately, sync SDK languages after init
2. **Separate custom types** - Keep `Language` struct separate from `RDNASupportedLanguage`
3. **Persist preferences** - Always save language choice to UserDefaults
4. **Validate before update** - Only update LanguageManager on successful delegate responses
5. **Use short codes for init** - Extract base code ('en') from full locale ('en-US') for initOptions
6. **Use full codes for API** - Pass complete locale code ('en-US') to setSDKLanguage()
7. **Show native scripts** - Display languages in their native writing systems
8. **Handle RTL properly** - Support right-to-left languages with direction indicators

### Error Handling & User Experience
9. **Map error codes** - Implement native localization files for initialization errors
10. **Early return pattern** - Check `longErrorCode != 0` first, exit immediately on error
11. **Validate status codes** - Check `statusCode == 100 || 0` for success
12. **Show loading states** - Always display loading indicators during language changes
13. **Provide user feedback** - Show success/error alerts for all language operations
14. **Prevent duplicate calls** - Skip API call if selected language equals current language
15. **Clean up observers** - Remove NotificationCenter observers when ViewControllers deallocate
16. **Fall back gracefully** - Use English as default if language code is invalid

### Singleton & State Management
17. **Use Singleton pattern** - LanguageManager as shared instance for global state
18. **Broadcast changes** - Use NotificationCenter to notify observers of language updates
19. **Sync from SDK delegate** - Update manager from `onSetLanguageResponse` delegate method
20. **Expose minimal API** - Manager should provide: current, supported, change, updateFromSDK

## 🔗 Key Implementation Files

### Phase 1: SDK Initialization with Language Preference

#### Initialize SDK with Language (App Startup)

```swift
// TutorialHomeViewController.swift - SDK Initialization with Language
import UIKit
import RELID

class TutorialHomeViewController: UIViewController {

    private let languageManager = LanguageManager.shared

    override func viewDidLoad() {
        super.viewDidLoad()
        setupLanguageObserver()
    }

    private func setupLanguageObserver() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(languageDidChange),
            name: .languageDidChange,
            object: nil
        )
    }

    @objc private func languageDidChange() {
        // Update UI with new language
        updateUIForCurrentLanguage()
    }

    @IBAction func initializeButtonTapped(_ sender: UIButton) {
        let currentLanguage = languageManager.currentLanguage

        // Extract short language code for initOptions
        // "en-US" → "en", "hi-IN" → "hi", "es-ES" → "es"
        let shortCode = LanguageConfig.getShortLanguageCode(from: currentLanguage.lang)

        let initOptions = RDNAInitOptions()
        initOptions.locale = shortCode
        initOptions.localeDirection = currentLanguage.direction

        print("Initializing SDK with language: \(initOptions.locale), direction: \(initOptions.localeDirection)")

        // Initialize SDK with language preference
        RELIDService.shared.initialize(
            serverConfig: serverConfig,
            initOptions: initOptions
        ) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let response):
                    // Extract SDK's supported languages from response
                    let sdkLanguages = response.additionalInfo?.supportedLanguage ?? []
                    let sdkSelectedLanguage = response.additionalInfo?.selectedLanguage ?? "en-US"

                    // Sync SDK languages to LanguageManager
                    LanguageManager.shared.updateFromSDK(
                        sdkLanguages: sdkLanguages,
                        selectedLanguageCode: sdkSelectedLanguage
                    )

                    self?.showAlert(title: "Success", message: "SDK initialized successfully")

                case .failure(let error):
                    // Error codes are returned here, map to native localization files
                    let errorCode = error.longErrorCode
                    let localizedMessage = self?.getLocalizedErrorMessage(for: errorCode) ?? error.errorString
                    self?.showAlert(title: "Initialization Failed", message: localizedMessage)
                }
            }
        }
    }

    private func getLocalizedErrorMessage(for errorCode: Int) -> String {
        // Look up localized error message from RELID.strings
        let errorKey = "RDNA_ERR_\(errorCode)"
        return NSLocalizedString(errorKey, bundle: Bundle.main, comment: "")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}
```

**Key Points:**

- SDK `initialize()` accepts `initOptions` with `locale` (short code) and `localeDirection`
- If `locale` is missing or invalid, SDK falls back to English automatically
- `additionalInfo.supportedLanguage` contains all languages available from server
- `additionalInfo.selectedLanguage` indicates which language SDK is currently using
- Call `updateFromSDK()` to sync SDK languages with app's LanguageManager

### Phase 2: Dynamic Language Switching

#### setSDKLanguage API Implementation
```swift
// RELIDService.swift - Dynamic Language Change API
import Foundation
import RELID

class RELIDService: NSObject {
    static let shared = RELIDService()

    private var rdnaClient: RDNAClient?

    private override init() {
        super.init()
    }

    /**
     * Changes the SDK language dynamically after initialization
     *
     * This method allows changing the SDK's language preference after initialization has completed.
     * The SDK will update all internal messages and supported language configurations accordingly.
     * After successful API call, the SDK triggers an onSetLanguageResponse delegate callback with updated language data.
     *
     * @see https://developer.uniken.com/docs/internationalization
     *
     * Response Validation Logic (following reference app pattern):
     * 1. Sync response checks error.longErrorCode: 0 = success, > 0 = error
     * 2. An onSetLanguageResponse delegate callback will be triggered with updated language configuration
     * 3. Async delegate callbacks will be handled by RDNADelegate implementation
     *
     * @param localeCode The language locale code to set (e.g., "en-US", "hi-IN", "ar-SA")
     * @param languageDirection Language text direction (RDNA_LOCALE_LTR = 0, RDNA_LOCALE_RTL = 1)
     * @param completion Closure called with sync response result
     */
    func setSDKLanguage(
        localeCode: String,
        languageDirection: RDNALanguageDirection,
        completion: @escaping (Result<RDNASyncResponse, RDNAError>) -> Void
    ) {
        guard let rdnaClient = rdnaClient else {
            print("RELIDService - SDK not initialized")
            let error = RDNAError(longErrorCode: -1, errorString: "SDK not initialized")
            completion(.failure(error))
            return
        }

        print("RELIDService - Setting SDK language: \(localeCode), direction: \(languageDirection)")

        rdnaClient.setSDKLanguage(localeCode, localeDirection: languageDirection) { response in
            print("RELIDService - SetSDKLanguage sync callback received")
            print("RELIDService - SetSDKLanguage sync response: \(response)")

            if response.error.longErrorCode == 0 {
                print("RELIDService - SetSDKLanguage sync response success, waiting for onSetLanguageResponse delegate")
                completion(.success(response))
            } else {
                print("RELIDService - SetSDKLanguage sync response error: \(response.error)")
                completion(.failure(response.error))
            }
        }
    }
}
```

**API Signature (from RELID SDK):**
```swift
// RDNAClient method
func setSDKLanguage(
    _ localeCode: String,              // Full locale: "en-US", "hi-IN", "es-ES"
    localeDirection: RDNALanguageDirection,  // .RDNA_LOCALE_LTR or .RDNA_LOCALE_RTL
    callback: @escaping (RDNASyncResponse) -> Void
)
```

### Delegate Handler Implementation

#### onSetLanguageResponse Delegate Method
```swift
// RELIDService+RDNADelegate.swift - Language Delegate Extension
import Foundation
import RELID

extension RELIDService: RDNADelegate {

    /**
     * Handles set language response events from SDK
     * Called when setSDKLanguage API is invoked and SDK responds with updated language configuration
     *
     * @param response Response containing updated language configuration, supported languages, and status
     */
    func onSetLanguageResponse(_ response: RDNASetLanguageResponse) {
        print("RELIDService - Set language response delegate received")
        print("RELIDService - Set language response data: localeCode=\(response.localeCode), localeName=\(response.localeName)")
        print("RELIDService - supportedLanguagesCount=\(response.supportedLanguages.count), statusCode=\(response.status.statusCode), errorCode=\(response.error.longErrorCode)")

        // Early error check - exit immediately if error exists
        if response.error.longErrorCode != 0 {
            DispatchQueue.main.async {
                self.showAlert(
                    title: "Language Change Failed",
                    message: "Failed to change language.\n\nError: \(response.error.errorString)\nError Code: \(response.error.longErrorCode)"
                )
            }
            return
        }

        // Check if language change was successful
        // Success: statusCode == 100 or 0, AND longErrorCode == 0
        if response.status.statusCode == 100 || response.status.statusCode == 0 {
            print("RELIDService - Language changed successfully to: \(response.localeName)")

            // Update language manager with SDK's updated language configuration
            if !response.supportedLanguages.isEmpty {
                print("RELIDService - Updating language manager with new SDK languages")

                LanguageManager.shared.updateFromSDK(
                    sdkLanguages: response.supportedLanguages,
                    selectedLanguageCode: response.localeCode
                )

                // Show success message to user
                DispatchQueue.main.async {
                    self.showAlert(
                        title: "Language Changed",
                        message: "Language has been successfully changed to \(response.localeName)."
                    )
                }
            } else {
                print("RELIDService - Warning: No supported languages in set language response")
                DispatchQueue.main.async {
                    self.showAlert(
                        title: "Language Change Warning",
                        message: "Language change completed but no supported languages were returned by the SDK."
                    )
                }
            }
        } else {
            // Language change failed due to status code
            print("RELIDService - Language change failed: errorCode=\(response.error.longErrorCode), statusCode=\(response.status.statusCode)")

            DispatchQueue.main.async {
                self.showAlert(
                    title: "Language Change Failed",
                    message: "Failed to change language.\n\nStatus Message: \(response.status.statusMessage)\nStatus Code: \(response.status.statusCode)"
                )
            }
        }
    }

    private func showAlert(title: String, message: String) {
        // Get the topmost view controller to present alert
        guard let topViewController = UIApplication.shared.keyWindow?.rootViewController else {
            return
        }

        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        topViewController.present(alert, animated: true)
    }
}
```

**Delegate Response Structure:**
```swift
struct RDNASetLanguageResponse {
    let localeCode: String                     // "es-ES"
    let localeName: String                     // "Spanish"
    let languageDirection: String              // "LTR" or "RTL"
    let supportedLanguages: [RDNASupportedLanguage]  // All available languages
    let appMessages: [String: Any]             // Localized app messages
    let status: RDNAStatus                     // { statusCode: 100, statusMessage: "..." }
    let error: RDNAError                       // { longErrorCode: 0, errorString: "..." }
}
```

### Language Manager Pattern

#### LanguageManager Singleton Implementation
```swift
// LanguageManager.swift - Centralized Language State Management
import Foundation

/// Notification posted when language changes
extension Notification.Name {
    static let languageDidChange = Notification.Name("languageDidChange")
}

/**
 * Language Manager Singleton
 * Centralized state management for application language preferences
 * Uses NotificationCenter to broadcast language changes to observers
 */
class LanguageManager {

    // MARK: - Singleton
    static let shared = LanguageManager()

    // MARK: - Properties

    /// Current selected language
    private(set) var currentLanguage: Language {
        didSet {
            // Post notification when language changes
            NotificationCenter.default.post(name: .languageDidChange, object: nil)
        }
    }

    /// Array of supported languages (default or SDK-provided)
    private(set) var supportedLanguages: [Language]

    /// Loading state indicator
    private(set) var isLoading: Bool = true

    // MARK: - Initialization

    private init() {
        // Initialize with default languages
        self.supportedLanguages = LanguageConfig.defaultSupportedLanguages
        self.currentLanguage = LanguageConfig.defaultLanguage

        // Load persisted language preference
        loadPersistedLanguage()
    }

    // MARK: - Public Methods

    /**
     * Load persisted language preference from UserDefaults
     */
    private func loadPersistedLanguage() {
        guard let savedCode = LanguageStorage.load() else {
            isLoading = false
            return
        }

        if let language = LanguageConfig.getLanguage(byCode: savedCode, from: supportedLanguages) {
            currentLanguage = language
            print("LanguageManager - Loaded persisted language: \(language.displayText)")
        }

        isLoading = false
    }

    /**
     * Change language and persist preference
     * This method updates the current language and saves it to UserDefaults
     * Call this when user manually selects a language from UI
     *
     * @param language The new language to set
     */
    func changeLanguage(_ language: Language) {
        do {
            try LanguageStorage.save(languageCode: language.lang)
            currentLanguage = language
            print("LanguageManager - Language changed to: \(language.displayText)")
        } catch {
            print("LanguageManager - Error changing language: \(error)")
        }
    }

    /**
     * Update supported languages and current language from SDK response
     * Called after SDK initialization completes or when onSetLanguageResponse delegate fires
     *
     * @param sdkLanguages Array of languages from SDK's supportedLanguage
     * @param selectedLanguageCode Selected language code from SDK
     */
    func updateFromSDK(sdkLanguages: [RDNASupportedLanguage], selectedLanguageCode: String) {
        print("LanguageManager - Updating from SDK: sdkLanguagesCount=\(sdkLanguages.count), selectedLanguage=\(selectedLanguageCode)")

        // Convert SDK languages to app Language format
        let convertedLanguages = sdkLanguages.map { LanguageConfig.convertSDKLanguage($0) }

        // Update supported languages
        supportedLanguages = convertedLanguages

        // Update current language based on SDK's selected language
        if let sdkCurrentLanguage = LanguageConfig.getLanguage(byCode: selectedLanguageCode, from: convertedLanguages) {
            currentLanguage = sdkCurrentLanguage

            // Persist SDK's selected language
            do {
                try LanguageStorage.save(languageCode: sdkCurrentLanguage.lang)
            } catch {
                print("LanguageManager - Failed to persist SDK language: \(error)")
            }
        }
    }
}
```

**AppDelegate Integration:**
```swift
// AppDelegate.swift - Initialize LanguageManager at app startup
import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        // Initialize LanguageManager (loads persisted preference)
        _ = LanguageManager.shared

        // Initialize RELIDService
        _ = RELIDService.shared

        return true
    }
}
```

### Language Selector UI Component

> **Implementation Note:** The LanguagePickerViewController UI is created in **Main.storyboard** with Storyboard ID `"LanguagePickerViewController"`. All UI elements (header, table view, close button, separator) are designed in Interface Builder and connected via IBOutlets. This provides a visual layout editor and cleaner separation of UI design from logic.

#### Language Picker Modal View Controller
```swift
// LanguagePickerViewController.swift - Storyboard-Based Language Picker Modal
import UIKit

protocol LanguagePickerDelegate: AnyObject {
    func languagePickerDidSelectLanguage(_ language: Language)
    func languagePickerDidCancel()
}

/**
 * Language Picker Modal (Storyboard-Based)
 *
 * This view controller provides a UI for selecting application language.
 * Displays languages in their native scripts with consistent left-aligned layout.
 * UI elements are created in Main.storyboard and connected via IBOutlets.
 * Customize the styling in Storyboard to match your app's design system.
 */
class LanguagePickerViewController: UIViewController {

    // MARK: - Properties
    weak var delegate: LanguagePickerDelegate?

    private var supportedLanguages: [Language] = []

    // MARK: - IBOutlets (Connected in Storyboard)
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var separatorView: UIView!

    // MARK: - Initialization
    // Loaded from Storyboard with ID: "LanguagePickerViewController"
    static func instantiate() -> LanguagePickerViewController? {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        return storyboard.instantiateViewController(
            withIdentifier: "LanguagePickerViewController"
        ) as? LanguagePickerViewController
    }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTableView()
        loadLanguages()
    }

    // MARK: - Setup
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(LanguageCell.self, forCellReuseIdentifier: "LanguageCell")
    }

    private func loadLanguages() {
        supportedLanguages = LanguageManager.shared.supportedLanguages
        tableView.reloadData()
    }

    // MARK: - Actions
    @IBAction func closeButtonTapped(_ sender: UIButton) {
        delegate?.languagePickerDidCancel()
        dismiss(animated: true)
    }
}

// MARK: - UITableViewDataSource
extension LanguagePickerViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return supportedLanguages.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "LanguageCell", for: indexPath) as? LanguageCell else {
            return UITableViewCell()
        }

        let language = supportedLanguages[indexPath.row]
        let currentLanguage = LanguageManager.shared.currentLanguage
        let isSelected = language.lang == currentLanguage.lang

        cell.configure(with: language, isSelected: isSelected)

        return cell
    }
}

// MARK: - UITableViewDelegate
extension LanguagePickerViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        let selectedLanguage = supportedLanguages[indexPath.row]
        delegate?.languagePickerDidSelectLanguage(selectedLanguage)

        dismiss(animated: true)
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 70
    }
}

// MARK: - Language Cell
class LanguageCell: UITableViewCell {

    private let nativeNameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 18, weight: .medium)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let englishNameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    // Note: RTL badge removed for consistent left-aligned layout

    private let checkmarkImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(systemName: "checkmark"))
        imageView.tintColor = .systemBlue
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupCell()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupCell() {
        contentView.addSubview(nativeNameLabel)
        contentView.addSubview(englishNameLabel)
        contentView.addSubview(checkmarkImageView)

        NSLayoutConstraint.activate([
            // Consistent left-aligned layout for all languages
            nativeNameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            nativeNameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),

            englishNameLabel.topAnchor.constraint(equalTo: nativeNameLabel.bottomAnchor, constant: 4),
            englishNameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            englishNameLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),

            checkmarkImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            checkmarkImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            checkmarkImageView.widthAnchor.constraint(equalToConstant: 20),
            checkmarkImageView.heightAnchor.constraint(equalToConstant: 20)
        ])
    }

    func configure(with language: Language, isSelected: Bool) {
        nativeNameLabel.text = language.nativeName
        englishNameLabel.text = language.displayText
        checkmarkImageView.isHidden = !isSelected
    }
}
```

**Visual Output (Consistent Left-Aligned Layout):**

```
┌─────────────────────────────────┐
│ Select Language            [✕]  │
├─────────────────────────────────┤
│ ✓ English                       │
│   English                       │
├─────────────────────────────────┤
│   हिन्दी                         │
│   Hindi                         │
├─────────────────────────────────┤
│   العربية                       │
│   Arabic                        │
├─────────────────────────────────┤
│   Español                       │
│   Spanish                       │
└─────────────────────────────────┘
Note: All languages display with consistent
left-aligned text, no RTL-specific layout.
```

### Complete Language Change Flow

#### DrawerViewController with Language Change Menu
```swift
// DrawerViewController.swift - Language Change Menu Integration
import UIKit

class DrawerViewController: UIViewController {

    private let languageManager = LanguageManager.shared
    private var isChangingLanguage = false

    // MARK: - UI Components
    private lazy var languageMenuItem: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(languageMenuItemTapped))
        view.addGestureRecognizer(tapGesture)

        return view
    }()

    private lazy var languageMenuLabel: UILabel = {
        let label = UILabel()
        label.text = "🌐 Change Language"
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private lazy var currentLanguageLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private lazy var activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupLanguageObserver()
        updateLanguageDisplay()
    }

    // MARK: - Setup
    private func setupUI() {
        view.addSubview(languageMenuItem)
        languageMenuItem.addSubview(languageMenuLabel)
        languageMenuItem.addSubview(currentLanguageLabel)
        languageMenuItem.addSubview(activityIndicator)

        NSLayoutConstraint.activate([
            languageMenuItem.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            languageMenuItem.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            languageMenuItem.heightAnchor.constraint(equalToConstant: 60),

            languageMenuLabel.topAnchor.constraint(equalTo: languageMenuItem.topAnchor, constant: 8),
            languageMenuLabel.leadingAnchor.constraint(equalTo: languageMenuItem.leadingAnchor),

            currentLanguageLabel.topAnchor.constraint(equalTo: languageMenuLabel.bottomAnchor, constant: 4),
            currentLanguageLabel.leadingAnchor.constraint(equalTo: languageMenuItem.leadingAnchor),

            activityIndicator.centerYAnchor.constraint(equalTo: languageMenuItem.centerYAnchor),
            activityIndicator.trailingAnchor.constraint(equalTo: languageMenuItem.trailingAnchor)
        ])
    }

    private func setupLanguageObserver() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(languageDidChange),
            name: .languageDidChange,
            object: nil
        )
    }

    @objc private func languageDidChange() {
        updateLanguageDisplay()
        activityIndicator.stopAnimating()
        isChangingLanguage = false
    }

    private func updateLanguageDisplay() {
        let lang = languageManager.currentLanguage
        // Display format: "Hindi (हिन्दी)" or "English (English)"
        currentLanguageLabel.text = "\(lang.displayText) (\(lang.nativeName))"
    }

    // MARK: - Actions
    @objc private func languageMenuItemTapped() {
        guard !isChangingLanguage else { return }

        // Instantiate from Storyboard
        guard let picker = LanguagePickerViewController.instantiate() else {
            print("Failed to instantiate LanguagePickerViewController from Storyboard")
            return
        }

        picker.delegate = self
        picker.modalPresentationStyle = .pageSheet

        present(picker, animated: true)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

// MARK: - LanguagePickerDelegate
extension DrawerViewController: LanguagePickerDelegate {

    /**
     * Handles language selection from the language picker modal
     * Calls setSDKLanguage API and waits for onSetLanguageResponse delegate callback
     */
    func languagePickerDidSelectLanguage(_ language: Language) {
        print("DrawerViewController - Language selected: \(language.displayText)")

        // Call LanguageManager to change language
        LanguageManager.shared.changeLanguage(language)

        // Show loading indicator
        activityIndicator.startAnimating()
        isChangingLanguage = true
    }

    func languagePickerDidCancel() {
        print("DrawerViewController - Language picker cancelled")

        // Check if the selected language is the same as current
        if language.lang == languageManager.currentLanguage.lang {
            print("DrawerViewController - Selected language is same as current, skipping API call")
            return
        }

        isChangingLanguage = true
        activityIndicator.startAnimating()

        print("DrawerViewController - Calling setSDKLanguage API: localeCode=\(language.lang), direction=\(language.direction)")

        // Call setSDKLanguage API
        // The sync response only indicates if the API call was accepted
        RELIDService.shared.setSDKLanguage(
            localeCode: language.lang,
            languageDirection: language.direction
        ) { [weak self] result in
            DispatchQueue.main.async {
                self?.isChangingLanguage = false
                self?.activityIndicator.stopAnimating()

                switch result {
                case .success:
                    // Sync response successful means API accepted the request
                    // The actual language change result will come via onSetLanguageResponse delegate
                    // RELIDService's delegate method will:
                    // - Update the LanguageManager if successful
                    // - Show success/error alert to the user
                    print("DrawerViewController - Language change request submitted, waiting for onSetLanguageResponse delegate")

                case .failure(let error):
                    print("DrawerViewController - SetSDKLanguage sync error: \(error)")

                    self?.showAlert(
                        title: "Language Change Error",
                        message: "Failed to change language: \(error.errorString) (\(error.longErrorCode))"
                    )
                }
            }
        }
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
```

### Type Definitions

#### Customer Language Types
```swift
// Language.swift - Customer Language Struct (Separate from SDK)
import Foundation
import RELID

/**
 * Customer Language Structure
 * Separate from SDK's RDNASupportedLanguage - optimized for customer UI
 */
struct Language {
    let lang: String           // Full locale code: "en-US", "hi-IN", "ar-SA", "es-ES"
    let displayText: String    // Display name: "English", "Hindi", "Arabic", "Spanish"
    let nativeName: String     // Native script: "English", "हिन्दी", "العربية", "Español"
    let direction: RDNALanguageDirection  // .RDNA_LOCALE_LTR or .RDNA_LOCALE_RTL
    let isRTL: Bool            // Helper for UI decisions
}
```

#### SDK Language Types
```swift
// RDNAModels.swift - SDK Language Response Types
import Foundation

/**
 * Set Language Response Data
 * Response from onSetLanguageResponse delegate containing updated language configuration
 */
struct RDNASetLanguageResponse {
    let localeCode: String                         // "es-ES"
    let localeName: String                         // "Spanish"
    let languageDirection: String                  // "LTR" or "RTL"
    let supportedLanguages: [RDNASupportedLanguage] // All available languages from SDK
    let appMessages: [String: Any]                 // Localized app messages
    let status: RDNAStatus                         // Status code and message
    let error: RDNAError                           // Error code and string
}

/**
 * SDK Supported Language Structure
 * From SDK's initialize response and setLanguageResponse
 */
struct RDNASupportedLanguage {
    let lang: String           // Full locale: "en-US", "hi-IN"
    let displayText: String    // English name: "English", "Hindi"
    let direction: String      // "LTR" or "RTL"
}

// Status and Error structures
struct RDNAStatus {
    let statusCode: Int
    let statusMessage: String
}

struct RDNAError: Error {
    let longErrorCode: Int
    let shortErrorCode: String
    let errorString: String
}

// Sync Response
struct RDNASyncResponse {
    let error: RDNAError
}
```

### Utility Functions

#### Language Configuration Utilities
```swift
// LanguageConfig.swift - Language Conversion and Lookup Utilities
import Foundation
import RELID

struct LanguageConfig {

    /**
     * Default Hardcoded Languages
     * Shown before SDK initialization completes
     * Using full locale codes for consistency with SDK
     */
    static let defaultSupportedLanguages: [Language] = [
        Language(
            lang: "en-US",
            displayText: "English",
            nativeName: "English",
            direction: .RDNA_LOCALE_LTR,
            isRTL: false
        ),
        Language(
            lang: "hi-IN",
            displayText: "Hindi",
            nativeName: "हिन्दी",
            direction: .RDNA_LOCALE_LTR,
            isRTL: false
        ),
        Language(
            lang: "es-ES",
            displayText: "Spanish",
            nativeName: "Español",
            direction: .RDNA_LOCALE_LTR,
            isRTL: false
        )
    ]

    static let defaultLanguage: Language = defaultSupportedLanguages[0] // English

    /**
     * Native Name Lookup Table
     * SDK doesn't provide native names, so we maintain this hardcoded mapping
     */
    private static let nativeNameLookup: [String: String] = [
        "en": "English",
        "hi": "हिन्दी",
        "ar": "العربية",
        "es": "Español",
        "fr": "Français",
        // Add more as needed
    ]

    /**
     * Convert SDK's RDNASupportedLanguage to Customer's Language struct
     * Maps SDK response format to customer UI format with native names
     */
    static func convertSDKLanguage(_ sdkLang: RDNASupportedLanguage) -> Language {
        let directionEnum: RDNALanguageDirection = sdkLang.direction == "RTL" ? .RDNA_LOCALE_RTL : .RDNA_LOCALE_LTR
        let isRTL = sdkLang.direction == "RTL"
        let baseCode = sdkLang.lang.components(separatedBy: "-").first ?? "en"
        let nativeName = nativeNameLookup[baseCode] ?? sdkLang.displayText

        return Language(
            lang: sdkLang.lang,
            displayText: sdkLang.displayText,
            nativeName: nativeName,
            direction: directionEnum,
            isRTL: isRTL
        )
    }

    /**
     * Get language by locale code
     * Tries exact match first, then base code match
     */
    static func getLanguage(byCode langCode: String, from languages: [Language]) -> Language? {
        // Try exact match first
        if let found = languages.first(where: { $0.lang == langCode }) {
            return found
        }

        // If not found, try matching base code (e.g., "en" matches "en-US")
        let baseCode = langCode.components(separatedBy: "-").first ?? ""
        if let found = languages.first(where: { $0.lang.hasPrefix(baseCode) }) {
            return found
        }

        return defaultLanguage
    }

    /**
     * Extract short language code for SDK initOptions
     * SDK initOptions expects short codes like "en", "hi", "ar"
     */
    static func getShortLanguageCode(from fullLocale: String) -> String {
        return fullLocale.components(separatedBy: "-").first ?? "en" // "en-US" → "en"
    }
}
```

#### Language Persistence Utilities
```swift
// LanguageStorage.swift - UserDefaults Persistence
import Foundation

enum LanguageStorageError: Error {
    case saveFailed
    case loadFailed
}

struct LanguageStorage {

    private static let languageStorageKey = "app_language_preference"

    /**
     * Save language preference to UserDefaults
     */
    static func save(languageCode: String) throws {
        UserDefaults.standard.set(languageCode, forKey: languageStorageKey)

        if UserDefaults.standard.synchronize() {
            print("LanguageStorage - Saved language: \(languageCode)")
        } else {
            print("LanguageStorage - Error saving language")
            throw LanguageStorageError.saveFailed
        }
    }

    /**
     * Load language preference from UserDefaults
     */
    static func load() -> String? {
        let languageCode = UserDefaults.standard.string(forKey: languageStorageKey)
        print("LanguageStorage - Loaded language: \(languageCode ?? "nil")")
        return languageCode
    }

    /**
     * Clear saved language preference
     */
    static func clear() {
        UserDefaults.standard.removeObject(forKey: languageStorageKey)
        UserDefaults.standard.synchronize()
        print("LanguageStorage - Cleared language preference")
    }
}
```

### Native Localization Files

#### iOS Localization (.strings)
```
// RELID.xcframework/ios-arm64/RELID.framework/en.lproj/RELID.strings
/* English Error Messages */
"RDNA_ERR_12345" = "SDK initialization failed";
"RDNA_ERR_67890" = "Network connection error";

// RELID.xcframework/ios-arm64/RELID.framework/es.lproj/RELID.strings
/* Spanish Error Messages */
"RDNA_ERR_12345" = "Error de inicialización del SDK";
"RDNA_ERR_67890" = "Error de conexión de red";

// RELID.xcframework/ios-arm64/RELID.framework/hi.lproj/RELID.strings
/* Hindi Error Messages */
"RDNA_ERR_12345" = "SDK प्रारंभीकरण विफल";
"RDNA_ERR_67890" = "नेटवर्क कनेक्शन त्रुटि";
```

---

## 📚 Related Documentation

### Official REL-ID Internationalization APIs
- **[SDK Initialization API](https://developer.uniken.com/docs/internationalization)** - Complete API reference for SDK initialization with language preferences
- **[Set SDK Language API](https://developer.uniken.com/docs/internationalization)** - Comprehensive guide for dynamic language switching
- **[Language Events API](https://developer.uniken.com/docs/internationalization)** - Delegate callback documentation for language response events

### REL-ID Developer Resources
- **[REL-ID Developer Portal](https://developer.uniken.com/)** - Main developer documentation hub

### iOS/Swift Resources
- **[Swift Documentation](https://swift.org/documentation/)** - Official Swift language documentation
- **[iOS Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)** - Apple's design guidelines for iOS apps
- **[UIKit Documentation](https://developer.apple.com/documentation/uikit)** - UIKit framework reference
- **[UserDefaults Documentation](https://developer.apple.com/documentation/foundation/userdefaults)** - UserDefaults API for data persistence
- **[NotificationCenter Documentation](https://developer.apple.com/documentation/foundation/notificationcenter)** - NotificationCenter for observer pattern

---

**🌐 Congratulations! You've mastered Internationalization with REL-ID SDK!**

*You're now equipped to implement production-ready multi-language iOS applications with proper SDK integration, dynamic language switching, and native platform localization. Use this knowledge to create globally accessible experiences that provide users with seamless language management across initialization and runtime, while maintaining proper error handling through native localization files.*
