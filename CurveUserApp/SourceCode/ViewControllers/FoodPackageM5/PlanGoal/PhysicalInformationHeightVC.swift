//
//  PhysicalInformationHeightVC.swift
//  CurveUserApp
//
//  Created by fluper on 15/10/24.
//

import UIKit
import RangePicker

class PhysicalInformationHeightVC: UIViewController , RulerViewDelegate {
    
    @IBOutlet weak var lblValue:UILabel!
    @IBOutlet weak var ruler: RulerView!
    @IBOutlet var btnIcreDec: [UIButton]!
    
    var height:Int?
    var gender:String?
    var age:String?
    var goal:String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        ruler.delegate = self
        // Initial update to the height label
        updateHeightLabel()
    }
    
    private func updateHeightLabel() {
        lblValue.text = "\(ruler.currentValue) \("cm")"
        self.height = ruler.currentValue
    }
    
    func rulerView(_ rulerView: RulerView, didChangeValue value: Int) {
       // stepper.value = Double(value)
        updateHeightLabel()
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapDecrease(_ sender: UIButton) {
        let newValue = ruler.currentValue - 1
            ruler.setValue(newValue)
            updateHeightLabel()
    }
    
    @IBAction func btnTapIncrease(_ sender: UIButton) {
        let newValue = ruler.currentValue + 1
           ruler.setValue(newValue)
           updateHeightLabel()
    }
    
    @IBAction func btnTapBottomBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapNext(_ sender: UIButton) {
        let vc = PhysicalInformationWeightVC.instantiate(fromAppStoryboard: .FoodPackage)
        vc.gender = gender
        vc.age = age
        vc.height = height
        vc.goal = goal
        self.navigationController?.pushViewController(vc, animated: true)
    }
}
