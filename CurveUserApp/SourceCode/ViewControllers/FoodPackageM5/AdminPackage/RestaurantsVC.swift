//
//  RestaurantsVC.swift
//  CurveUserApp
//
//  Created by fluper on 14/10/24.
//

import UIKit

class RestaurantsVC: UIViewController {

    @IBOutlet weak var tblRestaurants: UITableView!
    @IBOutlet weak var lblNoDataFound: UILabel!
    @IBOutlet weak var lblUptoCount: UILabel!
    @IBOutlet weak var lblAmount: UILabel!
    @IBOutlet weak var viewAmount: CustomView!
    @IBOutlet weak var tableViewBottom: NSLayoutConstraint!
    
    var arrAllRestro: [RestaurantListModel] = []
    var packageId = ""
    var upToValue:Int?
    var addToCartAdminPackage: AdminPackageAddToCartModel?
    var selectedIndexes: Set<IndexPath> = []
    var singleCartData: GetSingleCartAdminPackageModel?
    var selectedRestroId:[String] = []
    var restroId:[String] = []
    var offerId:String?
    var selectedCount:[String]?
    var currentDay:String?
   
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUpTableView()
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE" // Full name of the day (e.g., Monday, Tuesday)
        currentDay = dateFormatter.string(from: Date())
        viewAmount.isHidden = true
    }
    
    override func viewWillAppear(_ animated: Bool) {
        getAdminPackageRestroApi(long: kSharedAppDelegate.longitude, lat: kSharedAppDelegate.latitude, packageID: packageId, offerId: offerId ?? "")
        self.lblUptoCount.text = "Select upto " + String.getString(upToValue) + " items"
        if Global.shared.user?.mobileNumber != nil{
            self.getSingleCartAdminPackageApi(packageID: packageId)
        }
    }
    
    //MARK: setUp TableView
    func setUpTableView(){
        self.tblRestaurants.delegate = self
        self.tblRestaurants.dataSource = self
        self.tblRestaurants.showsVerticalScrollIndicator = false
        tblRestaurants.register(UINib(nibName: FavoritesTableCell.identifier, bundle: nil), forCellReuseIdentifier: FavoritesTableCell.identifier)
    }

    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapContinue(_ sender: UIButton) {
        let vc = AdminPackageCartListVC.instantiate(fromAppStoryboard: .FoodPackage)
        vc.packageId = packageId
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
}
extension RestaurantsVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return arrAllRestro.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let obj = arrAllRestro[indexPath.row]
        let cell = tblRestaurants.dequeueReusableCell(withIdentifier: "FavoritesTableCell", for: indexPath) as! FavoritesTableCell
        cell.btnViewMenu.isHidden = false
        cell.lblRestroName.text = obj.resName
        cell.imgRestaurant.sd_setImage(with: URL(string: String.getString(obj.addressDetails?.resLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
        cell.lblDistance.text = String.getString(obj.distanceInKm) + " kms"
        cell.addFavCallBack = {
            self.addRemoveFavouriteRestaurants(restaurantID: obj._id ?? "")
        }
        
        if Global.shared.user?.mobileNumber != nil {
            cell.btnFavourite.setImage(UIImage(named: obj.isWishlist ?? false ? "faavourite_active" : "faavourite_inactive"), for: .normal)
        }else{
            cell.viewFav.isHidden = true
        }
        
        cell.viewMenuCallBack = {
            let vc = AdminPackageDetailVC.instantiate(fromAppStoryboard: .FoodPackage)
            vc.restroName = obj.resName ?? ""
            vc.restroImage = obj.addressDetails?.resLogo ?? ""
            vc.restroDistance = obj.distanceInKm
            vc.restroAddress = obj.addressDetails?.address ?? ""
            vc.restroID = obj._id ?? ""
            vc.isWishlist = obj.isWishlist
            vc.packageId = self.packageId
            self.navigationController?.pushViewController(vc, animated: true)
        }

        if selectedRestroId.contains(obj._id ?? "") {
            cell.viewMain.borderColor = UIColor(hexString: "#33BD8C")
            cell.viewMain.borderWidth = 1.0
        } else {
            cell.viewMain.borderColor = .clear
            cell.viewMain.borderWidth = 0.0
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard let maxSelections = upToValue else { return }
        let obj = arrAllRestro[indexPath.row]
        guard let restroID = obj._id else { return }

        // Toggle selection based on the current state
        if selectedRestroId.contains(restroID) {
            // Deselect
            selectedIndexes.remove(indexPath)
            selectedRestroId.removeAll(where: { $0 == restroID })
            if Global.shared.user?.mobileNumber != nil{
                if obj.active == true && obj.documents?.workingDays?.contains(self.currentDay ?? "") == true{
                    addToCartAdminPackageApi(packageId: packageId, restId: restroID, addType: false)
                }else{
                    showSimpleAlert(msg: "Restaurant is not accepting order today")
                }
            }else{
                CommonUtils.showToast(message: "Please Login!".localiz())
                let vc = LoginVC.instantiate(fromAppStoryboard: .Main)
                vc.modalTransitionStyle = .crossDissolve
                vc.modalPresentationStyle = .overFullScreen
                vc.isGuest = true
                vc.isGuestCallBack = {
                    let vc = OtpVerificationVC.instantiate(fromAppStoryboard: .Main)
                    vc.otpScreenType = 0
                    vc.modalPresentationStyle = .overFullScreen
                    vc.modalTransitionStyle = .crossDissolve
                    vc.isGuestComing = true
                    vc.isGuestCallBack = { getProfileStatus in
                        if getProfileStatus == true{
                            self.dismiss(animated: true)
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1){
                                self.getSingleCartAdminPackageApi(packageID: self.packageId)
                            }
                        }else{
                            let vc = CompleteProfileViewController.instantiate(fromAppStoryboard: .Main)
                            vc.isGuest = true
                            vc.completeBackCallBack = {
                                let vc = LoginVC.instantiate(fromAppStoryboard: .Main)
                                self.navigationController?.pushViewController(vc, animated: false)
                            }
                            self.navigationController?.pushViewController(vc, animated: true)
                        }
                    }
                    vc.backCallBack = {
                        let vc = LoginVC.instantiate(fromAppStoryboard: .Main)
                        vc.isGuest = true
                        vc.modalTransitionStyle = .crossDissolve
                        vc.modalPresentationStyle = .overFullScreen
                        vc.isGuestCallBack = {
                            let vc = OtpVerificationVC.instantiate(fromAppStoryboard: .Main)
                            vc.otpScreenType = 0
                            vc.modalPresentationStyle = .overFullScreen
                            vc.modalTransitionStyle = .crossDissolve
                            vc.isGuestComing = true
                            vc.isGuestCallBack = { getProfileStatus in
                                if getProfileStatus == true{
                                    self.dismiss(animated: true)
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1){
                                        self.getSingleCartAdminPackageApi(packageID: self.packageId)
                                    }
                                }else{
                                    let vc = CompleteProfileViewController.instantiate(fromAppStoryboard: .Main)
                                    vc.isGuest = true
                                    vc.completeBackCallBack = {
                                        let vc = LoginVC.instantiate(fromAppStoryboard: .Main)
                                        self.navigationController?.pushViewController(vc, animated: false)
                                    }
                                    self.navigationController?.pushViewController(vc, animated: true)
                                }
                            }
                            vc.backCallBack = {
                                let vc = LoginVC.instantiate(fromAppStoryboard: .Main)
                                vc.isGuest = true
                                vc.modalTransitionStyle = .crossDissolve
                                vc.modalPresentationStyle = .overFullScreen
                                self.navigationController?.present(vc, animated: false)
                            }
                            self.navigationController?.present(vc, animated: false)
                        }
                        self.navigationController?.present(vc, animated: false)
                    }
                    self.navigationController?.present(vc, animated: false)
                }
                self.navigationController?.present(vc, animated: false)
            }
        } else {
            // Select only if within the selection limit
            if selectedRestroId.count < maxSelections {
                selectedIndexes.insert(indexPath)
                selectedRestroId.append(restroID)
                if Global.shared.user?.mobileNumber != nil{
                    if obj.active == true && obj.documents?.workingDays?.contains(self.currentDay ?? "") == true {
                        addToCartAdminPackageApi(packageId: packageId, restId: restroID, addType: true)
                    }else{
                        showSimpleAlert(msg: "Restaurant is not accepting order today")
                    }
               
            }else{
                CommonUtils.showToast(message: "Please Login!".localiz())
                let vc = LoginVC.instantiate(fromAppStoryboard: .Main)
                vc.modalTransitionStyle = .crossDissolve
                vc.modalPresentationStyle = .overFullScreen
                vc.isGuest = true
                vc.isGuestCallBack = {
                    let vc = OtpVerificationVC.instantiate(fromAppStoryboard: .Main)
                    vc.otpScreenType = 0
                    vc.modalPresentationStyle = .overFullScreen
                    vc.modalTransitionStyle = .crossDissolve
                    vc.isGuestComing = true
                    vc.isGuestCallBack = { getProfileStatus in
                        if getProfileStatus == true{
                            self.dismiss(animated: true)
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1){
                                self.getSingleCartAdminPackageApi(packageID: self.packageId)
                            }
                        }else{
                            let vc = CompleteProfileViewController.instantiate(fromAppStoryboard: .Main)
                            vc.isGuest = true
                            vc.completeBackCallBack = {
                                let vc = LoginVC.instantiate(fromAppStoryboard: .Main)
                                self.navigationController?.pushViewController(vc, animated: false)
                            }
                            self.navigationController?.pushViewController(vc, animated: true)
                        }
                    }
                    vc.backCallBack = {
                        let vc = LoginVC.instantiate(fromAppStoryboard: .Main)
                        vc.isGuest = true
                        vc.modalTransitionStyle = .crossDissolve
                        vc.modalPresentationStyle = .overFullScreen
                        vc.isGuestCallBack = {
                            let vc = OtpVerificationVC.instantiate(fromAppStoryboard: .Main)
                            vc.otpScreenType = 0
                            vc.modalPresentationStyle = .overFullScreen
                            vc.modalTransitionStyle = .crossDissolve
                            vc.isGuestComing = true
                            vc.isGuestCallBack = { getProfileStatus in
                                if getProfileStatus == true{
                                    self.dismiss(animated: true)
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1){
                                        self.getSingleCartAdminPackageApi(packageID: self.packageId)
                                    }
                                }else{
                                    let vc = CompleteProfileViewController.instantiate(fromAppStoryboard: .Main)
                                    vc.isGuest = true
                                    vc.completeBackCallBack = {
                                        let vc = LoginVC.instantiate(fromAppStoryboard: .Main)
                                        self.navigationController?.pushViewController(vc, animated: false)
                                    }
                                    self.navigationController?.pushViewController(vc, animated: true)
                                }
                            }
                            vc.backCallBack = {
                                let vc = LoginVC.instantiate(fromAppStoryboard: .Main)
                                vc.isGuest = true
                                vc.modalTransitionStyle = .crossDissolve
                                vc.modalPresentationStyle = .overFullScreen
                                self.navigationController?.present(vc, animated: false)
                            }
                            self.navigationController?.present(vc, animated: false)
                        }
                        self.navigationController?.present(vc, animated: false)
                    }
                    self.navigationController?.present(vc, animated: false)
                }
                self.navigationController?.present(vc, animated: false)
            }
            } else {
                print("Maximum selection limit reached")
                showAlert(msg: "Maximum selection limit reached".localiz())
            }
        }
        tableView.reloadData()
    }
}

