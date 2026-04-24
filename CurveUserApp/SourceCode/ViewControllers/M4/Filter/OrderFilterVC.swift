//
//  OrderFilterVC.swift
//  CurveUserApp
//
//  Created by fluper on 16/09/24.
//

import UIKit

class OrderFilterVC: UIViewController {
    @IBOutlet weak var viewTop: UIView!{
        didSet{
            viewTop.layer.cornerRadius = 30
            self.viewTop.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        }
    }
    @IBOutlet weak var imgOngoing: UIImageView!
    @IBOutlet weak var imgScheduled: UIImageView!
    @IBOutlet weak var imgPast: UIImageView!
    @IBOutlet var dismissView: UIView!
    @IBOutlet weak var viewScheduled: UIView!
    
    var orderFilterCallBack:((String)->())?
    var filterType = ""
    var supplementfilterType = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupGesture()
        self.setupUi()
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissViewTapped))
               dismissView.addGestureRecognizer(tapGesture)
    }
    
    func setupUi(){
       if kSharedAppDelegate.myOrderType == 0{
            viewScheduled.isHidden = false
           if filterType == "past"{
               self.imgPast.image = UIImage(named: "radio_btn_active")
               self.imgOngoing.image = UIImage(named: "radio_btn_inactive")
               self.imgScheduled.image = UIImage(named: "radio_btn_inactive")
           }else if filterType == "ongoing"{
               self.imgOngoing.image = UIImage(named: "radio_btn_active")
               self.imgScheduled.image = UIImage(named: "radio_btn_inactive")
               self.imgPast.image = UIImage(named: "radio_btn_inactive")
           }else if filterType == "scheduled"{
               self.imgScheduled.image = UIImage(named: "radio_btn_active")
               self.imgOngoing.image = UIImage(named: "radio_btn_inactive")
               self.imgPast.image = UIImage(named: "radio_btn_inactive")
           }
        }else if kSharedAppDelegate.myOrderType == 1{
            viewScheduled.isHidden = true
            if supplementfilterType == "past"{
                self.imgPast.image = UIImage(named: "radio_btn_active")
                self.imgOngoing.image = UIImage(named: "radio_btn_inactive")
                self.imgScheduled.image = UIImage(named: "radio_btn_inactive")
            }else if supplementfilterType == "ongoing"{
                self.imgOngoing.image = UIImage(named: "radio_btn_active")
                self.imgScheduled.image = UIImage(named: "radio_btn_inactive")
                self.imgPast.image = UIImage(named: "radio_btn_inactive")
            }
        }
        
    }
    
    @objc func dismissViewTapped() {
           self.dismiss(animated: true, completion: nil)
       }
    
    @IBAction func btnTapBack(_ sender: UIButton){
        self.dismiss(animated: true)
    }
    
    @IBAction func btnTapOrderType(_ sender: UIButton) {
        switch sender.tag {
        case 0:
            self.imgOngoing.image = UIImage(named: "radio_btn_active")
            self.imgScheduled.image = UIImage(named: "radio_btn_inactive")
            self.imgPast.image = UIImage(named: "radio_btn_inactive")
            self.dismiss(animated: true, completion: {
                self.orderFilterCallBack?("ongoing")
            })
        case 1:
            self.imgScheduled.image = UIImage(named: "radio_btn_active")
            self.imgOngoing.image = UIImage(named: "radio_btn_inactive")
            self.imgPast.image = UIImage(named: "radio_btn_inactive")
            self.dismiss(animated: true, completion: {
                self.orderFilterCallBack?("scheduled")
            })
        case 2:
            self.imgPast.image = UIImage(named: "radio_btn_active")
            self.imgOngoing.image = UIImage(named: "radio_btn_inactive")
            self.imgScheduled.image = UIImage(named: "radio_btn_inactive")
            self.dismiss(animated: true, completion: {
                self.orderFilterCallBack?("past")
            })
        default:
            break
        }
    }
}
