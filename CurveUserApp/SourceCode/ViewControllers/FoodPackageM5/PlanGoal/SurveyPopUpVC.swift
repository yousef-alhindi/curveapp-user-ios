//
//  SurveyPopUpVC.swift
//  CurveUserApp

import UIKit

class SurveyPopUpVC: UIViewController {

    @IBOutlet weak var calorieLabel: UILabel!
    @IBOutlet weak var viewBottom: UIView!{
        didSet{
            viewBottom.layer.cornerRadius = 25
            viewBottom.layer.maskedCorners = [.layerMaxXMaxYCorner, .layerMinXMaxYCorner]
        }
    }
    @IBOutlet weak var lblMatchingPlanCount: UILabel!
    
    var showAllRestCallBack:(()->())?
    var calory:Double?
    var totalPackagesCount:Int?
    
    override func viewDidLoad() {
        super.viewDidLoad()

    }
    override func viewWillAppear(_ animated: Bool) {
        self.calorieLabel.text = String.getString(calory)
        self.lblMatchingPlanCount.text = "Matching Plans (" + String.getString(totalPackagesCount) + ")"
    }

    @IBAction func btnTapShowAllRest(_ sender: Any) {
        self.dismiss(animated: true, completion: {
            self.showAllRestCallBack?()
        })
    }
}
