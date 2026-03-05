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

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadSDKVersion()
        setupCallbackHandlers()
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

    // MARK: - Business Logic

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

        // Scenario B: English/LTR language support (default)
        let language = "en"  // TODO: Replace with dynamic language from your app's localization system
        //let languageDirection = RDNALanguageDirection(rawValue: 0)!  // 0 = LTR (Left-to-Right), 1 = RTL (Right-to-Left)
        
        let languageDirection: RDNALanguageDirection = .LOCALE_LTR  // 0 = .LOCALE_LTR (Left-to-Right), 1 = .LOCALE_RTL (Right-to-Left)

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
    }
}

// MARK: - UIColor Extension (for hex colors)

extension UIColor {
    convenience init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0
        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else { return nil }

        let r = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
        let g = CGFloat((rgb & 0x00FF00) >> 8) / 255.0
        let b = CGFloat(rgb & 0x0000FF) / 255.0

        self.init(red: r, green: g, blue: b, alpha: 1.0)
    }
}