//MARK: Api Integration
extension RestaurantsVC{
    private func getAdminPackageRestroApi(long:Double, lat:Double, packageID:String, offerId:String) {
        WebService.sharedInstance.getRestaurantsByAdminPackage(long: long, lat: lat, packageID: packageID, offerId: offerId){ list in
            self.arrAllRestro = list
            self.tblRestaurants.reloadData()
            self.restroId = list.compactMap { restaurant in
                restaurant._id
            }
        }
    }
    
    private func addRemoveFavouriteRestaurants(restaurantID:String) {
        WebService.sharedInstance.favouriteAddRemove(restroID: restaurantID) { list in
            self.getAdminPackageRestroApi(long: kSharedAppDelegate.longitude, lat: kSharedAppDelegate.latitude, packageID: self.packageId, offerId: self.offerId ?? "")
        }
    }
    
    private func addToCartAdminPackageApi(packageId:String, restId:String, addType:Bool) {
        let param:[String:Any] = ["packageId": packageId,
                                  "restId": restId,
                                  "add":addType]
        WebService.sharedInstance.addToCartAdminPackage(dict: param) { add in
            self.addToCartAdminPackage  = add
            if Global.shared.user?.mobileNumber != nil{
                self.getSingleCartAdminPackageApi(packageID: packageId)
            }
        }
    }
    
    private func getSingleCartAdminPackageApi(packageID: String) {
        WebService.sharedInstance.getSingleCartAdminPackage(packageID: packageID) { list in
            self.singleCartData = list
            
            // Update selectedRestroId based on API response
            self.selectedRestroId = list?.restaurants?.compactMap { $0._id?._id } ?? []
            self.tblRestaurants.reloadData()
            
            if list?.restaurants?.count == nil {
                self.viewAmount.isHidden = true
                self.tableViewBottom.constant = 30
            } else {
                self.viewAmount.isHidden = false
                self.tableViewBottom.constant = 100
                self.lblAmount.text = "KD " + String.getString(list?.totalAmount)
            }
        }
    }

}
