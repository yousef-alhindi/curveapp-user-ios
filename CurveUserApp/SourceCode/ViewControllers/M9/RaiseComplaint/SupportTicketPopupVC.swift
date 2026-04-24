//
//  SupportTicketPopupVC.swift
//  CurveUserApp
//
//  Created by Mohd Faizan on 14/11/25.
//

import UIKit

class SupportTicketPopupVC: UIViewController {
    var callBack:(()->())?

    override func viewDidLoad() {
        super.viewDidLoad()
        DispatchQueue.main.asyncAfter(deadline:.now() + 2.0){
            self.dismiss(animated:true) {
                self.callBack?()
            }
        }
    }
}
