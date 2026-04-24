////
////  AppDelegateNotification.swift
////
////  Created by Navanindra Vats on 09/08/23.
////
//
//import Foundation
//import FirebaseCore
//import FirebaseAuth
//import FirebaseMessaging
//import UserNotifications
//import Firebase
//
////extension AppDelegate: UNUserNotificationCenterDelegate, MessagingDelegate {
////    
//////    func confrigNotification() {
//////        UNUserNotificationCenter.current().delegate = self
//////        Messaging.messaging().delegate = self
//////        self.registerForPushNotification(UIApplication.shared)
//////    }
////    func confrigNotification(application:UIApplication) {
////        UNUserNotificationCenter.current().delegate = self
////        let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
////        UNUserNotificationCenter.current().requestAuthorization(options: authOptions){_,_ in
////        }
////        self.registerForPushNotification(application)
////        application.registerForRemoteNotifications()
////        UIApplication.shared.registerForRemoteNotifications()
////        Messaging.messaging().delegate = self
////    }
////    private func registerForPushNotification(_ application: UIApplication) {
////        let current = UNUserNotificationCenter.current()
////        current.delegate = self
////        current.requestAuthorization(options: [.alert, .badge, .sound]) { (flag, error) in
////            if error == nil {
////                DispatchQueue.main.async {
////                   
////                }
////            }
////        }
////        UIApplication.shared.registerForRemoteNotifications()
////    }
////    
////    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
////        Messaging.messaging().apnsToken = deviceToken
////        Messaging.messaging().setAPNSToken(deviceToken,type: .unknown)
////        let tokenParts = deviceToken.map { data -> String in return String(format: "%02.2hhx", data) }
////        let token = tokenParts.joined()
////        
////        kSharedUserDefaults.saveValue(Key: .deviceToken, value: token)
////        fetchFirebaseToken()
////    }
////    
////    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
////        if let fcmToken {
////            kSharedUserDefaults.saveValue(Key: .deviceToken, value: fcmToken)
////        }
////    }
////    
////    fileprivate func fetchFirebaseToken() {
////        Messaging.messaging().token { token, error in
////            if let error = error {
////                printInConsole("Error fetching remote instange ID: \(error)")
////            } else if let result = token {
////                kSharedUserDefaults.saveValue(Key: .deviceToken, value: result)
////            }
////        }
////    }
////    
////    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
////        completionHandler([.badge, .sound])
////    }
////    
////    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
////        completionHandler()
////    }
////}
//extension AppDelegate:UNUserNotificationCenterDelegate, MessagingDelegate {
//    func confrigNotification(application:UIApplication) {
//        UNUserNotificationCenter.current().delegate = self
//        let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
//        UNUserNotificationCenter.current().requestAuthorization(options: authOptions){_,_ in
//        }
//        self.registerForPushNotification(application)
//        application.registerForRemoteNotifications()
//        UIApplication.shared.registerForRemoteNotifications()
//        Messaging.messaging().delegate = self
//    }
//    private func registerForPushNotification(_ application: UIApplication) {
//        let current = UNUserNotificationCenter.current()
//        current.delegate = self
//        current.requestAuthorization(options: [.alert, .badge, .sound]) { (flag, error) in
//            if error == nil {
//                DispatchQueue.main.async {
//                    application.registerForRemoteNotifications()
//                }
//            }
//        }
//    }
//    
//    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
//        Messaging.messaging().apnsToken = deviceToken
//        Messaging.messaging().setAPNSToken(deviceToken,type: .unknown)
//        fetchFirebaseToken()
//    }
//    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
//        kSharedUserDefaults.saveValue(Key: .deviceToken, value: fcmToken)
//    }
//    fileprivate func fetchFirebaseToken() {
//        Messaging.messaging().token { token, error in
//            if let error = error {
//                print("Error fetching remote instange ID: \(error)")
//            } else if let result = token {
//                print("Remote instance ID token: \(result)")
//                UserDefaults.standard.set(String.getString(result), forKey: "device_token")
//                kSharedUserDefaults.saveValue(Key: .deviceToken, value: result)
//            }
//        }
//    }
//    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
//        completionHandler([.alert, .badge, .sound])
//    }
//    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
//        completionHandler()
//    }
//}
