//
//  CancelOrderPopUpVC.swift
//  CurveUserApp
//
//  Created by fluper on 17/09/24.
//

import UIKit

class CancelOrderPopUpVC: UIViewController {

    @IBOutlet weak var viewTop: UIView!{
        didSet{
            self.viewTop.layer.cornerRadius = 30
            self.viewTop.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        }
    }
    @IBOutlet weak var tblCancelReason: UITableView!
    @IBOutlet weak var viewReason: CustomView!
    @IBOutlet weak var viewHeight: NSLayoutConstraint!
    @IBOutlet weak var txtEnterReason: UITextField!
    @IBOutlet var dismissView: UIView!
    
    var dismissCallBack:((String)->())?
    var arrCancelReason = ["Change of Mind", "Delayed Delivery", "Order Mistake", "Delivery Issues", "Budget Constraints","Wrong Restaurant","Other"]
    var selectedIndex = -1
    var reason = ""
    var orderId = ""
    var getReason = ""
 
    override func viewDidLoad() {
        super.viewDidLoad()
        self.viewReason.isHidden = true
        self.viewHeight.constant = 0
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissViewTapped))
               dismissView.addGestureRecognizer(tapGesture)
    }
    
    @objc func dismissViewTapped() {
           self.dismiss(animated: true, completion: nil)
       }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
    
    @IBAction func btnTapSubmit(_ sender: UIButton) {
        if selectedIndex == -1{
            showAlert(msg: "Please Select Reason".localiz())
        }else{
            if self.reason == ""{
                reason = self.txtEnterReason.text ?? ""
            }
            self.dismiss(animated: true, completion: {
                self.dismissCallBack?(self.reason)
            })
        }
        
    }
    
}
extension CancelOrderPopUpVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return arrCancelReason.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tblCancelReason.dequeueReusableCell(withIdentifier: "CancelReasonTableCell", for: indexPath) as! CancelReasonTableCell
        cell.lblCancelReason.text = arrCancelReason[indexPath.row]
        if selectedIndex == indexPath.row{
            self.reason = cell.lblCancelReason.text ?? ""
            cell.imgRadio.image = UIImage(named: "radio_btn_active")
            if self.arrCancelReason[indexPath.row] == "Other"{
                self.viewReason.isHidden = false
                self.viewHeight.constant = 50
            }else{
                self.viewReason.isHidden = true
                self.viewHeight.constant = 0
            }
        }else{
            cell.imgRadio.image = UIImage(named: "radio_btn_inactive")
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        35
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedIndex = indexPath.row
        self.tblCancelReason.reloadData()
    }
}

class CancelReasonTableCell: UITableViewCell{
    
    @IBOutlet weak var imgRadio: UIImageView!
    @IBOutlet weak var lblCancelReason: UILabel!
    
    
}
    
    
