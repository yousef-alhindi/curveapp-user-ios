//
//  NewAddressVC.swift
//  CurveUserApp
//
//  Created by shweta singh on 15/09/24.
//

import UIKit

class NewAddressVC: UIViewController {
    
    enum hasAddAddressCame{
        case addAddress, updateAddress, migrateAddress
    }
    
    @IBOutlet weak var txtHouseNo: UITextField!
    @IBOutlet weak var txtBuilding: UITextField!
    @IBOutlet weak var txtLandmark: UITextField!
    @IBOutlet weak var txtEnterOther: UITextField!
    @IBOutlet var btnAddressType: [UIButton]!
    @IBOutlet weak var lblFullAddress: UILabel!
    @IBOutlet weak var lblAddressTitle: UILabel!
    @IBOutlet weak var viewLable: UIView!
    
    var fullAddress = ""
    var houseNum = ""
    var buildingBlockNo = ""
    var landmark = ""
    var addAddress: AddressDataModel?
    var addressType = 1
    var addressTitle:Int = 0
    var delegate:hasAddAddressCame?
    var addressId = ""
    var otherAddressName = ""
    var migrateAdrressDadaCallBack:((String, String,String,String,String, String,String)->())?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.viewLable.isHidden = true
    }
    
    override func viewWillAppear(_ animated: Bool) {
        switch delegate {
        case .addAddress:
            self.lblFullAddress.text = fullAddress
            self.txtBuilding.text = buildingBlockNo
            self.txtHouseNo.text = houseNum
            self.txtLandmark.text = landmark
        case .updateAddress:
            self.setUpData()
        case .migrateAddress:
            self.lblFullAddress.text = fullAddress
            self.txtBuilding.text = buildingBlockNo
            self.txtHouseNo.text = houseNum
            self.txtLandmark.text = landmark
        default:
            break
        }
    }
    private func validFields() -> Bool {
        var errorMessage : AlertConstant = .none
        if self.txtHouseNo.text!.isEmpty{
            errorMessage = .houseNo
        }else if addressType == 3 && self.txtEnterOther.text!.isEmpty {
            errorMessage = .titleAddress
        }
        if (errorMessage != .none) {
            self.showAlert(msg: errorMessage.rawValue.localiz())
        }
        self.view.endEditing(true)
        return errorMessage == .none
    }
    func backTwoController() {
        let viewControllers: [UIViewController] = self.navigationController!.viewControllers as [UIViewController]
        self.navigationController!.popToViewController(viewControllers[viewControllers.count - 3], animated: true)
    }
    
    func setUpAddressType(index: Int) {
        // Reset all buttons to default state
        self.btnAddressType.forEach {
            $0.backgroundColor = UIColor(hexString: "#F6F6F6")
            $0.setTitleColor(UIColor(hexString: "#333333"), for: .normal)
            $0.layer.borderWidth = 1
            $0.layer.borderColor = UIColor.clear.cgColor
            $0.titleLabel?.font = UIFont(name: "Montserrat-Regular", size: 12)
        }
        
        // Highlight the selected button
        self.btnAddressType[index].backgroundColor = UIColor(hexString: "#D7FFF0")
        self.btnAddressType[index].setTitleColor(UIColor(hexString: "#33BD8C"), for: .normal)
        self.btnAddressType[index].layer.borderColor = UIColor(hexString: "#33BD8C").cgColor
        self.btnAddressType[index].titleLabel?.font = UIFont(name: "Montserrat-SemiBold", size: 12)
    }

    func setUpData() {
        self.lblFullAddress.text = fullAddress
        self.txtBuilding.text = buildingBlockNo
        self.txtHouseNo.text = houseNum
        self.txtLandmark.text = landmark
        self.txtEnterOther.text = otherAddressName
        switch addressTitle {
        case 1:
            self.lblAddressTitle.text = "Home".localiz()
            setUpAddressType(index: 0)
        case 2:
            self.lblAddressTitle.text = "Work".localiz()
            setUpAddressType(index: 1)
        case 3:
            self.lblAddressTitle.text = otherAddressName
            setUpAddressType(index: 2)
        default:
            break
        }
    }

    @IBAction func btnTapBack(_ sender: UIButton) {
        switch delegate {
        case .migrateAddress:
//             backTwoController()
            self.navigationController?.popViewController(animated: true)
        default:
            let vc = SavedAddressesVC.instantiate(fromAppStoryboard: .Checkout)
            vc.savedAddressScreenType = 0
            self.navigationController?.pushViewController(vc, animated: false)
        }
    }
    
    @IBAction func btnTapChange(_ sender: UIButton) {
        let vc = LocationVC.instantiate(fromAppStoryboard: .Home)
        vc.locationScreenType = 2
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapAddressType(_ sender: UIButton) {
        self.setUpAddressType(index: sender.tag)
        if sender.tag == 0{
            self.lblAddressTitle.text = "Home".localiz()
            self.addressType = 1
            viewLable.isHidden = true
        }else if sender.tag == 1{
            self.lblAddressTitle.text = "Work".localiz()
            viewLable.isHidden = true
            self.addressType = 2
        }else if sender.tag == 2{
            self.lblAddressTitle.text = "Other".localiz()
            viewLable.isHidden = false
            self.addressType = 3
        }
    }
    
    @IBAction func btnTapSaveAddress(_ sender: UIButton) {
        switch delegate {
        case .addAddress:
            self.addAddressApi()
        case .updateAddress:
            self.UpdateAddressApi()
        case .migrateAddress:
        //    migrateAdrressDadaCallBack!(self.lblFullAddress.text ?? "", self.lblFullAddress.text ?? "", self.txtBuilding.text ?? "", self.txtHouseNo.text ?? "", self.txtLandmark.text ?? "", self.lblAddressTitle.text ?? "", self.txtEnterOther.text ?? "")
            let vc = MigratePackageVC.instantiate(fromAppStoryboard: .FoodPackage)
            vc.migrateScreenType = 1
            vc.address = self.lblFullAddress.text ?? ""
            vc.address = self.lblFullAddress.text ?? ""
            vc.buildingNo = self.txtBuilding.text ?? ""
            vc.houseNo = self.txtHouseNo.text ?? ""
            vc.landmarkName = self.txtLandmark.text ?? ""
            vc.addressLabel = addressType
            vc.remark = self.txtEnterOther.text ?? ""
            self.navigationController?.pushViewController(vc, animated: true)
        default:
            break
        }
    }
}

