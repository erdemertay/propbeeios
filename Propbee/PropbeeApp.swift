//
//  PropbeeApp.swift
//  Propbee
//
//  Created by Sinan Uçar on 19.06.2025.
//

import SwiftUI
import UIKit
import UserNotifications
import FirebaseCore
import FirebaseMessaging
import FirebaseAnalytics

class AppDelegate: NSObject, UIApplicationDelegate, MessagingDelegate, UNUserNotificationCenterDelegate {
  
    @StateObject private var tokenManager = TokenManager()
    
    let gcmMessageIDKey = "gcm.message_id"
    func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
    FirebaseApp.configure()
    Messaging.messaging().delegate = self
    // Enable Analytics collection (on by default, but explicit for clarity)
    Analytics.setAnalyticsCollectionEnabled(true)
    // Set device-related user properties and log a one-time device info event
    let info = DeviceInfo.current()
    Analytics.setUserID(info.deviceId)
    Analytics.setUserProperty(info.model, forName: "device_model")
    Analytics.setUserProperty(info.systemName, forName: "os_name")
    Analytics.setUserProperty(info.systemVersion, forName: "os_version")
    Analytics.setUserProperty(info.appVersion, forName: "app_version")
    Analytics.setUserProperty(info.appBuild, forName: "app_build")
    Analytics.setUserProperty(info.locale, forName: "locale")
    Analytics.setUserProperty(info.languageCode, forName: "language")
    Analytics.setUserProperty(info.regionCode, forName: "region")
    Analytics.setUserProperty(info.deviceType, forName: "device_type")
    Analytics.setUserProperty(info.isSimulator ? "1" : "0", forName: "is_simulator")
    Analytics.logEvent("app_device_info", parameters: [
        "device_id": info.deviceId,
        "device_model": info.model,
        "os_name": info.systemName,
        "os_version": info.systemVersion,
        "app_version": info.appVersion,
        "app_build": info.appBuild,
        "locale": info.locale,
        "language": info.languageCode,
        "region": info.regionCode,
        "device_type": info.deviceType,
        "is_simulator": info.isSimulator ? 1 : 0
    ])
        
    UNUserNotificationCenter.current().delegate = self

    let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
    UNUserNotificationCenter.current().requestAuthorization(
      options: authOptions,
      completionHandler: { _, _ in }
    )

    application.registerForRemoteNotifications()
        
    return true
  }
    
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
      print("Firebase registration token: \(String(describing: fcmToken))")
    
      let dataDict: [String: String] = ["token": fcmToken ?? ""]
      NotificationCenter.default.post(
        name: Notification.Name("FCMToken"),
        object: nil,
        userInfo: dataDict
      )
      // TODO: If necessary send token to application server.
      // Note: This callback is fired at each app startup and whenever a new token is generated.
    }
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
       print("Unable to register for remote notifications: \(error.localizedDescription)")
    }
    
    func application(_ application: UIApplication,
                       didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        print("APNs token retrieved: \(deviceToken)")

        // With swizzling disabled you must set the APNs token here.
        // Messaging.messaging().apnsToken = deviceToken
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        
        let userInfo = notification.request.content.userInfo
        print("Foreground Notification data: \(userInfo)")
        
        completionHandler([.banner, .sound, .badge]) // Bildirimi göster
    }
    
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any]) {
        // If you are receiving a notification message while your app is in the background,
        // this callback will not be fired till the user taps on the notification launching the application.
        // TODO: Handle data of notification

        // With swizzling disabled you must let Messaging know about the message, for Analytics
        // Messaging.messaging().appDidReceiveMessage(userInfo)

        // Print message ID.
        if let messageID = userInfo[gcmMessageIDKey] {
            print("Message ID: \(messageID)")
        }
        
        // Print full message.
        print(userInfo)
        
        NotificationCenter.default.post(
          name: Notification.Name("NotificationData"),
          object: nil,
          userInfo: userInfo
        )
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {

        let userInfo = response.notification.request.content.userInfo

//        if let listingId = userInfo["listingId"] as? String {
//            print("ListingId ID from data: \(listingId)")
//        }
        
        NotificationCenter.default.post(
          name: Notification.Name("NotificationData"),
          object: nil,
          userInfo: userInfo
        )
        
        
        completionHandler()
    }
    
    
}

@main
struct PropbeeApp: App {
    
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
