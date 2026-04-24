//
//  AboutUsVC.swift
//  CurveDeliveryApp
//
//  Created by fluper on 09/01/25.
//

import UIKit

class AboutUsVC: UIViewController {

    @IBOutlet weak var lblDescription: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()

    }
    
    @IBAction func tapTerms(_ sender: Any) {
        let vc = TermsAndConditionsVC.instantiate(fromAppStoryboard: .Home)
        vc.titleType = .termsConditions
        self.navigationController?.pushViewController(vc, animated: true)
        
    }
    
    
    @IBAction func tapPrivacy(_ sender: Any) {
        let vc = TermsAndConditionsVC.instantiate(fromAppStoryboard: .Home)
        vc.titleType = .privacyPolicy
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func tapContact(_ sender: Any) {
        let vc = ContactUsVC.instantiate(fromAppStoryboard: .Home)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
}
