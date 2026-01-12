//
//  PushNotificationManager.swift
//  relidcodelab
//
//  Transformed from: relid-push-notification-token/src/uniken/services/pushNotificationService.ts
//  Purpose: Handle FCM and APNS token registration for iOS push notifications
//  Architecture: Singleton pattern, supports both FCM and APNS tokens
//
//  Key Differences from React Native:
//  - RN uses @react-native-firebase/messaging NPM package
//  - iOS uses Firebase/Messaging CocoaPod
//  - Both get FCM token via Firebase SDK
//  - iOS: Firebase handles APNS registration internally
//  - Token is received via MessagingDelegate.didReceiveRegistrationToken
//  - Token is stored and returned via getDeviceToken() callback
//

import Foundation
import Firebase
import FirebaseMessaging
import UserNotifications

/// Push Notification Manager
/// Handles FCM token registration for REL-ID SDK
///
/// This manager:
/// 1. Configures Firebase SDK
/// 2. Requests notification permissions
/// 3. Registers for remote notifications (APNS handled by Firebase)
/// 4. Receives FCM token via MessagingDelegate
/// 5. Stores token for SDK's getDeviceToken() callback
/// 6. Handles token refresh automatically
class PushNotificationManager: NSObject {

    // MARK: - Singleton

    static let shared = PushNotificationManager()

    private override init() {
        super.init()
    }

    // MARK: - Properties

    private var apnsToken: String?  // Apple Push Notification Service token (64 chars hex)
    private var fcmToken: String?   // Firebase Cloud Messaging token (140+ chars)
    private var isInitialized = false

    /// Token type for getDeviceToken()
    enum TokenType {
        case apns  // Raw APNS token
        case fcm   // Firebase Cloud Messaging token (recommended)
    }

    // MARK: - Public Methods

    /// Initialize FCM and register for push notifications
    /// Equivalent to RN's pushNotificationService.initialize()
    func initialize() {
        if isInitialized {
            print("PushNotificationManager - Already initialized")
            return
        }

        print("PushNotificationManager - Starting FCM initialization for iOS")

        // Configure Firebase (if not already configured)
        if FirebaseApp.app() == nil {
            print("PushNotificationManager - Configuring Firebase")
            FirebaseApp.configure()
        } else {
            print("PushNotificationManager - Firebase already configured")
        }

        // Set messaging delegate
        Messaging.messaging().delegate = self

        // Request notification permissions
        requestPermissions()

        isInitialized = true
        print("PushNotificationManager - Initialization complete")
    }

    /// Get current device token (called by SDK's getDeviceToken callback)
    /// - Parameter type: Token type to return (.fcm recommended for cross-platform)
    /// - Returns: FCM or APNS token string, or empty string if not available
    func getDeviceToken(type: TokenType = .fcm) -> String {
        switch type {
        case .apns:
            if let token = apnsToken {
                print("PushNotificationManager - Returning APNS token, length: \(token.count)")
                return token
            } else {
                print("PushNotificationManager - APNS token not available")
                return ""
            }
        case .fcm:
            if let token = fcmToken {
                print("PushNotificationManager - Returning FCM token, length: \(token.count)")
                return token
            } else {
                print("PushNotificationManager - FCM token not available, falling back to APNS")
                return apnsToken ?? ""
            }
        }
    }

    /// Get both tokens for debugging/verification
    /// - Returns: Tuple with (apns, fcm) tokens
    func getAllTokens() -> (apns: String?, fcm: String?) {
        return (apnsToken, fcmToken)
    }

    /// Set APNS token directly from AppDelegate
    /// Called when iOS delivers the APNS token (before Firebase processes it)
    /// - Parameter token: APNS token hex string
    func setAPNSToken(_ token: String) {
        self.apnsToken = token
        print("📱 PushNotificationManager - APNS token stored directly from iOS")
        print("   Length: \(token.count) chars")

        // If FCM token already available, post notification
        if let fcmToken = self.fcmToken {
            NotificationCenter.default.post(
                name: NSNotification.Name("DeviceTokenReady"),
                object: nil,
                userInfo: ["fcm": fcmToken, "apns": token]
            )
        }
    }

    /// Request notification permissions
    /// Equivalent to RN's requestPermissions() method
    func requestPermissions() {
        print("PushNotificationManager - Requesting notification permissions for iOS")

        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("PushNotificationManager - Permission request error: \(error.localizedDescription)")
                return
            }

            print("PushNotificationManager - Permission granted: \(granted)")

            if granted {
                // Register for remote notifications on main thread
                DispatchQueue.main.async {
                    print("PushNotificationManager - Registering for remote notifications")
                    UIApplication.shared.registerForRemoteNotifications()
                }
            }
        }
    }

    /// Cleanup
    func cleanup() {
        print("PushNotificationManager - Cleanup")
        isInitialized = false
        apnsToken = nil
        fcmToken = nil
    }
}

// MARK: - MessagingDelegate

extension PushNotificationManager: MessagingDelegate {

    /// Handle FCM token refresh
    /// Equivalent to RN's onTokenRefresh
    /// Also extracts APNS token from Firebase
    /// - Parameters:
    ///   - messaging: Messaging instance
    ///   - fcmToken: New FCM token
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        guard let fcmToken = fcmToken else {
            print("❌ PushNotificationManager - FCM token is nil")
            return
        }

        // Store FCM token
        self.fcmToken = fcmToken
        print("☁️ PushNotificationManager - FCM token received")
        print("   Length: \(fcmToken.count) chars")
        print("   Token: \(fcmToken)")

        // Log token types for verification
        print("✅ PushNotificationManager - Tokens status:")
        print("   APNS: \(apnsToken != nil ? "Available (from AppDelegate)" : "Not Available")")
        print("   FCM:  Available")

        // Notify that tokens are ready (APNS already captured by AppDelegate)
        NotificationCenter.default.post(
            name: NSNotification.Name("DeviceTokenReady"),
            object: nil,
            userInfo: ["fcm": fcmToken, "apns": apnsToken ?? ""]
        )
    }
}
