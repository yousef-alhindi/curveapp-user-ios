//
//  ItemDetailVC.swift
//  CurveUserApp
//
//  Created by fluper on 18/11/24.
//

import UIKit

class ItemDetailVC: UIViewController {
    
    @IBOutlet weak var viewTop: UIView!{
        didSet{
            viewTop.layer.cornerRadius = 30
            self.viewTop.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        }
    }
    @IBOutlet weak var lblItemName: UILabel!
    @IBOutlet weak var lblItemDescription: UILabel!
    @IBOutlet weak var viewKcal: UIView!{
        didSet{
            viewKcal.layer.cornerRadius = 10
            self.viewKcal.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        }
    }
    @IBOutlet weak var lblcalory: UILabel!
    @IBOutlet weak var lblProtein: UILabel!
    @IBOutlet weak var lblCarbs: UILabel!
    @IBOutlet weak var lblFat: UILabel!
    @IBOutlet var dismissView: UIView!
    
    var cal = ""
    var protine = ""
    var carbs = ""
    var fat = ""
    var desc = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupGesture()
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissViewTapped))
                dismissView.addGestureRecognizer(tapGesture)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.lblcalory.text = cal + " cal"
        self.lblProtein.text = protine + " g"
        self.lblFat.text = fat + " g"
        self.lblCarbs.text = carbs + " g"
        self.lblItemDescription.text = desc
    }
    
    @objc func dismissViewTapped() {
            self.dismiss(animated: true, completion: nil)
        }

    @IBAction func btnTapCross(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
}
