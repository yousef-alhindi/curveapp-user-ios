//
//  DeleteAccountVC.swift
//  CurveUserApp
//
//  Created by fluper on 17/07/24.
//

import UIKit

class DeleteAccountVC: UIViewController {

    @IBOutlet weak var btnCountry: UIButton!
    @IBOutlet weak var txtMobileNo: UITextField!
    
    var countryCode : String = "+965"
    var accessToken = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()

    }
    
    func setUpCountryCode(code:String)  {
        self.btnCountry.setTitle(code, for: .normal)
    }
    
    private func validFields() -> Bool {
        var errorMessage : AlertConstant = .none
        let phoneNumber = String.getString(self.txtMobileNo.text)
        if countryCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errorMessage = .SelectCountryCode
        } else if phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
           errorMessage = .EnterMobileNumber
        } else if (!phoneNumber.isPhoneNumber(minDigit: 7,maxDigit: 12)) {
            errorMessage = .EnterValidMobileNumber
        }else if txtMobileNo.text != Global.shared.user?.mobileNumber{
            errorMessage = .CorrectMobileNumber
        }
        if (errorMessage != .none) {
            self.showAlert(msg: errorMessage.rawValue.localiz())
        }
        self.view.endEditing(true)
        return errorMessage == .none
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapCountryCode(_ sender: UIButton) {
        CommonUtils.openPicker(controller: self) { _ , _, callingCode in
            self.setUpCountryCode(code: callingCode)
            self.countryCode = callingCode
        }
    }
    
    @IBAction func btnTapGetOtp(_ sender: UIButton) {
        if validFields(){
            self.getOtpDeleteAcoount()
        }
        
    }
}
extension DeleteAccountVC{
    func getOtpDeleteAcoount() {
        let phoneNumber : String = String.getString(self.txtMobileNo.text)
        let parameter:[String:Any] = [
            APIKeys.countryCode:self.btnCountry.titleLabel?.text ?? "",
            APIKeys.mobileNumber:phoneNumber]
        
        CommonUtils.showHud(show: true)
        WebService.sharedInstance.loginService(withParams: parameter) { user in
            CommonUtils.showHud(show: false)
            self.accessToken = user.accessToken ?? ""
            let vc = OtpVerificationVC.instantiate(fromAppStoryboard: .Main)
            vc.otpScreenType = 1
            vc.accessToken = self.accessToken
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }

}
