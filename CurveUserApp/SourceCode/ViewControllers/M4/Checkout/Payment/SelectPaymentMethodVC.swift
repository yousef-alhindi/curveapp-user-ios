//
//  SelectPaymentMethodVC.swift
//  NuzulAppDesign
//
//  Created by Mohd Faizan on 23/09/24.
//

import UIKit

class SelectPaymentMethodVC: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

    }

    @IBAction func btnTabBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapCard(_ sender: UIButton) {
        let vc = AddCardVC.instantiate(fromAppStoryboard: .Checkout)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTabContinue(_ sender: Any) {
    }
    
    
}
