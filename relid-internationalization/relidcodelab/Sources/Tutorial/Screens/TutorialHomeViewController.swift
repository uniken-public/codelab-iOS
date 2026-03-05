//
//  TutorialHomeViewController.swift
//  relidcodelab
//
//  Purpose: Main initialization screen with SDK version display and initialize button
//  Architecture: Simple ViewController, direct SDK calls, closure-based events
//

import UIKit
import RELID

/// TutorialHomeViewController - Main screen for SDK initialization
/// Mirrors: TutorialHomeScreen.tsx functionality
class TutorialHomeViewController: UIViewController {

    // MARK: - IBOutlets
    // These will be connected in Storyboard

    @IBOutlet weak var sdkVersionLabel: UILabel!
    @IBOutlet weak var initializeButton: UIButton!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var progressContainerView: UIView!
    @IBOutlet weak var progressLabel: UILabel!

    // INTERNATIONALIZATION: Language selection UI
    @IBOutlet weak var languageButton: UIButton!
    @IBOutlet weak var currentLanguageLabel: UILabel!

    // MARK: - Properties (from RN useState)

    private var sdkVersion: String = "Loading..." {
        didSet {
            sdkVersionLabel?.text = sdkVersion
        }
    }

    private var isInitializing: Bool = false {
        didSet {
            updateUI()
        }
    }

    private var progressMessage: String = "" {
        didSet {
            progressLabel?.text = progressMessage.isEmpty ? "RDNA initialization in progress..." : progressMessage
        }
    }

    // Language UI elements are now defined as IBOutlets above (connected in Storyboard)

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupLanguageButton()
        loadSDKVersion()
        loadCurrentLanguage()
        setupCallbackHandlers()
        registerForLanguageChanges()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        // Reset state when returning to this screen (e.g., after logout)
        // This ensures the button is not stuck in loading state
        isInitializing = false
        progressMessage = ""

