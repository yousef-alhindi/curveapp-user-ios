//
//  SurveyFirstStepVC.swift
//  CurveUserApp

import UIKit

class SurveyFirstStepVC: UIViewController {
    
    @IBOutlet weak var viewLoseWeight: CustomView!
    @IBOutlet weak var imgLoseWeight: UIImageView!
    @IBOutlet weak var lblLoseWeight: UILabel!
    @IBOutlet weak var lblLoseWeightDesc: UILabel!
    
    @IBOutlet weak var maintainLoseWeight: CustomView!
    @IBOutlet weak var imgMaintainWeight: UIImageView!
    @IBOutlet weak var lblMaintainWeight: UILabel!
    @IBOutlet weak var lblMaintainWeightDesc: UILabel!
    
    @IBOutlet weak var gainLoseWeight: CustomView!
    @IBOutlet weak var imgGainWeight: UIImageView!
    @IBOutlet weak var lblGainWeight: UILabel!
    @IBOutlet weak var lblGainWeightDesc: UILabel!
    
    var goal = "weightLoss"
    
    override func viewDidLoad() {
        super.viewDidLoad()

    }
    
    @IBAction func btnTapBAck(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapFitnessGoal(_ sender: UIButton) {
        switch sender.tag {
        case 0:
            viewLoseWeight.backgroundColor = UIColor(hexString: "#E8F8F2")
            maintainLoseWeight.backgroundColor = UIColor(hexString: "#F8F8F8")
            gainLoseWeight.backgroundColor = UIColor(hexString: "#F8F8F8")
            viewLoseWeight.borderColor = UIColor(hexString: "#33BD8C")
            viewLoseWeight.borderWidth = 1
            maintainLoseWeight.borderColor = .clear
            gainLoseWeight.borderColor = .clear
            
            self.lblLoseWeight.textColor = UIColor(hexString: "#33BD8C")
            self.lblMaintainWeight.textColor = UIColor(hexString: "#333333")
            self.lblGainWeight.textColor = UIColor(hexString: "#333333")
            
            self.lblLoseWeightDesc.textColor = UIColor(hexString: "#33BD8C")
            self.lblMaintainWeightDesc.textColor = UIColor(hexString: "#9D9D9D")
            self.lblGainWeightDesc.textColor = UIColor(hexString: "#9D9D9D")
            
            self.imgLoseWeight.image = UIImage(named: "lose_weight_d")
            self.imgMaintainWeight.image = UIImage(named: "maintain_weight_l")
            self.imgGainWeight.image = UIImage(named: "gain_weight_l")
            self.goal = "weightLoss"
            
        case 1:
            maintainLoseWeight.backgroundColor = UIColor(hexString: "#E8F8F2")
            viewLoseWeight.backgroundColor = UIColor(hexString: "#F8F8F8")
            gainLoseWeight.backgroundColor = UIColor(hexString: "#F8F8F8")
            maintainLoseWeight.borderColor = UIColor(hexString: "#33BD8C")
            maintainLoseWeight.borderWidth = 1
            viewLoseWeight.borderColor = .clear
            gainLoseWeight.borderColor = .clear
            
            self.lblMaintainWeight.textColor = UIColor(hexString: "#33BD8C")
            self.lblLoseWeight.textColor = UIColor(hexString: "#333333")
            self.lblGainWeight.textColor = UIColor(hexString: "#333333")
            
            self.lblMaintainWeightDesc.textColor = UIColor(hexString: "#33BD8C")
            self.lblLoseWeightDesc.textColor = UIColor(hexString: "#9D9D9D")
            self.lblGainWeightDesc.textColor = UIColor(hexString: "#9D9D9D")
            
            self.imgLoseWeight.image = UIImage(named: "lose_weight_l")
            self.imgMaintainWeight.image = UIImage(named: "maintain_weight_d")
            self.imgGainWeight.image = UIImage(named: "gain_weight_l")
            self.goal = "maintenance"
            
        case 2:
            gainLoseWeight.backgroundColor = UIColor(hexString: "#E8F8F2")
            maintainLoseWeight.backgroundColor = UIColor(hexString: "#F8F8F8")
            viewLoseWeight.backgroundColor = UIColor(hexString: "#F8F8F8")
            gainLoseWeight.borderColor = UIColor(hexString: "#33BD8C")
            gainLoseWeight.borderWidth = 1
            viewLoseWeight.borderColor = .clear
            maintainLoseWeight.borderColor = .clear
            
            self.lblGainWeight.textColor = UIColor(hexString: "#33BD8C")
            self.lblMaintainWeight.textColor = UIColor(hexString: "#333333")
            self.lblLoseWeight.textColor = UIColor(hexString: "#333333")
            
            self.lblGainWeightDesc.textColor = UIColor(hexString: "#33BD8C")
            self.lblMaintainWeightDesc.textColor = UIColor(hexString: "#9D9D9D")
            self.lblLoseWeightDesc.textColor = UIColor(hexString: "#9D9D9D")
            
            self.imgLoseWeight.image = UIImage(named: "lose_weight_l")
            self.imgMaintainWeight.image = UIImage(named: "maintain_weight_l")
            self.imgGainWeight.image = UIImage(named: "gain_weight_d")
            self.goal = "weightGain"
        default:
            break
        }
    }
    
    
    @IBAction func btnTapNext(_ sender: Any) {
        let vc = SurveySecondStepVC.instantiate(fromAppStoryboard: .FoodPackage)
        vc.goal = goal
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapBottomBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}
