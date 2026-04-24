//
//  SceneDelegate.swift
//  CurveUserApp
//
//  Created by fluper on 22/04/24.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    
    var window: UIWindow?
    
    
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let _ = (scene as? UIWindowScene) else { return }
        
        let login = UserDefaults.standard.string(forKey: "isLogin")
        if login == "Yes"{
            kSharedSceneDelegate.navigateToHomeVc()
        }else{
            if kSharedUserDefaults.isAppInstalled(){
                initializeApplication()
            }else{
                kSharedSceneDelegate.navigateToLanguageVC()
            }
        }
    }
    
    func sceneDidDisconnect(_ scene: UIScene) {
    }
    
    func sceneDidBecomeActive(_ scene: UIScene) {
        
    }
    
    func sceneWillResignActive(_ scene: UIScene) {
        
    }
    
    func sceneWillEnterForeground(_ scene: UIScene) {
        
    }
    
    func sceneDidEnterBackground(_ scene: UIScene) {
    }
    
    
}

