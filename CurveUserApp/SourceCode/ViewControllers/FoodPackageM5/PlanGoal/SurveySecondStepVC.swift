//
//  SurveySecondStepVC.swift
//  CurveUserApp


import UIKit

class SurveySecondStepVC: UIViewController{
    
    @IBOutlet weak var agePicker: UIPickerView!
    @IBOutlet weak var lblMale: UILabel!
    @IBOutlet weak var viewMale: CustomView!
    @IBOutlet weak var lblFemale: UILabel!
    @IBOutlet weak var viewFemale: CustomView!
    
    let ageArray = Array(18...100)
    var age = "18"
    var gender = "men"
    var goal:String?
   // var age:Int?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        agePicker.dataSource = self
        agePicker.delegate = self
        self.age = "18"
        self.lblMale.textColor = UIColor(hexString: "#33BD8C")
        self.viewMale.backgroundColor = UIColor(hexString: "#E8F8F2")
        viewMale.borderColor = UIColor(hexString: "#33BD8C")
        viewMale.borderWidth = 1
        self.lblFemale.textColor = UIColor(hexString: "#333333")
        self.viewFemale.backgroundColor = UIColor(hexString: "#F8F8F8")
    }
    
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapSelectGender(_ sender: UIButton) {
        switch sender.tag {
        case 0:
            self.lblMale.textColor = UIColor(hexString: "#33BD8C")
            self.viewMale.backgroundColor = UIColor(hexString: "#E8F8F2")
            self.viewMale.borderColor = UIColor(hexString: "#33BD8C")
            self.viewMale.borderWidth = 1
            self.lblFemale.textColor = UIColor(hexString: "#333333")
            self.viewFemale.backgroundColor = UIColor(hexString: "#F8F8F8")
            self.viewFemale.borderColor = .clear
            self.gender = "men"
        case 1:
            self.lblFemale.textColor = UIColor(hexString: "#33BD8C")
            self.viewFemale.backgroundColor = UIColor(hexString: "#E8F8F2")
            self.viewFemale.borderColor = UIColor(hexString: "#33BD8C")
            self.viewFemale.borderWidth = 1
            self.lblMale.textColor = UIColor(hexString: "#333333")
            self.viewMale.backgroundColor = UIColor(hexString: "#F8F8F8")
            self.viewMale.borderColor = .clear
            self.gender = "women"
        default:
            break
        }
    }
    
    @IBAction func btnTapBottomBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapNext(_ sender: UIButton) {
        let vc = PhysicalInformationHeightVC.instantiate(fromAppStoryboard: .FoodPackage)
        vc.gender = gender
        vc.age = age
        vc.goal = goal
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
}

extension SurveySecondStepVC: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1 // We want only one column
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return ageArray.count
    }
    
    // MARK: - UIPickerViewDelegate methods
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return "\(ageArray[row])"
    }
    
    func pickerView(_ pickerView: UIPickerView, rowHeightForComponent component: Int) -> CGFloat {
        return 50.0
    }
    
    func pickerView(_ pickerView: UIPickerView, viewForRow row: Int, forComponent component: Int, reusing view: UIView?) -> UIView {
        var customLabel: CustomPickerLabel

        if let reusedView = view as? CustomPickerLabel {
            customLabel = reusedView
        } else {
            customLabel = CustomPickerLabel()
        }
        pickerView.subviews[1].alpha = 0
       customLabel.font = UIFont(name: "Montserrat-Bold", size: 14)
        customLabel.text = "\(ageArray[row])"
        customLabel.textAlignment = .center
        if row == pickerView.selectedRow(inComponent: component) {
                customLabel.textColor = UIColor(hexString: "#33BD8C") // Set selected row color to green
            age = customLabel.text ?? ""
            } else {
                customLabel.textColor = .black // Default color for non-selected rows
            }
        return customLabel
    }
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
      
        if pickerView == agePicker {
            self.age = "\(ageArray[row])"
            pickerView.reloadAllComponents()
        }
    }
}
