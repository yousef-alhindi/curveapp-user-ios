//
//  CancelPopupVC.swift
//  CurveUserApp
//
//  Created by fluper on 17/09/24.
//

import UIKit

class CancelPopupVC: UIViewController {

    @IBOutlet weak var lblTitle: UILabel!
    
    var yesCallBack:(()->())?
    var noCallBack:(()->())?
    var cancelScreen = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()

    }
    
    override func viewWillAppear(_ animated: Bool) {
        if cancelScreen == 0{
            self.lblTitle.text = "Are you sure you want to cancel the order?".localiz()
        }else if cancelScreen == 1{
            self.lblTitle.text = "Are you sure you want to delete your address?".localiz()
        }
    }
    
    @IBAction func btnTapNo(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
    
    @IBAction func btnTapYes(_ sender: UIButton) {
        self.dismiss(animated: true, completion: {
            self.yesCallBack?()
        })
    }
    
}
