//
//  PermissionRequiredVC.swift
//  CurveUserApp
//
//  Created by fluper on 22/04/24.
//

import UIKit

class PermissionRequiredVC: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

    }
    
    @IBAction func btnTapNotification(_ sender: UIButton) {
        sender.isSelected = !sender.isSelected
    }
    
    @IBAction func btnTapLocation(_ sender: UIButton) {
        sender.isSelected = !sender.isSelected
    }
    
    @IBAction func btnTapAllow(_ sender: UIButton) {
        let vc = LanguageVC.instantiate(fromAppStoryboard: .Main)
        self.navigationController?.pushViewController(vc, animated: true)
    }
}
