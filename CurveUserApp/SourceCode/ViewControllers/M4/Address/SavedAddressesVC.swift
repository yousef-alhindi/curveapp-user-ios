//
//  SavedAddressesVC.swift
//  CurveUserApp
//
//  Created by shweta singh on 15/09/24.
//

import UIKit

class SavedAddressesVC: UIViewController {
    
    @IBOutlet weak var tblSavedAddresses: UITableView!
    @IBOutlet weak var lblNodataFound: UILabel!
    
    var savedAddressScreenType = 0
    var getAddressCallBack:((String, String, String, [Double], Int, String)->())?
    
    var addressList: [AddressDataModel]?
    var addressId = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tblSavedAddresses.showsVerticalScrollIndicator = false
    }
    override func viewWillAppear(_ animated: Bool) {
        self.getAddressApi()
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        if savedAddressScreenType == 0 {
            kSharedSceneDelegate.navigateToHomeVcSelecterIndex(selectedIndex: 4)
        }else if savedAddressScreenType == 1{
             self.navigationController?.popViewController(animated: true)
        }else if savedAddressScreenType == 2{
            threeControllerBack()
        }
    }
    
    @IBAction func btnTapAddNewAdd(_ sender: UIButton) {
        let vc = LocationVC.instantiate(fromAppStoryboard: .Home)
        vc.locationScreenType = 1
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

extension SavedAddressesVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return addressList?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let obj = addressList?[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "AddressTableCell", for: indexPath) as! AddressTableCell
        cell.lblAddress.text =  String.getString(obj?.houseNo) + String.getString(obj?.buildingName) + " " + String.getString(obj?.landmarkName) + (obj?.address ?? "")
        if obj?.addressLabel == 1{
            cell.lblTitle.text = "Home".localiz()
        }else if obj?.addressLabel == 2{
            cell.lblTitle.text = "Work".localiz()
        }else if obj?.addressLabel == 3{
            cell.lblTitle.text = obj?.remark
        }
        cell.editCallBack = {
            let vc = NewAddressVC.instantiate(fromAppStoryboard: .Checkout)
            vc.delegate = .updateAddress
            vc.houseNum = obj?.houseNo ?? ""
            vc.landmark = obj?.landmarkName ?? ""
            vc.fullAddress = obj?.address ?? ""
            vc.buildingBlockNo = obj?.buildingName ?? ""
            vc.addressTitle = obj?.addressLabel ?? 0
            vc.addressId = obj?._id ?? ""
            vc.otherAddressName = obj?.remark ?? ""
            self.navigationController?.pushViewController(vc, animated: true)
        }
        cell.deleteCallBack = {
            self.addressId = obj?._id ?? ""
            let vc = CancelPopupVC.instantiate(fromAppStoryboard: .Checkout)
            vc.modalTransitionStyle = .crossDissolve
            vc.modalPresentationStyle = .overFullScreen
            vc.cancelScreen = 1
            vc.yesCallBack = {
                self.deleteAddressApi()
            }
            self.navigationController?.present(vc, animated: true)
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if savedAddressScreenType == 1 {
            let obj = addressList?[indexPath.row]
            self.getAddressCallBack?(obj?.address ?? "", obj?.landmarkName ?? "", obj?._id ?? "", obj?.location?.coordinates ?? [], obj?.addressLabel ?? 0, obj?.remark ?? "")
            self.navigationController?.popViewController(animated: true)
        }
    }
}

//MARK: Api Integration
extension SavedAddressesVC{
    private func getAddressApi() {
        WebService.sharedInstance.getAddressList { list in
            self.addressList = list
            if list.count == 0{
                self.lblNodataFound.isHidden = false
            }else{
                self.lblNodataFound.isHidden = true
            }
            self.tblSavedAddresses.reloadData()
        }
    }
    
    private func deleteAddressApi() {
        let param:[String:Any] = [APIKeys.addressId:addressId]
        WebService.sharedInstance.deleteAddress(dict: param) { list in
            self.getAddressApi()
        }
    }
}

class AddressTableCell: UITableViewCell{
    
    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var lblAddress: UILabel!
    
    var editCallBack:(()->())?
    var deleteCallBack:(()->())?
    
    @IBAction func btnTapEdit(_ sender: UIButton) {
        self.editCallBack?()
    }
    
    @IBAction func btnTapDelete(_ sender: UIButton) {
        self.deleteCallBack?()
    }
}
