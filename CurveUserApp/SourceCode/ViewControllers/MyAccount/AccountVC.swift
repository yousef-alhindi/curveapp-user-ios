//
//  AccountVC.swift
//  CurveUserApp
//
//  Created by fluper on 25/04/24.
//

import UIKit
import SDWebImage

class AccountVC: UIViewController {

    @IBOutlet weak var imgProfile: CustomImageView!
    @IBOutlet weak var lblUserName: UILabel!
    @IBOutlet weak var lblMobileNo: UILabel!
    @IBOutlet weak var imgPhone: UIImageView!
    @IBOutlet weak var btnEdit: UIButton!
    @IBOutlet weak var btnLogin: UIButton!
    @IBOutlet weak var lblGuestUser: UILabel!
    @IBOutlet weak var btnLogout: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.setUpData()
    }
    
    func setUpData(){
        let login = UserDefaults.standard.string(forKey: "isLogin")
        if login == "Yes" || Global.shared.user?.mobileNumber != nil{
            let data = Global.shared.user
            self.imgProfile.sd_setImage(with: URL(string: String.getString(data?.profileImage)), placeholderImage: #imageLiteral(resourceName: "user_ic"), options: .highPriority, completed: nil)
            self.lblUserName.text = data?.fullName
            self.lblMobileNo.text = String.getString(data?.countryCode) + "-" + String.getString(data?.mobileNumber)
            self.imgPhone.isHidden = false
            btnEdit.isHidden = false
            btnLogin.isHidden = true
            lblGuestUser.isHidden = true
            btnLogout.isHidden = false
        }else{
            let data = Global.shared.user
            self.imgProfile.sd_setImage(with: URL(string: String.getString(data?.profileImage)), placeholderImage: #imageLiteral(resourceName: "user_ic"), options: .highPriority, completed: nil)
            self.lblUserName.isHidden = true
            self.lblMobileNo.isHidden = true
            self.imgPhone.isHidden = true
            btnEdit.isHidden = true
            btnLogin.isHidden = false
            lblGuestUser.isHidden = false
            btnLogout.isHidden = true
        }
    }
    
    @IBAction func btnTapLogout(_ sender: UIButton) {
        let vc = LogoutPopupVC.instantiate(fromAppStoryboard: .Home)
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overFullScreen
        vc.logoutCallBack = {
            self.logoutApi()
        }
        self.navigationController?.present(vc, animated: true)
       
    }
    
    @IBAction func btnTapEdit(_ sender: UIButton) {
        let vc = MyProfileVC.instantiate(fromAppStoryboard: .Home)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapLogin(_ sender: UIButton) {
        kSharedSceneDelegate.logoutUser()
    }
    
    
    @IBAction func tapLoyality(_ sender: Any) {
        let vc = LoyaltyRewardsVC.instantiate(fromAppStoryboard: .Home)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func tapSupport(_ sender: Any) {
        let vc = CustomerSupportVC.instantiate(fromAppStoryboard: .Home)
        self.navigationController?.pushViewController(vc, animated: true)
       
    }
    
    @IBAction func tapAbout(_ sender: Any) {
        let vc = AboutUsVC.instantiate(fromAppStoryboard: .Home)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func tapFAQ(_ sender: Any) {
        let vc = FAQVC.instantiate(fromAppStoryboard: .Home)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func TAPrEFER(_ sender: Any) {
            let myWebsite = NSURL(string:"www.google.com")
            let shareAll = [myWebsite]
            let activityViewController = UIActivityViewController(activityItems: shareAll, applicationActivities: nil)
            activityViewController.popoverPresentationController?.sourceView = self.view
            self.present(activityViewController, animated: true, completion: nil)
    }
    
    @IBAction func tapChange(_ sender: Any) {
        let vc = Changelang.instantiate(fromAppStoryboard: .Home)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func tapRAte(_ sender: Any) {
    }
    
    @IBAction func btnTapFavorites(_ sender: UIButton) {
        if Global.shared.user?.mobileNumber != nil{
            let vc = FavoritesVC.instantiate(fromAppStoryboard: .Home)
            self.navigationController?.pushViewController(vc, animated: true)
        }else{
            CommonUtils.showToast(message: "Please Login!".localiz())
        }
    }
    
    @IBAction func btnTapSavedAddresses(_ sender: UIButton) {
        if Global.shared.user?.mobileNumber != nil{
            let vc = SavedAddressesVC.instantiate(fromAppStoryboard: .Checkout)
            vc.savedAddressScreenType = 0
            self.navigationController?.pushViewController(vc, animated: true)
        }else{
            CommonUtils.showToast(message: "Please Login!".localiz())
        }
    }
    
}
extension AccountVC{
    func logoutApi(){
        CommonUtils.showHud(show: true)
        WebService.sharedInstance.logout { user in
            CommonUtils.showHud(show: false)
            UserDefaults.standard.setValue("No", forKey: "isLogin")
            kSharedSceneDelegate.logoutUser()
        }
    }
}
