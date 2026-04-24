//
//  OtpVerificationVC.swift
//  CurveUserApp
//
//  Created by fluper on 22/04/24.
//

import UIKit

class OtpVerificationVC: UIViewController {
    
    @IBOutlet weak var txtDPOTPView: DPOTPView!
    @IBOutlet weak var txtFieldDigit1: UITextField!
    @IBOutlet weak var txtFieldDigit2: UITextField!
    @IBOutlet weak var txtFieldDigit3: UITextField!
    @IBOutlet weak var txtFieldDigit4: UITextField!
    @IBOutlet weak var txtFieldDigit5: UITextField!
    @IBOutlet weak var txtFieldDigit6: UITextField!
    @IBOutlet weak var lblTimer: UILabel!
    @IBOutlet weak var btnResend: UIButton!
    @IBOutlet weak var lblTimerLeading: NSLayoutConstraint!
    @IBOutlet weak var btnSubmit: UIButton!
    
    var timer: Timer?
    var counter: Int = 90
    var otpDigits = ""
    var otpScreenType = 0
    var accessToken = ""
    var isGuestComing = false
    var isGuestCallBack: ((Bool) -> ())?
    var backCallBack: (() -> ())?
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        txtDPOTPView.dpOTPViewDelegate = self
        txtDPOTPView.fontTextField = UIFont(name: "Montserrat-Regular", size: 20.0)!
        txtDPOTPView.textEdgeInsets = UIEdgeInsets(top: 0, left: -1, bottom: 0, right: 0)
        txtDPOTPView.editingTextEdgeInsets = .zero
        txtDPOTPView.text = ""
        
        setUpUI()
        setUpTimerUI(isStartTimer: true)
        lblTimerLeading.constant = -75
        startTimer()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateLocalizedTexts()
    }
    
    // MARK: - UI Setup
    func setUpUI() {
        if otpScreenType == 0 {
            btnSubmit.setTitle(NSLocalizedString("Submit".localiz(), comment: ""), for: .normal)
        } else if otpScreenType == 1 {
            btnSubmit.setTitle(NSLocalizedString("Delete".localiz(), comment: ""), for: .normal)
        }
    }
    
    private func setUpTimerUI(isStartTimer: Bool) {
        lblTimer.isHidden = !isStartTimer
        btnResend.isHidden = isStartTimer
    }
    
    func updateLocalizedTexts() {
        // This method helps when switching language dynamically
        btnSubmit.setTitle(NSLocalizedString("Submit".localiz(), comment: ""), for: .normal)
        btnResend.setTitle(NSLocalizedString("Resend OTP".localiz(), comment: ""), for: .normal)
        lblTimer.text = String(format: NSLocalizedString("Resend OTP in %d Secs".localiz(), comment: ""), counter)
    }
    
    // MARK: - Timer Handling
    private func startTimer() {
        stopTimer()
        counter = 90
        lblTimer.text = String(format: NSLocalizedString("Resend OTP in %d Secs".localiz(), comment: ""), counter)
        timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(handleTimer(_:)), userInfo: nil, repeats: true)
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    @objc func handleTimer(_ sender: Timer) {
        counter -= 1
        lblTimer.text = String(format: NSLocalizedString("Resend OTP in %d Secs".localiz(), comment: ""), counter)
        
        if counter == 0 {
            setUpTimerUI(isStartTimer: false)
            stopTimer()
        }
    }
    
    // MARK: - Actions
    @IBAction func btnTapBack(_ sender: UIButton) {
        if isGuestComing {
            dismiss(animated: false) { self.backCallBack?() }
        } else {
            navigationController?.popViewController(animated: true)
        }
    }
    
    @IBAction func btnTapResendOtp(_ sender: UIButton) {
        WebService.sharedInstance.resendOTP { user in
            self.setUpTimerUI(isStartTimer: true)
            self.txtDPOTPView.text = ""
            self.otpDigits = ""
            self.txtDPOTPView.becomeFirstResponder()
            self.startTimer()
        }
    }
    
    @IBAction func btnTapSubmit(_ sender: UIButton) {
        fieldValidation()
    }
    
    // MARK: - Validation
    func fieldValidation() {
        if otpDigits.count != 6 {
            showAlert(msg: NSLocalizedString("Please enter OTP".localiz(), comment: ""))
            return
        }
        if otpScreenType == 0 {
            verifyOTP()
        } else if otpScreenType == 1 {
            deleteAccountVerifyOTPApi()
        }
    }
}

// MARK: - API Calls
extension OtpVerificationVC {
    
    public func verifyOTP() {
        let parameter: [String: Any] = [APIKeys.OTP: otpDigits]
        WebService.sharedInstance.verifyOTP(withParams: parameter) { user in
            if self.isGuestComing {
                self.dismiss(animated: false) {
                    UserDefaults.standard.setValue("Yes", forKey: "isLogin")
                    self.isGuestCallBack?(user.isProfileCompleted ?? false)
                }
            } else {
                if user.isProfileCompleted == true {
                    UserDefaults.standard.setValue("Yes", forKey: "isLogin")
                    if self.otpScreenType == 0 {
                        kSharedSceneDelegate.navigateToHomeVc()
                    } else if self.otpScreenType == 1 {
                        let vc = DeleteAccountPopUpVC.instantiate(fromAppStoryboard: .Home)
                        vc.modalTransitionStyle = .crossDissolve
                        vc.modalPresentationStyle = .overFullScreen
                        vc.popUpScreenType = 0
                        vc.deleteCallBack = {
                            self.dismiss(animated: true) {
                                kSharedSceneDelegate.navigateToLoginVc()
                            }
                        }
                        self.navigationController?.present(vc, animated: true)
                    }
                } else {
                    if self.otpScreenType == 0 {
                        let vc = CompleteProfileViewController.instantiate(fromAppStoryboard: .Main)
                        vc.phoneNumber = user.mobileNumber ?? ""
                        vc.countryCode = user.countryCode ?? ""
                        self.navigationController?.pushViewController(vc, animated: true)
                    }
                }
            }
        }
    }
    
    public func deleteAccountVerifyOTPApi() {
        let parameter: [String: Any] = [APIKeys.OTP: otpDigits]
        let header = ["access_token": accessToken]
        WebService.sharedInstance.deleteAccountVerifyOTP(withParams: parameter) { user in
            if self.otpScreenType == 1 {
                let vc = DeleteAccountPopUpVC.instantiate(fromAppStoryboard: .Home)
                vc.popUpScreenType = 0
                vc.deleteCallBack = {
                    self.dismiss(animated: true) {
                        kSharedSceneDelegate.navigateToLoginVc()
                    }
                }
                vc.modalTransitionStyle = .crossDissolve
                vc.modalPresentationStyle = .overFullScreen
                self.navigationController?.present(vc, animated: true)
            }
        }
    }
}

// MARK: - DPOTPViewDelegate
extension OtpVerificationVC: DPOTPViewDelegate {
    func dpOTPViewAddText(_ text: String, at position: Int) {
        otpDigits = text
        print("addText:- \(text) at:- \(position)")
    }
    
    func dpOTPViewRemoveText(_ text: String, at position: Int) {
        print("removeText:- \(text) at:- \(position)")
    }
    
    func dpOTPViewChangePositionAt(_ position: Int) {
        print("at:-\(position)")
    }
    func dpOTPViewBecomeFirstResponder() { }
    func dpOTPViewResignFirstResponder() { }
}
