//
//  TermsAndConditionsVC.swift
//  CurveDeliveryApp
//
//  Created by fluper on 09/01/25.
//

import UIKit
enum title {
case privacyPolicy, termsConditions, aboutUs
}

class TermsAndConditionsVC: UIViewController {

    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var txtView: UITextView!
    
    var titleType:title?
    var CMS:CMSDataModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()

    }
    
    override func viewWillAppear(_ animated: Bool) {
        switch titleType {
        case .privacyPolicy:
            self.lblTitle.text = "Privacy Policy"
            self.getCMSApi(type: 1)
        case .termsConditions:
            self.lblTitle.text = "Terms & Conditions"
            self.getCMSApi(type: 2)
        case .aboutUs:
            self.lblTitle.text = "About Us"
            self.getCMSApi(type: 3)
        default:
            break
        }
    }
    
    func setUpData(){
        if let htmlString = CMS?.description {
            if let data = htmlString.data(using: .utf8) {
                do {
                    let attributedString = try NSAttributedString(
                        data: data,
                        options: [.documentType: NSAttributedString.DocumentType.html,
                                  .characterEncoding: String.Encoding.utf8.rawValue],
                        documentAttributes: nil
                    )
                    self.txtView.text = attributedString.string
                } catch {
                    self.txtView.text = htmlString 
                }
            }
        }

    }

    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
}
extension TermsAndConditionsVC{
    private func getCMSApi(type:Int) {
        WebService.sharedInstance.getCMSData(type: type) { data in
            self.CMS = data
            self.setUpData()
        }
    }
}
