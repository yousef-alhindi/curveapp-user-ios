//
//  LoginVC.swift
//  CurveUserApp
//
//  Created by fluper on 22/04/24.
//

import UIKit

class LoginVC: UIViewController {

    @IBOutlet weak var viewSkip: UIView!
    @IBOutlet weak var btnCountryCode: UIButton!
    @IBOutlet weak var ltxtMobileNum: UITextField!
    @IBOutlet weak var btnCheckBox: UIButton!
    @IBOutlet weak var logoImageTop: NSLayoutConstraint!
    
    private var countryCode : String = LocationManager.sharedInstance.getCurrentLocationCode().dialCode
    var isCheck = false
    var isGuest = false
    var isGuestCallBack:(()->())?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        viewSkip.layer.cornerRadius = 19
        viewSkip.clipsToBounds = true
        viewSkip.layer.maskedCorners = [.layerMinXMinYCorner, .layerMinXMaxYCorner]
        self.logoImageTop.constant = 40
    }
    
    override func viewWillAppear(_ animated: Bool) {
        if isGuest == true{
            self.logoImageTop.constant = 90
        }else{
            self.logoImageTop.constant = 40
        }
    }
    
    private func validFields() -> Bool {
        var errorMessage : AlertConstant = .none
        let phoneNumber = String.getString(self.ltxtMobileNum.text)
        if countryCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errorMessage = .SelectCountryCode
        } else if phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
           errorMessage = .EnterMobileNumber
        } else if (!phoneNumber.isPhoneNumber(minDigit: 7,maxDigit: 12)) {
            errorMessage = .EnterValidMobileNumber
        }else if isCheck == false{
            errorMessage = .TermsConditions
        }
        if (errorMessage != .none) {
            self.showAlert(msg: errorMessage.rawValue.localiz())
        }
        self.view.endEditing(true)
        return errorMessage == .none
    }
    
    func setUpCountryCode(code:String)  {
        self.btnCountryCode.setTitle(code, for: .normal)
       // self.setUpFlagImage(code: code)
    }
    
    @IBAction func btnTapSkip(_ sender: UIButton) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            kSharedSceneDelegate.navigateToHomeVc()
        }
    }
    
    @IBAction func btnTapCountryCode(_ sender: UIButton) {
        CommonUtils.openPicker(controller: self) { _ , _, callingCode in
            self.setUpCountryCode(code: callingCode)
            self.countryCode = callingCode
        }
    }
    
    @IBAction func btnTapCheckBox(_ sender: UIButton) {
        sender.isSelected = !sender.isSelected
        if sender.isSelected {
            self.isCheck = true
        }else{
            self.isCheck = false
        }
    }
    
    @IBAction func btnTapContinue(_ sender: UIButton) {
        if (self.validFields()) {
            login()
        }
    }
}

extension LoginVC {
    func login() {
        let coordinate : [String:Any] = kSharedUserDefaults.getValue(Key: .userLocation) ?? [:]
        let phoneNumber : String = String.getString(self.ltxtMobileNum.text)
        let parameter:[String:Any] = [
            APIKeys.countryCode:self.btnCountryCode.titleLabel?.text ?? "",
            APIKeys.mobileNumber:phoneNumber,
            APIKeys.deviceType:2,
            APIKeys.deviceToken:kSharedUserDefaults.getValue(Key: .deviceToken) ?? "1234",
            APIKeys.lat:LocationManager.sharedInstance.location?.latitude ?? 0.0,
            APIKeys.long:LocationManager.sharedInstance.location?.longitude ?? 0.0]
        
        CommonUtils.showHud(show: true)
        WebService.sharedInstance.loginService(withParams: parameter) { user in
            CommonUtils.showHud(show: false)
            if self.isGuest == true{
                self.dismiss(animated: false, completion: {
                    self.isGuestCallBack?()
                })
            }else{
                let vc = OtpVerificationVC.instantiate(fromAppStoryboard: .Main)
                vc.otpScreenType = 0
                self.navigationController?.pushViewController(vc, animated: true)
            }
            
        }
    }
}