        // Reload SDK version in case it changed
        loadSDKVersion()
    }

    // MARK: - Setup

    private func setupUI() {
        // Match RN styles - Phase 1 analysis
        view.backgroundColor = UIColor(hex: "#f8fafc")

        // Progress container initially hidden
        progressContainerView?.isHidden = true
        progressContainerView?.backgroundColor = UIColor(hex: "#eff6ff")
        progressContainerView?.layer.cornerRadius = 8
        progressContainerView?.layer.borderWidth = 4
        progressContainerView?.layer.borderColor = UIColor(hex: "#2563eb")?.cgColor

        // Initialize button styling
        initializeButton?.backgroundColor = UIColor(hex: "#16a34a")
        initializeButton?.layer.cornerRadius = 8
        initializeButton?.layer.shadowColor = UIColor.black.cgColor
        initializeButton?.layer.shadowOffset = CGSize(width: 0, height: 2)
        initializeButton?.layer.shadowOpacity = 0.1
        initializeButton?.layer.shadowRadius = 4

        // Activity indicator
        activityIndicator?.hidesWhenStopped = true
        activityIndicator?.style = .medium
    }

    private func setupLanguageButton() {
        // Apply styling to language button (UI is created in Storyboard)
        // Note: Most styling is done in Storyboard, but some runtime styling is applied here
        languageButton?.backgroundColor = UIColor(hex: "#3b82f6")
        languageButton?.layer.cornerRadius = 8
        languageButton?.setTitleColor(.white, for: .normal)

        // Current language label styling
        currentLanguageLabel?.font = .systemFont(ofSize: 14, weight: .regular)
        currentLanguageLabel?.textColor = .secondaryLabel
        currentLanguageLabel?.textAlignment = .center
        currentLanguageLabel?.numberOfLines = 0
    }

    private func loadCurrentLanguage() {
        // Get current language from LanguageManager
        let currentLang = LanguageManager.shared.currentLanguage
        updateLanguageLabel(currentLang)
    }

    private func updateLanguageLabel(_ language: Language) {
        // Display: "English (English)" or "Arabic (العربية)"
        currentLanguageLabel.text = "\(language.displayText) (\(language.nativeName))"

        // Apply RTL layout if needed
        if language.isRTL {
            currentLanguageLabel.textAlignment = .right
        } else {
            currentLanguageLabel.textAlignment = .center
        }
    }

    private func registerForLanguageChanges() {
        // Register for language change notifications
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleLanguageChange),
            name: LanguageManager.languageDidChangeNotification,
            object: nil
        )

        // Register for language change failures
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleLanguageChangeFailed),
            name: LanguageManager.languageChangeFailedNotification,
            object: nil
        )
    }

    private func setupCallbackHandlers() {
        // onInitializeProgress
        RDNADelegateManager.shared.onInitializeProgress = { [weak self] status in
            let message = ProgressHelper.getProgressMessage(from: status)
            self?.progressMessage = message
        }

        // onInitializeError
        RDNADelegateManager.shared.onInitializeError = { [weak self] error in
            print("TutorialHomeViewController - Received initialize error: \(error.errorString)")

            // Update UI
            self?.isInitializing = false
            self?.progressMessage = ""

            // Navigate to error screen (RN: lines 47-51)
            self?.navigateToErrorScreen(
                shortErrorCode: Int(error.errorCode.rawValue),
                longErrorCode: Int(error.longErrorCode),
                errorString: error.errorString
            )
        }
    }

    private func loadSDKVersion() {
        // RN: loadSDKVersion() lines 66-74
        sdkVersion = RDNAService.shared.getSDKVersion()
    }

    private func updateUI() {
        // Update button and progress visibility based on isInitializing
        if isInitializing {
            initializeButton?.isEnabled = false
            initializeButton?.backgroundColor = UIColor(hex: "#9ca3af")
            activityIndicator?.startAnimating()
            progressContainerView?.isHidden = false
        } else {
            initializeButton?.isEnabled = true
            initializeButton?.backgroundColor = UIColor(hex: "#16a34a")
            activityIndicator?.stopAnimating()
            progressContainerView?.isHidden = true
        }
    }

    // MARK: - Actions (from RN onPress handlers)

    @IBAction func initializeButtonTapped(_ sender: UIButton) {
        handleInitializePress()
    }

    @IBAction func languageButtonTapped(_ sender: UIButton) {
        print("TutorialHomeViewController - Language button tapped")
        showLanguagePicker()
    }

    @objc private func handleLanguageChange(_ notification: Notification) {
        // Language changed via LanguageManager
        if let userInfo = notification.userInfo,
           let newLanguage = userInfo["currentLanguage"] as? Language {
            print("TutorialHomeViewController - Language changed to: \(newLanguage.displayText)")
            updateLanguageLabel(newLanguage)
        }
    }

    @objc private func handleLanguageChangeFailed(_ notification: Notification) {
        // Language change failed
        if let userInfo = notification.userInfo,
           let error = userInfo["error"] as? String {
            print("TutorialHomeViewController - Language change failed: \(error)")

            showAlert(
                title: "Language Change Failed",
                message: error
            )
        }
    }

    // MARK: - Language Selection

    private func showLanguagePicker() {
        print("TutorialHomeViewController - Showing language picker")

        // Get current language and supported languages from LanguageManager
        let currentLang = LanguageManager.shared.currentLanguage
        let supportedLangs = LanguageManager.shared.supportedLanguages

        // Load language picker from storyboard
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let languagePicker = storyboard.instantiateViewController(withIdentifier: "LanguagePickerViewController") as? LanguagePickerViewController else {
            print("TutorialHomeViewController - Failed to load LanguagePickerViewController from storyboard")
            return
        }

        // Configure with languages
        languagePicker.configure(languages: supportedLangs, currentLanguage: currentLang)
        languagePicker.delegate = self

        // Configure modal presentation
        languagePicker.modalPresentationStyle = .pageSheet
        if #available(iOS 15.0, *) {
            if let sheet = languagePicker.sheetPresentationController {
                sheet.detents = [.medium(), .large()]
                sheet.prefersGrabberVisible = true
            }
        }

        // Present as modal
        present(languagePicker, animated: true, completion: nil)
    }

    // MARK: - Business Logic

    /// Handle initialize button press
    /// Transformed from: handleInitializePress() in RN (lines 76-126)
    /// Handle initialize button press
    /// Transformed from: handleInitializePress() in RN (lines 76-126)
    private func handleInitializePress() {
        if isInitializing { return }

        isInitializing = true
        progressMessage = "Starting RDNA initialization..."

        print("TutorialHomeViewController - User clicked Initialize - Starting RDNA...")

        // ========================================
        // CONFIGURE SDK INITIALIZATION OPTIONS
        // ========================================
        // Customers: Customize this section based on your application requirements
        // If you don't provide initOptions, the SDK will use default values

        // OPTION 1: Use default configuration (recommended for most apps)
        // Simply call: RDNAService.shared.initialize { error in ... }
        // This uses: localeCode='', languageDirection=LTR, location required but not mandatory, telemetry disabled

        // OPTION 2: Customize configuration for your app needs
        // Example scenarios:

        // Scenario A: Arabic/RTL language support
        // let language = "ar"  // Get from your i18n system (e.g., NSLocalizedString, UserDefaults, Locale.current)
        // let languageDirection: RDNALanguageDirection = ["ar", "he", "fa", "ur"].contains(language) ? .RDNA_LOCALE_RTL : .RDNA_LOCALE_LTR

        // INTERNATIONALIZATION: Get current language from LanguageManager
        let currentLang = LanguageManager.shared.currentLanguage
        let language = currentLang.lang           // e.g., "en-US", "ar-SA", "hi-IN"
        let languageDirection = currentLang.languageDirection  // LTR or RTL from Language model

        // Scenario C: Location permission configuration
        // Set based on your app's requirements for location-based risk analysis
        let requireLocationPermission = true   // Does your app need location for fraud detection?
        let locationIsMandatory = true        // If false, SDK works with limited functionality without location

        // Scenario D: OpenTelemetry (OTel) configuration
        // Enable only if your organization uses OpenTelemetry for distributed tracing
        let enableTelemetry = false  // Set to true for enterprise monitoring and observability

        // Build the initOptions configuration object
        let initOptions = RDNAInitOptions()

        // Language configuration
        let langOptions = RDNAinternationalizationOptions()
        langOptions.localeCode = language               // ISO 639-1 code: 'en', 'ar', 'es', 'fr', etc. (empty string defaults to 'en')
        langOptions.localeName = language               // Display name for the locale
        langOptions.languageDirection = languageDirection  // LTR or RTL
        initOptions.internationalizationOptions = langOptions

        // Permission configuration
        let permOptions = RDNAPermissionOptions()
        permOptions.isLocationPermissionRequired = requireLocationPermission
        permOptions.isLocationPermissionMandatory = locationIsMandatory
        initOptions.permissionOptions = permOptions

        // OpenTelemetry configuration
        let otelConfig = RDNAOtelConfig()
        otelConfig.otelHTTPEndpointURL = enableTelemetry ? "https://your-otel-collector.example.com" : ""
        otelConfig.enableEncoding = ""
        otelConfig.disableTrace = enableTelemetry ? 0 : 1  // 0 = enabled, 1 = disabled
        otelConfig.otelTraceFlushTimeout = 0
        initOptions.otelConfig = otelConfig

        print("TutorialHomeViewController - Initializing with custom options")
        print("Language: \(language), Direction: \(languageDirection.rawValue)")
        print("Location Required: \(requireLocationPermission), Mandatory: \(locationIsMandatory)")

        // Call RDNAService.initialize() with custom configuration
        // Pass initOptions to customize SDK behavior
        // Or call without parameters: RDNAService.shared.initialize { ... } to use defaults
        // Connection profile is loaded automatically inside RDNAService
        // Completion handler is called on main thread automatically
        RDNAService.shared.initialize(initOptions: initOptions) { [weak self] error in
            // This completion is already on main thread (handled by RDNAService)

            // Check error response (RN: .then()/.catch() pattern lines 94-125)
            if error.longErrorCode != 0 {
                print("TutorialHomeViewController - RDNA initialization failed")
                print("Error: \(error.errorString), Long: \(error.longErrorCode), Short: \(error.errorCode.rawValue)")

                self?.isInitializing = false
                self?.progressMessage = ""

                // Show alert for specific error codes (RN: lines 109-124)
                self?.showAlert(
                    title: "Initialization Failed",
                    message: "\(error.errorString)\n\nError Codes:\nLong: \(error.longErrorCode)\nShort: \(error.errorCode.rawValue)"
                )
            } else {
                print("TutorialHomeViewController - RDNA initialization started successfully")
                // Success callback will be handled via RDNADelegateManager.onInitialized
                // (registered in AppCoordinator)
            }
        }
    }

    // MARK: - Navigation

    private func navigateToErrorScreen(shortErrorCode: Int, longErrorCode: Int, errorString: String) {
        // Navigation will be handled by AppCoordinator
        // For now, use storyboard segue or manual navigation
        AppCoordinator.shared.showTutorialError(
            shortErrorCode: shortErrorCode,
            longErrorCode: longErrorCode,
            errorString: errorString
        )
    }

    // MARK: - Helper Methods

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    // MARK: - Deinit (cleanup)

    deinit {
        // Cleanup event handlers (RN: useEffect cleanup lines 54-63)
        RDNADelegateManager.shared.onInitializeProgress = nil
        RDNADelegateManager.shared.onInitializeError = nil

        // Cleanup notification observers
        NotificationCenter.default.removeObserver(self)
    }
}

// MARK: - LanguagePickerDelegate

extension TutorialHomeViewController: LanguagePickerDelegate {

    func languagePickerDidSelectLanguage(_ language: Language) {
        print("TutorialHomeViewController - User selected language: \(language.displayText)")

        // BEFORE SDK initialization: Just update local state, don't call SDK API
        // Language will be passed to SDK via initOptions when user clicks "Initialize"
        LanguageManager.shared.selectLanguage(language)
    }

    func languagePickerDidCancel() {
        print("TutorialHomeViewController - User cancelled language selection")
    }
}
