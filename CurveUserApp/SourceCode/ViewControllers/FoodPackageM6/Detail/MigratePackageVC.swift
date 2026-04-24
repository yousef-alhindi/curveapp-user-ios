//
//  MigratePackageVC.swift
//  CurveUserApp
//
//  Created by fluper on 18/11/24.
//

import UIKit

class MigratePackageVC: UIViewController {

    @IBOutlet weak var txtFirstName: UITextField!
    @IBOutlet weak var txtLastName: UITextField!
    @IBOutlet weak var txtMobileNo: UITextField!
    @IBOutlet weak var btnCountry: UIButton!
    @IBOutlet weak var lblAddress: UILabel!
    @IBOutlet weak var lblAddressTitle: UILabel!
    @IBOutlet weak var imgLocation: UIImageView!
    @IBOutlet weak var viewAddress: UIView!
    
    var addressId = ""
    var userLatLong:[Double] = []
    var remark = ""
    var restId = ""
    var orderId = ""
    var address = ""
    var houseNo = ""
    var buildingNo = ""
    var landmarkName = ""
    var addressLabel:Int?
    var migrateScreenType = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        if migrateScreenType == 0{
            self.viewAddress.isHidden = true
        }else{
            self.viewAddress.isHidden = false
            self.lblAddress.text = address
            if addressLabel == 1{
                self.lblAddressTitle.text = "Home".localiz()
            }else if addressLabel == 2{
                self.lblAddressTitle.text = "Office".localiz()
            }else{
                self.lblAddressTitle.text = "Other".localiz()
            }
        }
    }
    
    func validFiled() -> Bool {
        var errorMessage : AlertConstant = .none
        if (String.getString(self.txtFirstName.text).isEmpty) {
            errorMessage = .FirstName
        }else if (String.getString(self.txtLastName.text).isEmpty){
            errorMessage = .LastName
        }else if (String.getString(self.txtMobileNo.text).isEmpty){
            errorMessage = .EnterMobileNumber
        }else if self.viewAddress.isHidden == true{
            errorMessage = .addAddress
        }
        
        if (errorMessage != .none) {
            self.showAlert(msg: errorMessage.rawValue.localiz())
        }
        self.view.endEditing(true)
        return errorMessage == .none
    }
    
    func backThreeController() {
        let viewControllers: [UIViewController] = self.navigationController!.viewControllers as [UIViewController]
        self.navigationController!.popToViewController(viewControllers[viewControllers.count - 4], animated: true)
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        if migrateScreenType == 0{
            self.navigationController?.popViewController(animated: true)
        }else if migrateScreenType == 1{
            self.backThreeController()
        }
    }
    
    @IBAction func btnTapCountryCode(_ sender: UIButton) {
    }
    
    @IBAction func btnTapAddAddress(_ sender: UIButton) {
        let vc = LocationVC.instantiate(fromAppStoryboard: .Home)
        vc.locationScreenType = 3
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapSendLink(_ sender: UIButton) {
        if validFiled(){
            self.migratePackageApi()
        }
    }
}

//MARK: API Integration
extension MigratePackageVC {
    private func migratePackageApi() {
        let param:[String:Any] = [APIKeys.orderId:kSharedAppDelegate.packageOrderId ?? "",
                                  APIKeys.restId:kSharedAppDelegate.restaurantId ?? "",
                                  APIKeys.countryCode:"+965",
                                  APIKeys.mobileNumber:txtMobileNo.text!,
                                  APIKeys.firstName:txtFirstName.text!,
                                  APIKeys.lastName:txtLastName.text!,
                                  APIKeys.lat:kSharedAppDelegate.latitude,
                                  APIKeys.long:kSharedAppDelegate.longitude,
                                  APIKeys.address:address,
                                  APIKeys.houseNo:houseNo,
                                  APIKeys.buildingName:buildingNo,
                                  APIKeys.landmarkName:landmarkName,
                                  APIKeys.addressLabel:addressLabel ?? 1,
                                  APIKeys.remark:remark
        ]
        WebService.sharedInstance.migratePackageOrder(dict: param) { add in
            kSharedSceneDelegate.navigateToHomeVcSelecterIndex(selectedIndex: 1)
        }
    }
}
