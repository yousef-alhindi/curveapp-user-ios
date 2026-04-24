//
//  SupplementFilterByVC.swift
//  CurveUserApp
//
//  Created by fluper on 26/12/24.
//

import UIKit

class SupplementFilterByVC: UIViewController {
    
    @IBOutlet weak var viewTop: UIView!{
        didSet{
            viewTop.layer.cornerRadius = 30
            self.viewTop.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        }
    }
    @IBOutlet weak var genderFilter: UIStackView!
    @IBOutlet weak var bundleFilter: UIStackView!
    @IBOutlet weak var verticalSpace: NSLayoutConstraint!
    @IBOutlet weak var imgRadioGain: UIImageView!
    @IBOutlet weak var imgRadioLoss: UIImageView!
    @IBOutlet weak var imgRadioMan: UIImageView!
    @IBOutlet weak var imgRadioWomen: UIImageView!
    @IBOutlet weak var imgRadioUnisex: UIImageView!
    @IBOutlet var dismissView: UIView!
    
    var supplementFilterScreenType = 0
    var applyCallBack:((String)->())?
    var clearCallBack:(()->())?
    var filterType:String?
    var selectedFilterType:String?

    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupGesture()
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissViewTapped))
                dismissView.addGestureRecognizer(tapGesture)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        if self.supplementFilterScreenType == 0 || self.supplementFilterScreenType == 1{
            self.genderFilter.isHidden = true
            self.bundleFilter.isHidden = false
            self.verticalSpace.constant = -40
        }else{
            self.genderFilter.isHidden = false
            self.bundleFilter.isHidden = true
            self.verticalSpace.constant = 24
        }
        if selectedFilterType == "Weight Gain"{
            self.imgRadioGain.image = UIImage(named: "radio_btn_active")
            self.imgRadioLoss.image = UIImage(named: "radio_btn_inactive")
        }else if selectedFilterType == "Weight Loss"{
            self.imgRadioLoss.image = UIImage(named: "radio_btn_active")
            self.imgRadioGain.image = UIImage(named: "radio_btn_inactive")
        }else{
            self.imgRadioLoss.image = UIImage(named: "radio_btn_inactive")
            self.imgRadioGain.image = UIImage(named: "radio_btn_inactive")
        }
    }
    
    @objc func dismissViewTapped() {
            self.dismiss(animated: true, completion: nil)
        }

    @IBAction func btnTapBack(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
    
    @IBAction func btnTapFilterbyWeight(_ sender: UIButton) {
        switch sender.tag {
        case 0:
            self.imgRadioGain.image = UIImage(named: "radio_btn_active")
            self.imgRadioLoss.image = UIImage(named: "radio_btn_inactive")
            self.filterType = "Weight Gain"
        case 1:
            self.imgRadioLoss.image = UIImage(named: "radio_btn_active")
            self.imgRadioGain.image = UIImage(named: "radio_btn_inactive")
            self.filterType = "Weight Loss"
        default:
            break
        }
    }
    
    @IBAction func btnTapFilterByGender(_ sender: UIButton) {
        switch sender.tag {
        case 0:
            self.imgRadioMan.image = UIImage(named: "radio_btn_active")
            self.imgRadioWomen.image = UIImage(named: "radio_btn_inactive")
            self.imgRadioUnisex.image = UIImage(named: "radio_btn_inactive")
        case 1:
            self.imgRadioWomen.image = UIImage(named: "radio_btn_active")
            self.imgRadioMan.image = UIImage(named: "radio_btn_inactive")
            self.imgRadioUnisex.image = UIImage(named: "radio_btn_inactive")
        case 2:
            self.imgRadioUnisex.image = UIImage(named: "radio_btn_active")
            self.imgRadioMan.image = UIImage(named: "radio_btn_inactive")
            self.imgRadioWomen.image = UIImage(named: "radio_btn_inactive")
            break
        default:
            break
        }
    }
    
    @IBAction func btnTapClear(_ sender: UIButton) {
        self.dismiss(animated: true, completion: {
            self.clearCallBack?()
        })
    }
    
    @IBAction func btnTapApply(_ sender: UIButton) {
        self.dismiss(animated: true, completion: {
            if self.supplementFilterScreenType == 0 || self.supplementFilterScreenType == 1{
                self.applyCallBack?(self.filterType ?? "")
            }
            
        })
    }
    
}
