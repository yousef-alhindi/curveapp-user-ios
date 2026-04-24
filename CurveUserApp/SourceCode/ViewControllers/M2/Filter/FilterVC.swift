//
//  FilterVC.swift
//  CurveUserApp
//
//  Created by fluper on 02/05/24.
//

import UIKit

class FilterVC: UIViewController {
    
    @IBOutlet weak var viewTop: UIView!{
        didSet{
            viewTop.layer.cornerRadius = 30
            self.viewTop.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        }
    }
    
    @IBOutlet var btnRatingType: [UIButton]!
    @IBOutlet weak var imgRadioHigh: UIImageView!
    @IBOutlet weak var imgRadioLow: UIImageView!
    @IBOutlet weak var lblTilte: UILabel!
    @IBOutlet weak var lblFilterType1: UILabel!
    @IBOutlet weak var lblFilterType2: UILabel!
    @IBOutlet var dismissView: UIView!
    
    var filterScreenType = 0
    var packageDuration = 0
    var packageDurationCallBack:((Int?)->())?
    var duration:Int?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupGesture()
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissViewTapped))
                dismissView.addGestureRecognizer(tapGesture)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.setUpScreen()
    }
    
    func setUpScreen(){
        if self.filterScreenType == 0 || self.filterScreenType == 4 {
            self.lblTilte.text = "Rating".localiz()
            self.lblFilterType1.text = "High to Low".localiz()
            self.lblFilterType2.text = "Low to High".localiz()
        }else if self.filterScreenType == 1{
            self.lblTilte.text = "Price".localiz()
            self.lblFilterType1.text = "High to Low".localiz()
            self.lblFilterType2.text = "Low to High".localiz()
        }else if self.filterScreenType == 2{
            self.lblTilte.text = "Delivery".localiz()
            self.lblFilterType1.text = "Delivery".localiz()
            self.lblFilterType2.text = "Takeaway".localiz()
        }else if self.filterScreenType == 3{
            self.lblTilte.text = "Filter".localiz()
            self.lblFilterType1.text = "Weekly".localiz()
            self.lblFilterType2.text = "Monthly".localiz()
            if duration == 1{
                self.imgRadioHigh.image = UIImage(named: "radio_btn_active")
                self.imgRadioLow.image = UIImage(named: "radio_btn_inactive")
            }else if duration == 2{
                self.imgRadioLow.image = UIImage(named: "radio_btn_active")
                self.imgRadioHigh.image = UIImage(named: "radio_btn_inactive")
            }
        }
    }
    
    @objc func dismissViewTapped() {
           self.dismiss(animated: true, completion: nil)
       }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
    
    
    @IBAction func btnTapRatingType(_ sender: UIButton) {
        switch sender.tag {
        case 0:
            self.imgRadioHigh.image = UIImage(named: "radio_btn_active")
            self.imgRadioLow.image = UIImage(named: "radio_btn_inactive")
            self.dismiss(animated: true, completion: {
                if self.filterScreenType == 3{
                    self.packageDuration = 1
                    self.packageDurationCallBack?(self.packageDuration)
                }
            })
            
        case 1:
            self.imgRadioLow.image = UIImage(named: "radio_btn_active")
            self.imgRadioHigh.image = UIImage(named: "radio_btn_inactive")
            self.dismiss(animated: true, completion: {
                if self.filterScreenType == 3{
                    self.packageDuration = 2
                    self.packageDurationCallBack?(self.packageDuration)
                }
            })        default:
            break
        }
    }
}
