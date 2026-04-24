//
//  PhysicalInformationWeightVC.swift
//  CurveUserApp
//
//  Created by fluper on 15/10/24.
//

import UIKit


class PhysicalInformationWeightVC: UIViewController {
   
    @IBOutlet weak var viewPresentWeight: ScrollableRulerScaleView!
    @IBOutlet weak var viewTargetWeight: ScrollableRulerScaleView!
    
    private let scrollableRuler = ScrollableRulerScaleView()
    
    var presentWeight = 40
    var height:Int?
    var gender:String?
    var age:String?
    var goal:String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        viewPresentWeight.backgroundColor = .white
        viewTargetWeight.backgroundColor = .white
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapBottomBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapNext(_ sender: UIButton) {
        let vc = SurveyFifthStepVC.instantiate(fromAppStoryboard: .FoodPackage)
        vc.age = age
        vc.gender = gender
        vc.height = height
        vc.presentWeight = presentWeight
        vc.goal = goal
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

extension PhysicalInformationWeightVC{
    
    private func setupScrollableRuler() {
        viewPresentWeight.addSubview(scrollableRuler)
        scrollableRuler.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            scrollableRuler.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            scrollableRuler.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            scrollableRuler.widthAnchor.constraint(equalTo: view.widthAnchor),
            scrollableRuler.heightAnchor.constraint(equalToConstant: 300)
        ])
    }
}
