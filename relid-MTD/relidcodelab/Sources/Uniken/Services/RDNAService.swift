//
//  RDNAService.swift
//  relidcodelab
//
//  Transformed from: reactnative/relid-initialize/src/uniken/services/rdnaService.ts
//  Purpose: Simple wrapper for RELID SDK methods
//  Architecture: Singleton pattern, direct SDK calls
//

import Foundation
import RELID

/// RDNAService - Simple wrapper for RELID SDK
/// Focus: SDK integration teaching, not iOS architecture
class RDNAService {

    // MARK: - Singleton

    static let shared = RDNAService()

    private let rdna = RDNA.sharedInstance()

    private init() {}

    // MARK: - SDK Methods (Verified against RDNA.h)

    /// Get SDK Version
    /// VERIFIED: RDNA.h line 808 - CLASS METHOD (+)
    /// - Returns: SDK version string (e.g., "3.2.0")
    func getSDKVersion() -> String {
        // ⚠️ Class method, call on RDNA class directly
        return RDNA.getSDKVersion()
    }

    /// Initialize SDK (on background thread)
    /// VERIFIED: RDNA.h lines 656-666
    /// Loads connection profile automatically from agent_info.json
    /// - Parameters:
    ///   - cipherSpec: Cipher specification (default: "" - empty, SDK uses default)
    ///   - cipherSalt: Cipher salt (default: "" - empty, SDK uses default)
    ///   - loggingLevel: SDK logging level (default: .NO_LOGS)
    ///   - completion: Completion handler called on main thread with RDNAError
    func initialize(
        cipherSpec: String = "",
        cipherSalt: String = "",
        loggingLevel: RDNALoggingLevel = .NO_LOGS,
        completion: @escaping (RDNAError) -> Void
    ) {
        // Run SDK initialization on background thread to avoid blocking UI
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }

            // Load connection profile from agent_info.json
            let profile: ConnectionProfile
            do {
                profile = try ConnectionProfileParser.loadFromJSON()
                print("RDNAService - Connection profile loaded successfully")
                print("RelId: \(profile.relId)")
                print("Host: \(profile.host)")
                print("Port: \(profile.port)")
            } catch {
                // Connection profile parsing failed
                let rdnaError = RDNAError()
                rdnaError.longErrorCode = -1
                rdnaError.errorCode = .ERR_INVALID_AGENT_INFO
                rdnaError.errorString = "Failed to load connection profile: \(error.localizedDescription)"

                // Return error on main thread
                DispatchQueue.main.async {
                    completion(rdnaError)
                }
                return
            }

            // ⚠️ Port conversion: String → UInt16
            guard let portNumber = UInt16(profile.port) else {
                let rdnaError = RDNAError()
                rdnaError.longErrorCode = -1
                rdnaError.errorCode = .ERR_INVALID_PORTNUM
                rdnaError.errorString = "Invalid port number: \(profile.port)"

                // Return error on main thread
                DispatchQueue.main.async {
                    completion(rdnaError)
                }
                return
            }

            // ⚠️ SDK requires NSNull() for optional parameters, NOT nil
            // Check SDK_TYPE_MAPPINGS.md for details
            let error = self.rdna.initialize(
                profile.relId,
                callbacks: RDNADelegateManager.shared,
                gatewayHost: profile.host,
                gatewayPort: portNumber,
                cipherSpec: cipherSpec,
                cipherSalt: cipherSalt,
                proxySettings: nil,
                rdnasslCertificate: nil,
                dnsServerList: nil,
                rdnaLoggingLevel: loggingLevel,
                appContext:self  // ⚠️ Use NSNull(), NOT nil!
            )

