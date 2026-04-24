//
//  LoginSignUpVC.swift
//  CurveUserApp
//
//  Created by fluper on 22/04/24.
//

import UIKit

class LoginSignUpVC: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    @IBAction func btnTapLogin(_ sender: UIButton) {
        let vc = LoginVC.instantiate(fromAppStoryboard: .Main)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapSkip(_ sender: UIButton) {
        kSharedSceneDelegate.navigateToHomeVc()
    }
    
}
