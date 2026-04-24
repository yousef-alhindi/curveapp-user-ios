//
//  AppDelegate.swift
//  CurveUserApp
//
//  Created by fluper on 22/04/24.
//

import UIKit
import IQKeyboardManagerSwift
import GoogleMaps
import GooglePlaces
import DropDown
import FirebaseCore
import FirebaseMessaging

@main
class AppDelegate: UIResponder, UIApplicationDelegate, UNUserNotificationCenterDelegate, MessagingDelegate {

    var window: UIWindow?
    var application : UIApplication?
    var getLocation = ""
    var latitude = 0.0
    var longitude = 0.0
    var driverImage = ""
    var selectedAdreess = ""
    var selectedCity = ""
    var addressType:Int?
    var addressId = ""
    var deliveryAmountValue:Double?
    var deliveryAmonuntRestroPack:Double?
    var paymentAmount:Double?
    var deliveryTime:Double?
    var caloryInTake:String?
    var goal:String?
    var userLatLong:[Double] = []
    var restLatLong:[Double] = []
    var restroId:[String]?
    var packageOrderId:String?
    var restaurantId:String?
    var myOrderType = 0
    var myPackageType = 0

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        self.window = UIWindow(frame: UIScreen.main.bounds)
        self.application = application
        
        IQKeyboardManager.shared.enable = true
        IQKeyboardManager.shared.enableAutoToolbar = true
        sleep(3)
        LocationManager.sharedInstance.startUpdatingLocation()
        GMSServices.provideAPIKey("AIzaSyBz-rTWg0OHg5Xb4OBdqn93G8kiVwfllWI")
        GMSPlacesClient.provideAPIKey("AIzaSyBz-rTWg0OHg5Xb4OBdqn93G8kiVwfllWI")
//        FirebaseApp.configure()
        setupLanguage()
     //   confrigNotification(application: application)
        FirebaseApp.configure()
        
        // Ask for notification permission
        UNUserNotificationCenter.current().delegate = self
        let options: UNAuthorizationOptions = [.alert, .sound, .badge]
        UNUserNotificationCenter.current().requestAuthorization(options: options) { granted, error in
            print("Permission granted: \(granted)")
        }
        application.registerForRemoteNotifications()
        Messaging.messaging().delegate = self
        return true
    }
    
    func setupLanguage() {
        let deviceLanguage = LanguageManager.shared.deviceLanguage
        switch deviceLanguage {
        case .en:
            LanguageManager.shared.defaultLanguage = .en //Spanish
        case .ar:
            LanguageManager.shared.defaultLanguage = .ar //French
        case .ptPT:
            LanguageManager.shared.defaultLanguage = .ptPT //Portugues
        default:
            LanguageManager.shared.defaultLanguage = .en //English
        }
    }

    // MARK: UISceneSession Lifecycle
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        
    }
    
    // MARK: - Notification Delegate (Foreground)
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound, .badge])
    }
    
    // MARK: - Messaging Delegate
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        print("FCM Token: \(fcmToken ?? "")")
        kSharedUserDefaults.saveValue(Key: .deviceToken, value: fcmToken)
    }
    
    fileprivate func fetchFirebaseToken() {
        Messaging.messaging().token { token, error in
            if let error = error {
                print("Error fetching remote instange ID: \(error)")
            } else if let result = token {
                print("Remote instance ID token: \(result)")
                UserDefaults.standard.set(String.getString(result), forKey: "device_token")
                kSharedUserDefaults.saveValue(Key: .deviceToken, value: result)
            }
        }
    }
    
    // Called when APNs token is received
    func application(_ application: UIApplication,
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        Messaging.messaging().apnsToken = deviceToken
        Messaging.messaging().setAPNSToken(deviceToken,type: .unknown)
        fetchFirebaseToken()
    }
    
    // MARK: - Handle Notification Tap
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo
        print("Tapped notification payload: \(userInfo)")
        completionHandler()
    }

    
    func dropDown(dataSource:[String] , anchorView:UIView , completion: @escaping (  _ index: Int ,  _ item: String) -> ()) -> Void {
        let dropDown = DropDown()
        dropDown.anchorView = anchorView
        dropDown.dataSource = dataSource
        dropDown.backgroundColor = UIColor.white
        dropDown.textColor = .black
//      dropDown.width = anchorView.frame.size.width
        dropDown.direction = .bottom
        dropDown.selectionBackgroundColor = UIColor.white
        dropDown.selectedTextColor = .init(hexString: "#9D9D9D")
        dropDown.bottomOffset = CGPoint(x: 0, y:(dropDown.anchorView?.plainView.bounds.height)!)
        dropDown.dismissMode = .automatic
        dropDown.show()
        dropDown.selectionAction = {(index: Int, item: String) in
            print("Selected item: \(item) at index: \(index)")
            completion(index,item)
        }
    }

}
//extension AppDelegate {
//    private func askPermissions() {
//        let current = UNUserNotificationCenter.current()
//        current.delegate = self
//        current.requestAuthorization(options: [.alert, .badge, .sound]) { (_, _) in }
//        if let application = kSharedAppDelegate.application {
//            application.registerForRemoteNotifications()
//        }
//    }
//}

