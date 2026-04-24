//
//  DishDetailVC.swift
//  CurveUserApp
//
//  Created by fluper on 09/08/24.
//

import UIKit

class DishDetailVC: UIViewController {
    
    @IBOutlet weak var lblDishName: UILabel!
    @IBOutlet weak var lblProtein: UILabel!
    @IBOutlet weak var lblCarbs: UILabel!
    @IBOutlet weak var lblFat: UILabel!
    @IBOutlet weak var lblFiber: UILabel!
    @IBOutlet weak var lblKcal: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var lblDescription: UILabel!
    @IBOutlet weak var viewTop: UIView!{
        didSet{
            self.viewTop.layer.cornerRadius = 30
            self.viewTop.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        }
    }
    @IBOutlet weak var viewKcal: UIView!{
        didSet{
            self.viewKcal.layer.cornerRadius = 10
            self.viewKcal.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        }
    }
    @IBOutlet weak var dismissView: UIView!
    
    var nutritionData: nutritionModel?
    var des = ""
    var dishName = ""
    var price = 0.0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupGesture()
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissViewTapped))
                dismissView.addGestureRecognizer(tapGesture)
    }
    
    override func viewWillAppear(_ animated: Bool) {
     
        func formatNutrientValue(_ value: Double, unit: String = "g", largerUnit: String = "kg") -> String {
            if value >= 1000 {
                let largerValue = value / 1000
                return String.getString(largerValue) + " " + largerUnit
            } else {
                return String.getString(value) + " " + unit
            }
        }
        if let nutritionData = nutritionData {
            let fat = Double(nutritionData.fat ?? 0)
            let carbs = Double(nutritionData.carbs ?? 0)
            let protein = Double(nutritionData.protein ?? 0)
            let calories = Double(nutritionData.calories ?? 0)

            self.lblFat.text = formatNutrientValue(fat)
            self.lblCarbs.text = formatNutrientValue(carbs)
            self.lblProtein.text = formatNutrientValue(protein)

            self.lblKcal.text = formatNutrientValue(calories, unit: "cal", largerUnit: "kcal")
        }
        self.lblPrice.text = "KD " + String.getString(price)
        self.lblDescription.text = des
        self.lblDishName.text = dishName
    }
    
    @objc func dismissViewTapped() {
            self.dismiss(animated: true, completion: nil)
        }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
}
