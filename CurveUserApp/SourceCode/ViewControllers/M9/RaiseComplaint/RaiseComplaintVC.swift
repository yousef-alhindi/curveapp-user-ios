//
//  RaiseComplaintVC.swift
//  CurveUserApp
//
//  Created by Mohd Faizan on 14/11/25.
//

import UIKit
import IQKeyboardManagerSwift

class RaiseComplaintVC: UIViewController {
    @IBOutlet weak var txtSelectType: UITextField!
    @IBOutlet weak var txtDescription: IQTextView!
    var serviceType = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }

    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated:true)
    }
    
    @IBAction func btnTapServiceType(_ sender: UIButton) {
        kSharedAppDelegate.dropDown(dataSource:["Food Order".localiz(),"Food Package".localiz(),"Supplement Order".localiz(),"Gym Package".localiz()], anchorView:sender) { index, item in
            self.txtSelectType.text = item
            self.serviceType = index + 1
           print("self.serviceType:\(self.serviceType)")
        }
    }
    
    @IBAction func btnTapSubmit(_ sender: UIButton) {
        if txtSelectType.text  == "" {
            showAlert(msg:"Please select service type".localiz())
        }else if txtDescription.text == ""{
            showAlert(msg:"Please write your issue".localiz())
        }else{
            addRaiseComplaintApi()
        }
    }
    
}

extension RaiseComplaintVC{
    func addRaiseComplaintApi(){
        let params:[String:Any] = [
            "item":self.serviceType,
            "query":self.txtDescription.text ?? "",
            "service":1
        ]
        WebService.sharedInstance.addRaiseComplaintService(params:params) { user in
            let vc = SupportTicketPopupVC.instantiate(fromAppStoryboard:.Home)
            vc.callBack = {
                self.navigationController?.popViewController(animated:true)
            }
            self.navigationController?.present(vc, animated:true)
        }
    }
}
