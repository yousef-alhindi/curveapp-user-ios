//
//  AddCardVC.swift
//  NuzulAppDesign
//
//  Created by Mohd Faizan on 23/09/24.
//

import UIKit

class AddCardVC: UIViewController {
    
    @IBOutlet weak var txtCardHolderName: UITextField!
    @IBOutlet weak var txtCardNumber: UITextField!
    @IBOutlet weak var txtExpDate: UITextField!
    @IBOutlet weak var txtCVV: UITextField!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
 
    @IBAction func btnTabBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTabSaveCard(_ sender: UIButton) {
        sender.isSelected = !sender.isSelected
    }
    
    @IBAction func btnTabUseCard(_ sender: UIButton) {
    }
    
}
