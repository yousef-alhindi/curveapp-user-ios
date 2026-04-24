//
//  DeleteAccountPopUpVC.swift
//  CurveUserApp
//
//  Created by fluper on 17/07/24.
//

import UIKit

class DeleteAccountPopUpVC: UIViewController {
    
    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var lblSubtitle: UILabel!
    
    var deleteCallBack:(() -> ())?
    var popUpScreenType = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            self.deleteCallBack?()
        }
    }
   
    override func viewWillAppear(_ animated: Bool) {
        if popUpScreenType == 0{
            self.lblTitle.text = "Account Deleted!".localiz()
            self.lblSubtitle.text = "Your account has been successfully deleted.".localiz()
        }else if popUpScreenType == 1{
            self.lblTitle.text = "New Adress Added!".localiz()
            self.lblSubtitle.text = "New address has been added successfully!".localiz()
        }else if popUpScreenType == 2{
            self.lblTitle.text = "Order Placed Successfully!".localiz()
            self.lblSubtitle.text = "Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam".localiz()
        }else if popUpScreenType == 3{
            self.lblTitle.text = "Rating Submitted!".localiz()
            self.lblSubtitle.text = "Thank you for submitting your valuable Rating and Review".localiz()
        }else if popUpScreenType == 4{
            self.lblTitle.text = "Order Cancelled Successfully !".localiz()
            self.lblSubtitle.text = "Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam".localiz()
        }else if popUpScreenType == 5{
            self.lblTitle.text = "Rating Submitted!".localiz()
            self.lblSubtitle.text = "Thank you for submitting your valuable Rating and Review".localiz()
        }else if popUpScreenType == 6{
            self.lblTitle.text = "Package Order Placed Successfully!".localiz()
            self.lblSubtitle.text = "Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam".localiz()
        }
    }
}
