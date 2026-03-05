//
//  AppDelegate.swift
//  relidcodelab
//
//  Created by Swapnil Gavali on 19/12/25.
//
//  Push Notification Integration:
//  - APNS token captured directly via didRegisterForRemoteNotificationsWithDeviceToken
//  - FCM token received via MessagingDelegate.didReceiveRegistrationToken
//  - Both tokens stored in PushNotificationManager
//  - Tokens returned via getDeviceToken() in RDNADelegateManager
//

import UIKit
import IQKeyboardManagerSwift
import FirebaseMessaging

@main
class AppDelegate: UIResponder, UIApplicationDelegate {



    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Configure IQKeyboardManager (v8.0 API)
        IQKeyboardManager.shared.isEnabled = true
        IQKeyboardManager.shared.enableAutoToolbar = true
        IQKeyboardManager.shared.resignOnTouchOutside = true
        IQKeyboardManager.shared.keyboardDistance = 20

        // Initialize push notification manager (FCM + APNS)
        PushNotificationManager.shared.initialize()

        return true
    }

    // MARK: - Push Notifications (APNS Direct Capture)

    /// Captures APNS token directly from iOS (not via Firebase)
    /// This is called before Firebase receives the token
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        print("🔔 AppDelegate - didRegisterForRemoteNotificationsWithDeviceToken CALLED!")

        #if targetEnvironment(simulator)
        print("⚠️ AppDelegate - Running on SIMULATOR (APNS tokens don't work on simulator)")
        print("   Device token Data received: \(deviceToken)")
        #else
        print("📱 AppDelegate - Running on REAL DEVICE")
        #endif

        // Convert APNS token to hex string
        let apnsToken = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()

        print("📱 AppDelegate - APNS token received from iOS")
        print("   Length: \(apnsToken.count) chars")
        print("   Token: \(apnsToken)")

        // Store APNS token directly (before Firebase processes it)
        PushNotificationManager.shared.setAPNSToken(apnsToken)

        // Also set for Firebase to generate FCM token
        Messaging.messaging().apnsToken = deviceToken
        print("✅ AppDelegate - APNS token passed to Firebase for FCM generation")
    }

    /// Handle APNS registration failure
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("❌ AppDelegate - APNS registration failed: \(error.localizedDescription)")
    }

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }


}