//MARK: Api Integration
extension NewAddressVC{
    private func addAddressApi() {
        let formattedLat = String(format: "%.2f", kSharedAppDelegate.latitude)
        let formattedLong = String(format: "%.2f", kSharedAppDelegate.longitude)
        let param:[String:Any] = [APIKeys.lat: formattedLat,
                                  APIKeys.long: formattedLong,
                                  APIKeys.address:lblFullAddress.text ?? "",
                                  APIKeys.houseNo:txtHouseNo.text ?? "",
                                  APIKeys.buildingName:txtBuilding.text ?? "",
                                  APIKeys.landmarkName: txtLandmark.text ?? "",
                                  APIKeys.addressLabel:addressType,
                                  APIKeys.remark:self.txtEnterOther.text ?? ""
        ]
        WebService.sharedInstance.addAddress(dict: param) { add in
            self.addAddress  = add
            let vc = DeleteAccountPopUpVC.instantiate(fromAppStoryboard: .Home)
            vc.popUpScreenType = 1
            vc.modalTransitionStyle = .crossDissolve
            vc.modalPresentationStyle = .overFullScreen
            vc.deleteCallBack = {
                self.dismiss(animated: true,completion: {
                    let vc = SavedAddressesVC.instantiate(fromAppStoryboard: .Checkout)
                    vc.savedAddressScreenType = 0
                    self.navigationController?.pushViewController(vc, animated: true)
                })
            }
            self.navigationController?.present(vc, animated: true)
        }
        
    }
    
    
    private func UpdateAddressApi() {
        let formattedLat = String(format: "%.2f", kSharedAppDelegate.latitude)
        let formattedLong = String(format: "%.2f", kSharedAppDelegate.longitude)
               
        let param:[String:Any] = [APIKeys.lat: formattedLat,
                                  APIKeys.long: formattedLong,
                                  APIKeys.address:lblFullAddress.text ?? "",
                                  APIKeys.houseNo:txtHouseNo.text ?? "",
                                  APIKeys.buildingName:txtBuilding.text ?? "",
                                  APIKeys.landmarkName: txtLandmark.text ?? "",
                                  APIKeys.addressLabel:addressType,
                                  APIKeys.remark:self.txtEnterOther.text ?? "",
                                  APIKeys.addressId:addressId
        ]
        WebService.sharedInstance.updateAddress(dict: param) { add in
            self.addAddress  = add
            let vc = DeleteAccountPopUpVC.instantiate(fromAppStoryboard: .Home)
            vc.popUpScreenType = 1
            vc.modalTransitionStyle = .crossDissolve
            vc.modalPresentationStyle = .overFullScreen
            vc.deleteCallBack = {
                self.dismiss(animated: true,completion: {
                    let vc = SavedAddressesVC.instantiate(fromAppStoryboard: .Checkout)
                    vc.savedAddressScreenType = 2
                    self.navigationController?.pushViewController(vc, animated: true)
                })
            }
            self.navigationController?.present(vc, animated: true)
        }
        
    }
}