            // Return result on main thread
            DispatchQueue.main.async {
                completion(error)
            }
        }
    }

    /// Initialize SDK with advanced configuration options (on background thread)
    /// VERIFIED: RDNA.h lines 131-146
    /// Loads connection profile automatically from agent_info.json
    /// - Parameters:
    ///   - cipherSpec: Cipher specification (default: "" - empty, SDK uses default)
    ///   - cipherSalt: Cipher salt (default: "" - empty, SDK uses default)
    ///   - loggingLevel: SDK logging level (default: .NO_LOGS)
    ///   - initOptions: Optional configuration for language, permissions, and telemetry.
    ///                  If not provided, uses default values suitable for most applications
    ///   - completion: Completion handler called on main thread with RDNAError
    ///
    /// Example usage:
    /// ```swift
    /// // Basic initialization (uses defaults)
    /// RDNAService.shared.initialize { error in
    ///     // handle result
    /// }
    ///
    /// // Advanced initialization with custom configuration
    /// let initOptions = RDNAInitOptions()
    ///
    /// // Language configuration
    /// let langOptions = RDNAinternationalizationOptions()
    /// langOptions.localeCode = "ar"           // ISO 639-1 code: 'en', 'ar', 'es', etc.
    /// langOptions.localeName = "Arabic"       // Display name for the locale
    /// langOptions.languageDirection = .RDNA_LOCALE_RTL  // RTL for Arabic
    /// initOptions.internationalizationOptions = langOptions
    ///
    /// // Permission configuration
    /// let permOptions = RDNAPermissionOptions()
    /// permOptions.isLocationPermissionRequired = true    // Request location permission
    /// permOptions.isLocationPermissionMandatory = false  // SDK can work without it
    /// initOptions.permissionOptions = permOptions
    ///
    /// // OpenTelemetry configuration
    /// let otelConfig = RDNAOtelConfig()
    /// otelConfig.otelHTTPEndpointURL = ""      // Empty = disabled
    /// otelConfig.enableEncoding = ""
    /// otelConfig.disableTrace = 1              // 1 = disabled, 0 = enabled
    /// otelConfig.otelTraceFlushTimeout = 0
    /// initOptions.otelConfig = otelConfig
    ///
    /// RDNAService.shared.initialize(initOptions: initOptions) { error in
    ///     // handle result
    /// }
    /// ```
    func initialize(
        cipherSpec: String = "",
        cipherSalt: String = "",
        loggingLevel: RDNALoggingLevel = .NO_LOGS,
        initOptions: RDNAInitOptions? = nil,
        completion: @escaping (RDNAError) -> Void
    ) {
        // Run SDK initialization on background thread to avoid blocking UI
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }

            // Load connection profile from agent_info.json
            let profile: ConnectionProfile
            do {
                profile = try ConnectionProfileParser.loadFromJSON()
                print("RDNAService - Connection profile loaded successfully")
                print("RelId: \(profile.relId)")
                print("Host: \(profile.host)")
                print("Port: \(profile.port)")
            } catch {
                // Connection profile parsing failed
                let rdnaError = RDNAError()
                rdnaError.longErrorCode = -1
                rdnaError.errorCode = .ERR_INVALID_AGENT_INFO
                rdnaError.errorString = "Failed to load connection profile: \(error.localizedDescription)"

                // Return error on main thread
                DispatchQueue.main.async {
                    completion(rdnaError)
                }
                return
            }

            // ⚠️ Port conversion: String → UInt16
            guard let portNumber = UInt16(profile.port) else {
                let rdnaError = RDNAError()
                rdnaError.longErrorCode = -1
                rdnaError.errorCode = .ERR_INVALID_PORTNUM
                rdnaError.errorString = "Invalid port number: \(profile.port)"

                // Return error on main thread
                DispatchQueue.main.async {
                    completion(rdnaError)
                }
                return
            }

            // If no initOptions provided, create empty object with SDK defaults
            // SDK will internally set default values:
            // - Language: Empty (SDK defaults to 'en'), LTR direction
            // - Permissions: Location required but not mandatory
            // - Telemetry: Disabled (disableTrace: 1)
            let finalInitOptions: RDNAInitOptions
            if let providedOptions = initOptions {
                finalInitOptions = providedOptions
                print("RDNAService - Using provided initOptions")
            } else {
                // Create empty initOptions - SDK sets defaults internally
                finalInitOptions = RDNAInitOptions()
                print("RDNAService - Using default initOptions (SDK defaults)")
            }

            print("RDNAService - Starting initialization with initOptions")

            // Call SDK initialize with initOptions parameter
            // ⚠️ This uses the extended initialize method that accepts RDNAInitOptions
            // ⚠️ Note: This method signature requires Int32 for loggingLevel, not RDNALoggingLevel enum
            let error = self.rdna.initialize(
                profile.relId,
                callbacks: RDNADelegateManager.shared,
                gatewayHost: profile.host,
                gatewayPort: portNumber,
                cipherSpec: cipherSpec,
                cipherSalt: cipherSalt,
                proxySettings: nil,
                rdnasslCertificate: nil,
                dnsServerList: nil,
                rdnaLoggingLevel: Int32(loggingLevel.rawValue),
                appContext: self,
                rdnaInitOptions: finalInitOptions
            )

            // Return result on main thread
            DispatchQueue.main.async {
                completion(error)
            }
        }



    }
    /// Take Action on Threats (MTD-SPECIFIC!)
    /// - Parameter threats: Array of RDNAThreat objects with modified shouldProceedWithThreats values
    /// - Returns: RDNAError indicating success or failure
    func takeActionOnThreats(_ threats: [RDNAThreat]) -> RDNAError {
        // ⚠️ Call SDK method directly - synchronous API
        let error = rdna.takeAction(on: threats)
        return error
    }
}
