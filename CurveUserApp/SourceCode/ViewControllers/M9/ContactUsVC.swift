//
//  ContactUsVC.swift
//  CurveDeliveryApp
//
//  Created by fluper on 09/01/25.
//

import UIKit
import MessageUI

class ContactUsVC: UIViewController, MFMailComposeViewControllerDelegate {

    @IBOutlet weak var lblDescription: UILabel!
    @IBOutlet weak var lblEmail: UILabel!
    @IBOutlet weak var lblMobileNumber: UILabel!
    
    var CMS:CMSDataModel?
    fileprivate let application = UIApplication.shared
    
    override func viewDidLoad() {
        super.viewDidLoad()

    }
    override func viewWillAppear(_ animated: Bool) {
        self.ContactUsApi(type: 4)
    }
    
    func setUpData(){
        self.lblEmail.text = CMS?.contactDetail?.email
        self.lblMobileNumber.text = CMS?.contactDetail?.phoneNumber
       // self.lblDescription.text = CMS?.description
    }
    func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
        controller.dismiss(animated: true, completion: nil)
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapEmail(_ sender: UIButton) {
        if MFMailComposeViewController.canSendMail() {
               let mailComposeViewController = MFMailComposeViewController()
               mailComposeViewController.mailComposeDelegate = self
               mailComposeViewController.setToRecipients([lblEmail.text ?? ""])
               mailComposeViewController.setSubject("Subject") // Set your email subject here
               mailComposeViewController.setMessageBody("Body", isHTML: false) // Set your email body here

               present(mailComposeViewController, animated: true, completion: nil)
           } else {
               // Show an alert indicating that the device cannot send email
           }
    }
    
    @IBAction func btnTapMobileNumber(_ sender: UIButton) {
        if let phoneURL = URL(string: "tel://" + "\(lblMobileNumber.text ?? "")"){
                   if application.canOpenURL(phoneURL){
                       application.open(phoneURL, options: [:], completionHandler: nil)
                   } else {
                       //alert
                   }
               }
    }
    
}
extension ContactUsVC{
    private func ContactUsApi(type:Int) {
        WebService.sharedInstance.getCMSData(type: type) { data in
            self.CMS = data
            self.setUpData()
        }
    }
}
