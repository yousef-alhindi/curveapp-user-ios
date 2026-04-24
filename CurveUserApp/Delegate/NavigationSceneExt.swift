//
//  NavigationSceneExt.swift
//  ChorApp
//
//  Created by Navanindra Vats on 18/12/23.
//

import Foundation
import UIKit

extension SceneDelegate {
    
    /// Initialize Application (Reset Application)
    public func initializeApplication() {
        navigateTo(vc: LoginVC.instantiate(fromAppStoryboard: .Main))
    }
    
    /// Navigate to Login Vc
    public func navigateToLoginVc() {
        navigateTo(vc: LoginVC.instantiate(fromAppStoryboard: .Main))
    }
    
    public func navigateToLanguageVC() {
        navigateTo(vc: LanguageVC.instantiate(fromAppStoryboard: .Main))
    }
    
    /// Navigate to Home Vc
    public func navigateToHomeVc() {
        self.navigateTo(vc: TabBarVC.instantiate(fromAppStoryboard: .Home))
    }
    
    /// Logout current user and navigate to loginVc
    func logoutUser() {
        let currentlangaugeSelected = LanguageManager.shared.currentLanguage
        kSharedUserDefaults.clearAllData(except: [.deviceToken,.userLocation])
        Global.shared.user = nil
        self.navigateToLoginVc()
        LanguageManager.shared.setLanguage(language: currentlangaugeSelected)
    }
    
    ///Pass custom vc to make it root controller
    public func navigateTo(vc:UIViewController) {
        let nc = UINavigationController(rootViewController: vc)
        nc.isNavigationBarHidden = true
        let sceneDelegate = UIApplication.shared.connectedScenes.first!.delegate as! SceneDelegate
        sceneDelegate.window!.rootViewController = nc
        sceneDelegate.window!.makeKeyAndVisible()
    }
    
    // MARK: - making rootController
    func navigateToHomeVcSelecterIndex(selectedIndex:Int) {
        guard let controller = UIStoryboard(name: "Home", bundle: nil).instantiateViewController(withIdentifier: "TabBarVC") as? TabBarVC else {return}
        controller.selectedIndex = selectedIndex
        let navC = UINavigationController(rootViewController: controller)
        navC.navigationBar.isHidden = true
        navC.navigationBar.barStyle = .black
        UIApplication.shared.windows.first?.rootViewController = navC
        UIApplication.shared.windows.first?.makeKeyAndVisible()
    }
    
    public func setUpRoot() {
        let isForSkip = Bool.getBool(kSharedUserDefaults.getValue(Key: .isSkip))
        if (isForSkip) {
            self.navigateTo(vc: TabBarVC.instantiate(fromAppStoryboard: .Home))
            return
        }
        kSharedUserDefaults.getModelFor(key: .user, model: User.self, completion: { result in
            switch result {
            case .success(let user):
                switch user.validateData() {
                case .MobileNumber:
                    self.navigateTo(vc: LoginVC.instantiate(fromAppStoryboard: .Home))
                case .Profile:
                    let vc = CompleteProfileViewController.instantiate(fromAppStoryboard: .Home)
                    let dialCode = String.getString(user.countryCode)
                   // vc.setMobileNumber(dialCode: dialCode , number: String.getString(user.phoneNumber), code: CommonUtils.getCode(dialCode: dialCode))
                    self.navigateTo(vc: vc)
                case .none:
                    if (Bool.getBool(user.isBlocked)) {
                        UIApplication.shared.topViewController()?.showAlert(msg: AlertConstant.blockedUser.rawValue.localiz(),completion: {
                            UIApplication.shared.topViewController()?   .dismiss(animated: true)
                        })
                        return
                    }
                    if (Bool.getBool(user.isDeleted)) {
                        UIApplication.shared.topViewController()?.showAlert(msg: AlertConstant.deletedUser.rawValue.localiz(),completion: {
                            UIApplication.shared.topViewController()?.dismiss(animated: true)
                        })
                        return
                    }
                    self.navigateTo(vc: TabBarVC.instantiate(fromAppStoryboard: .Home))
                    break
                case .Login:
                    break
                }
            case .failure(_):
             //   self.navigateTo(vc: TabBardViewController.instantiate(fromAppStoryboard: .Home))
                self.navigateToLoginVc()
            }
        })
    }
}
