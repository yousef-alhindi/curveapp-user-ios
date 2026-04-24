//
//  LogoutPopupVC.swift
//  CurveUserApp
//
//  Created by fluper on 31/07/24.
//

import UIKit

class LogoutPopupVC: UIViewController {
    
    var logoutCallBack: (() -> ())?

    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    @IBAction func btnTapNo(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
    
    @IBAction func btnTapYes(_ sender: UIButton) {
        self.dismiss(animated: true, completion: {
            self.logoutCallBack?()
        })
    }
}
