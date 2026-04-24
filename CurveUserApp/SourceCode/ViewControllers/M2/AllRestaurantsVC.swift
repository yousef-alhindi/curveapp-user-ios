//
//  AllRestaurantsVC.swift
//  CurveUserApp
//
//  Created by fluper on 02/05/24.
//

import UIKit

class AllRestaurantsVC: UIViewController, UITextFieldDelegate {
    //MARK: outlets
    @IBOutlet weak var tblAllRestaurants: UITableView!
    @IBOutlet weak var txtSearch: UITextField!
    @IBOutlet weak var btnCancel: UIButton!
    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var lblNoDataFound: UILabel!
    @IBOutlet weak var lblTopTitle: UILabel!
    
    //MARK: variables
    var allRestrorant: [RestaurantListModel] = []
    var categoryId: String?
    var offerId: String?
    var restroList:AllCategoryRestaurantModel?
    var supplementSellerList:AllSupplementCategoryDataModel?
    var searchTimer: Timer?
    var screenType = 0
    var allSupplementSellerList:[supplementSellersModel] = []
    var gymList:AllGymCategoryDataModel?
    var allGymList:[gymDataModel] = []
    
    //MARK: life Cycle
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUpTableView()
        setupSearchTextField()
        btnCancel.isHidden = true
    }
    
    override func viewWillAppear(_ animated: Bool) {
        if screenType == 0{
            self.getRestroByCategoryApi(categoryID: categoryId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: "")
        }else if screenType == 1{
            self.allRestoApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, search: "")
        }else if screenType == 2{
            self.getRestroByBannerOfferApi(offerID: offerId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: "")
        }else if screenType == 3{
            self.getDeliveryTakeawayRes(deliveryType: 1, longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, search: "")
        }else if screenType == 4{
            self.getPackageRestroByCategoryApi(categoryID: categoryId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: "")
        }else if screenType == 5{
            self.getRestroByBannerOfferApi(offerID: offerId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: "")
        }else if screenType == 6{
            self.getSupplementSellerByCategoryApi(categoryID: categoryId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: "")
        }else if screenType == 7{
            self.getAllSupplementSellersApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "")
        }else if screenType == 8{
            self.getAllSupplementSellersByOfferApi(offerID: offerId ?? "", longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "")
        }else if screenType == 9{
            self.getGymByCategoryApi(categoryID: categoryId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: "")
        }else if screenType == 10{
            self.getAllGymListByOfferApi(offerID: offerId ?? "", longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "")
        }
    }
    //MARK: search function
    private func setupSearchTextField() {
        txtSearch.delegate = self
        txtSearch.addTarget(self, action: #selector(textFieldDidEditingChanged(_:)), for: .editingChanged)
    }
    
    @objc func textFieldDidEditingChanged(_ textField: UITextField) {
        btnCancel.isHidden = textField.text?.isEmpty ?? true
        if searchTimer != nil {
            searchTimer?.invalidate()
            searchTimer = nil
        }
        searchTimer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(searchForKeyword(_:)), userInfo: textField.text!, repeats: false)
    }
    
    @objc func searchForKeyword(_ timer: Timer) {
        if let keyword = timer.userInfo as? String {
            if !keyword.isEmpty {
                if screenType == 0{
                    self.getRestroByCategoryApi(categoryID: categoryId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: keyword)
                }else if screenType == 1{
                    self.allRestoApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, search: keyword)
                }else if screenType == 2{
                    self.getRestroByBannerOfferApi(offerID: offerId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: keyword)
                }else if screenType == 3{
                    self.getDeliveryTakeawayRes(deliveryType: 1, longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, search: keyword)
                }else if screenType == 4{
                    self.getPackageRestroByCategoryApi(categoryID: categoryId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: keyword)
                }else if screenType == 5{
                    self.getRestroByBannerOfferApi(offerID: offerId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: keyword)
                }else if screenType == 6{
                    self.getSupplementSellerByCategoryApi(categoryID: categoryId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: keyword)
                }else if screenType == 7{
                    self.getAllSupplementSellersApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: keyword)
                }else if screenType == 8{
                    self.getAllSupplementSellersByOfferApi(offerID: offerId ?? "", longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: keyword)
                }else if screenType == 9{
                    self.getGymByCategoryApi(categoryID: categoryId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: keyword)
                }else if screenType == 10{
                    self.getAllGymListByOfferApi(offerID: offerId ?? "", longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: keyword)
                }
            }else {
                if screenType == 0{
                    restroList?.restaurants?.removeAll()
                    self.getRestroByCategoryApi(categoryID: categoryId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: "")
                }else if screenType == 1{
                    allRestrorant.removeAll()
                    self.allRestoApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, search: "")
                }else if screenType == 2{
                    allRestrorant.removeAll()
                    self.getRestroByBannerOfferApi(offerID: offerId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: "")
                }else if screenType == 3{
                    allRestrorant.removeAll()
                    self.getDeliveryTakeawayRes(deliveryType: 1, longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, search: "")
                }else if screenType == 4{
                    allRestrorant.removeAll()
                    self.getPackageRestroByCategoryApi(categoryID: categoryId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: "")
                }else if screenType == 5{
                    allRestrorant.removeAll()
                    self.getRestroByBannerOfferApi(offerID: offerId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: "")
                }else if screenType == 6{
                    supplementSellerList?.supplementSellers?.removeAll()
                    self.getSupplementSellerByCategoryApi(categoryID: categoryId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: "")
                }else if screenType == 7{
                    allSupplementSellerList.removeAll()
                    self.getAllSupplementSellersApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "")
                }else if screenType == 8{
                    allSupplementSellerList.removeAll()
                    self.getAllSupplementSellersByOfferApi(offerID: offerId ?? "", longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "")
                }else if screenType == 9{
                    gymList?.gyms?.removeAll()
                    self.getGymByCategoryApi(categoryID: categoryId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: "")
                }else if screenType == 10{
                    allGymList.removeAll()
                    self.getAllGymListByOfferApi(offerID: offerId ?? "", longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "")
                }
                self.tblAllRestaurants.reloadData()
            }
        }
    }
    
    //MARK: setUp TableView
    func setUpTableView(){
        self.tblAllRestaurants.delegate = self
        self.tblAllRestaurants.dataSource = self
        self.tblAllRestaurants.showsVerticalScrollIndicator = false
        tblAllRestaurants.register(UINib(nibName: AllRestaurantTableCell.identifier, bundle: nil), forCellReuseIdentifier: AllRestaurantTableCell.identifier)
        tblAllRestaurants.register(UINib(nibName: AllSellersTableCell.identifier, bundle: nil), forCellReuseIdentifier: AllSellersTableCell.identifier)
    }
    //MARK: Actions
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapCancelSearch(_ sender: UIButton) {
        self.txtSearch.text = ""
        if screenType == 0{
            restroList?.restaurants?.removeAll()
            self.getRestroByCategoryApi(categoryID: categoryId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: "")
        }else if screenType == 1{
            allRestrorant.removeAll()
            self.allRestoApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, search: "")
        }else if screenType == 2 || screenType == 5{
            allRestrorant.removeAll()
            self.getRestroByBannerOfferApi(offerID: offerId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: "")
        }else if screenType == 3{
            allRestrorant.removeAll()
            self.getDeliveryTakeawayRes(deliveryType: 1, longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, search: "")
        }else if screenType == 4{
            allRestrorant.removeAll()
            self.getPackageRestroByCategoryApi(categoryID: categoryId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: "")
        }else if screenType == 6{
            supplementSellerList?.supplementSellers?.removeAll()
            self.getSupplementSellerByCategoryApi(categoryID: categoryId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: "")
        }else if screenType == 7{
            allSupplementSellerList.removeAll()
            self.getAllSupplementSellersApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "")
        }else if screenType == 8{
            allSupplementSellerList.removeAll()
            self.getAllSupplementSellersByOfferApi(offerID: offerId ?? "", longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "")
        }else if screenType == 9{
            gymList?.gyms?.removeAll()
            self.getGymByCategoryApi(categoryID: categoryId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: "")
        }else if screenType == 10{
            allGymList.removeAll()
            self.getAllGymListByOfferApi(offerID: offerId ?? "", longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "")
        }
        self.tblAllRestaurants.reloadData()

        btnCancel.isHidden = true
    }
    
    @IBAction func btnTapFilter(_ sender: UIButton) {
        
    }
    
}
//MARK: tableView Extension
extension AllRestaurantsVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if screenType == 0{
            return restroList?.restaurants?.count ?? 0
        }else if screenType == 1{
            return allRestrorant.count
        }else if screenType == 2 || screenType == 5{
            return allRestrorant.count
        }else if screenType == 3{
            return allRestrorant.count
        }else if screenType == 4{
            return restroList?.restaurants?.count ?? 0
        }else if screenType == 6{
            return supplementSellerList?.supplementSellers?.count ?? 0
        }else if screenType == 7 || screenType == 8{
            return allSupplementSellerList.count
        }else if screenType == 9{
            return gymList?.gyms?.count ?? 0
        }else if screenType == 10{
            return allGymList.count
        }
        return 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if screenType == 0 || screenType == 4{
            let obj = restroList?.restaurants?[indexPath.row]
            let cell = tableView.dequeueReusableCell(withIdentifier: "AllRestaurantTableCell", for: indexPath) as! AllRestaurantTableCell
            cell.lblRestaurantName.text = obj?.resName
            cell.imgRestaurant.sd_setImage(with: URL(string: String.getString(obj?.addressDetails?.resLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
            cell.lblDelivery.text = "KD " + String.getString(obj?.deliveryAmount)
            cell.restroCateList = obj?.resCategory
            let distance = obj?.distanceInKm ?? 0.0
            let formattedAmount = String(format: "%.2f", distance)
            cell.lblDistance.text = String.getString(distance) + " kms"
            cell.favouriteCallBack = {
                self.addRemoveFavouriteRestaurants(restaurantID: obj?._id ?? "")
            }
            if Global.shared.user?.mobileNumber != nil{
                if obj?.isWishlist == true{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_active"), for: .normal)
                }else{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_inactive"), for: .normal)
                }
            }else{
                cell.viewFav.isHidden = true
            }
            cell.CuisineCollectionView.reloadData()
            return cell
        }else if screenType == 1{
            let obj = allRestrorant[indexPath.row]
            let cell = tableView.dequeueReusableCell(withIdentifier: "AllRestaurantTableCell", for: indexPath) as! AllRestaurantTableCell
            cell.lblRestaurantName.text = obj.resName
            cell.imgRestaurant.sd_setImage(with: URL(string: String.getString(obj.addressDetails?.resLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
            cell.lblDelivery.text = "KD " + String.getString(obj.deliveryAmount)
            cell.restroCateList = obj.resCategory
            let distance = obj.distanceInKm ?? 0.0
            _ = String(format: "%.2f", distance)
            cell.lblDistance.text = String.getString(distance) + " kms"
            cell.favouriteCallBack = {
                self.addRemoveFavouriteRestaurants(restaurantID: obj._id ?? "")
            }
            if Global.shared.user?.mobileNumber != nil{
                if obj.isWishlist == true{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_active"), for: .normal)
                }else{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_inactive"), for: .normal)
                }
            }else{
                cell.viewFav.isHidden = true
            }
            cell.CuisineCollectionView.reloadData()
            return cell
        }else if screenType == 2 || screenType == 5{
            let obj = allRestrorant[indexPath.row]
            let cell = tableView.dequeueReusableCell(withIdentifier: "AllRestaurantTableCell", for: indexPath) as! AllRestaurantTableCell
            cell.lblRestaurantName.text = obj.resName
            cell.imgRestaurant.sd_setImage(with: URL(string: String.getString(obj.addressDetails?.resLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
            cell.lblDelivery.text = "KD " + String.getString(obj.deliveryAmount)
            cell.restroCateList = obj.resCategory
            let distance = obj.distanceInKm ?? 0.0
            _ = String(format: "%.2f", distance)
            cell.lblDistance.text = String.getString(distance) + " kms"
            cell.favouriteCallBack = {
                self.addRemoveFavouriteRestaurants(restaurantID: obj._id ?? "")
            }
            if Global.shared.user?.mobileNumber != nil{
                if obj.isWishlist == true{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_active"), for: .normal)
                }else{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_inactive"), for: .normal)
                }
            }else{
                cell.viewFav.isHidden = true
            }
            cell.CuisineCollectionView.reloadData()
            return cell
        }else if screenType == 3{
            let obj = allRestrorant[indexPath.row]
            let cell = tableView.dequeueReusableCell(withIdentifier: "AllRestaurantTableCell", for: indexPath) as! AllRestaurantTableCell
            cell.lblRestaurantName.text = obj.resName
            cell.imgRestaurant.sd_setImage(with: URL(string: String.getString(obj.addressDetails?.resLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
            cell.lblDelivery.text = "KD " + String.getString(obj.deliveryAmount)
            cell.restroCateList = obj.resCategory
            let distance = obj.distanceInKm ?? 0.0
            _ = String(format: "%.2f", distance)
            cell.lblDistance.text = String.getString(distance) + " kms"
            cell.favouriteCallBack = {
                self.addRemoveFavouriteRestaurants(restaurantID: obj._id ?? "")
            }
            if Global.shared.user?.mobileNumber != nil{
                if obj.isWishlist == true{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_active"), for: .normal)
                }else{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_inactive"), for: .normal)
                }
            }else{
                cell.viewFav.isHidden = true
            }
            cell.CuisineCollectionView.reloadData()
            return cell
        }else if screenType == 6{
            let obj = supplementSellerList?.supplementSellers?[indexPath.row]
            let cell = tableView.dequeueReusableCell(withIdentifier: "AllSellersTableCell", for: indexPath) as! AllSellersTableCell
            cell.lblName.text = obj?.name
            cell.imgSupplement.sd_setImage(with: URL(string: String.getString(obj?.addressDetails?.supLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
            cell.lblDeliveryFee.text = "KD " + String.getString(obj?.deliveryAmount)
            let distance = obj?.distanceInKm ?? 0.0
            _ = String(format: "%.2f", distance)
            cell.lblDistance.text = String.getString(distance) + " kms"
            if Global.shared.user?.mobileNumber != nil{
                if obj?.isWishlist == true{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_active"), for: .normal)
                }else{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_inactive"), for: .normal)
                }
            }else{
                cell.btnFavourite.isHidden = true
            }
            cell.favCallBack = {
                self.addRemoveFavouriteSupplement(supSellerId: obj?._id ?? "", userId: Global.shared.user?.Id ?? "")
            }
            return cell
        }else if screenType == 7 || screenType == 8{
            let obj = allSupplementSellerList[indexPath.row]
            let cell = tableView.dequeueReusableCell(withIdentifier: "AllSellersTableCell", for: indexPath) as! AllSellersTableCell
            cell.viewDeliveryFee.isHidden = false
            cell.lblName.text = obj.name
            cell.imgSupplement.sd_setImage(with: URL(string: String.getString(obj.addressDetails?.supLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
            cell.lblDeliveryFee.text = "KD " + String.getString(obj.deliveryAmount)
            let distance = obj.distanceInKm ?? 0.0
            _ = String(format: "%.2f", distance)
            cell.lblDistance.text = String.getString(distance) + " kms"
            if Global.shared.user?.mobileNumber != nil{
                if obj.isWishlist == true{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_active"), for: .normal)
                }else{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_inactive"), for: .normal)
                }
            }else{
                cell.btnFavourite.isHidden = true
            }
            cell.favCallBack = {
                self.addRemoveFavouriteSupplement(supSellerId: obj._id ?? "", userId: Global.shared.user?.Id ?? "")
            }
            return cell
        }else if screenType == 9{
            let obj = gymList?.gyms?[indexPath.row]
            let cell = tableView.dequeueReusableCell(withIdentifier: "AllSellersTableCell", for: indexPath) as! AllSellersTableCell
            cell.viewDeliveryFee.isHidden = true
            cell.lblName.text = obj?.name
            cell.imgSupplement.sd_setImage(with: URL(string: String.getString(obj?.addressDetails?.gymLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
            cell.lblDeliveryFee.text = "KD " + String.getString(obj?.deliveryAmount)
            let distance = obj?.distanceInKm ?? 0.0
            _ = String(format: "%.2f", distance)
            cell.lblDistance.text = String.getString(distance) + " kms"
            if Global.shared.user?.mobileNumber != nil{
                if obj?.isWishlist == true{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_active"), for: .normal)
                }else{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_inactive"), for: .normal)
                }
            }else{
                cell.btnFavourite.isHidden = true
            }
            cell.favCallBack = {
                self.addRemoveFavouriteGym(gymId: obj?._id ?? "")
            }
            return cell
        }else if screenType == 10{
            let obj = allGymList[indexPath.row]
            let cell = tableView.dequeueReusableCell(withIdentifier: "AllSellersTableCell", for: indexPath) as! AllSellersTableCell
            cell.viewDeliveryFee.isHidden = true
            cell.lblName.text = obj.name
            cell.imgSupplement.sd_setImage(with: URL(string: String.getString(obj.addressDetails?.gymLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
            cell.lblDeliveryFee.text = "KD " + String.getString(obj.deliveryAmount)
            let distance = obj.distanceInKm ?? 0.0
            _ = String(format: "%.2f", distance)
            cell.lblDistance.text = String.getString(distance) + " kms"
            if Global.shared.user?.mobileNumber != nil{
                if obj.isWishlist == true{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_active"), for: .normal)
                }else{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_inactive"), for: .normal)
                }
            }else{
                cell.btnFavourite.isHidden = true
            }
            cell.favCallBack = {
                self.addRemoveFavouriteGym(gymId: obj._id ?? "")
            }
            return cell
        }
        return UITableViewCell()
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if screenType == 0{
            let obj = restroList?.restaurants?[indexPath.row]
            let vc = DetailPageVC.instantiate(fromAppStoryboard: .Home)
            vc.restroID = obj?._id
            vc.distanceInKm = obj?.distanceInKm
            self.navigationController?.pushViewController(vc, animated: true)
        }else if screenType == 1{
            let obj = allRestrorant[indexPath.row]
            let vc = DetailPageVC.instantiate(fromAppStoryboard: .Home)
            vc.restroID = obj._id
            vc.distanceInKm = obj.distanceInKm
            self.navigationController?.pushViewController(vc, animated: true)
        }else if screenType == 2{
            let obj = allRestrorant[indexPath.row]
            let vc = DetailPageVC.instantiate(fromAppStoryboard: .Home)
            vc.restroID = obj._id
            vc.distanceInKm = obj.distanceInKm
            self.navigationController?.pushViewController(vc, animated: true)
        }else if screenType == 3{
            let obj = allRestrorant[indexPath.row]
            let vc = DetailPageVC.instantiate(fromAppStoryboard: .Home)
            vc.restroID = obj._id
            vc.distanceInKm = obj.distanceInKm
            self.navigationController?.pushViewController(vc, animated: true)
        }else if screenType == 4{
            let obj = restroList?.restaurants?[indexPath.row]
            let vc = FoodPackageDetailVC.instantiate(fromAppStoryboard: .FoodPackage)
            vc.restroId = obj?._id
            self.navigationController?.pushViewController(vc, animated: true)
        }else if screenType == 5{
            let obj = allRestrorant[indexPath.row]
            let vc = FoodPackageDetailVC.instantiate(fromAppStoryboard: .FoodPackage)
            vc.restroId = obj._id
            self.navigationController?.pushViewController(vc, animated: true)
        }else if screenType == 6{
            let obj = supplementSellerList?.supplementSellers?[indexPath.row]
            let vc = SupplementDetailVC.instantiate(fromAppStoryboard: .Supplement)
            vc.supplementSellerId = obj?._id ?? ""
            self.navigationController?.pushViewController(vc, animated: true)
        }else if screenType == 7 || screenType == 8{
            let obj = allSupplementSellerList[indexPath.row]
            let vc = SupplementDetailVC.instantiate(fromAppStoryboard: .Supplement)
            vc.supplementSellerId = obj._id ?? ""
            self.navigationController?.pushViewController(vc, animated: true)
        }else if screenType == 9 {
            let obj = gymList?.gyms?[indexPath.row]
            let vc = GymDetailVC.instantiate(fromAppStoryboard: .GymPackage)
            vc.gymId = obj?._id ?? ""
            print("vc.gymId:\(vc.gymId)")
            self.navigationController?.pushViewController(vc, animated: true)
        } else if screenType == 10 {
            let obj = allGymList[indexPath.row]
            let vc = GymDetailVC.instantiate(fromAppStoryboard: .GymPackage)
            vc.gymId = obj._id ?? ""
            print("vc.gymId:\(vc.gymId)")
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}

//MARK: Api Integration
extension AllRestaurantsVC{
    //MARK: Banner Offer Restaurants
    private func getRestroByBannerOfferApi(offerID:String, latitude:Double, longitude:Double, search:String) {
        WebService.sharedInstance.getRestaurantByBannerOffer(offerId: offerID, long: longitude, lat: latitude, search: search) { list in
            self.allRestrorant = list
            self.lblTitle.text = "Offer Restaurants".localiz()
            self.lblTopTitle.text = "Restaurant".localiz()
            self.tblAllRestaurants.reloadData()
            self.lblNoDataFound.isHidden = self.allRestrorant.count > 0
        }
    }
    //MARK: Food Restaurants
    private func getRestroByCategoryApi(categoryID:String, latitude:Double, longitude:Double, search:String) {
        WebService.sharedInstance.getRestaurantByCategory(CategoryId: categoryID, long: longitude, lat: latitude, search: search) { list in
            self.restroList = list
            self.lblTitle.text = list.categoryName
            self.lblTopTitle.text = "Restaurant".localiz()
            self.tblAllRestaurants.reloadData()
            self.lblNoDataFound.isHidden = self.restroList?.restaurants?.count ?? 0 > 0
        }
    }
    //MARK: Package Restaurants
    private func getPackageRestroByCategoryApi(categoryID:String, latitude:Double, longitude:Double, search:String) {
        WebService.sharedInstance.getPackageRestaurantByCategory(CategoryId: categoryID, long: longitude, lat: latitude, search: search) { list in
            self.restroList = list
            self.lblTitle.text = list.categoryName
            self.lblTopTitle.text = "Restaurant".localiz()
            self.tblAllRestaurants.reloadData()
            self.lblNoDataFound.isHidden = self.restroList?.restaurants?.count ?? 0 > 0
        }
    }
    //MARK: All Restaurants
    private func allRestoApi(longitude:Double, latitude:Double, search:String) {
        WebService.sharedInstance.allRestaurant(long:longitude, lat:latitude, search: search) { list in
            self.allRestrorant = list
            self.tblAllRestaurants.reloadData()
            self.lblNoDataFound.isHidden = self.allRestrorant.count > 0
        }
    }
    //MARK: ADD Remove Fav Restaurant
    private func addRemoveFavouriteRestaurants(restaurantID:String) {
        WebService.sharedInstance.favouriteAddRemove(restroID: restaurantID) { list in
            self.tblAllRestaurants.reloadData()
            self.allRestoApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, search: "")
            self.getPackageRestroByCategoryApi(categoryID: self.categoryId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: "")
            print(list)
        }
    }
    //MARK: DeliveryTakeAway Restaurants
    private func getDeliveryTakeawayRes(deliveryType:Int, longitude:Double, latitude:Double, search:String) {
        WebService.sharedInstance.getDeliveryTakeawayRest(deliveryType: deliveryType, long: longitude, lat: latitude, Search: search) { list in
            self.allRestrorant = list
            self.lblTitle.text = "Quick Picks for You".localiz()
            self.lblTopTitle.text = "Restaurant".localiz()
            self.tblAllRestaurants.reloadData()
            self.lblNoDataFound.isHidden = self.allRestrorant.count > 0
        }
    }
    
    //MARK: Supplement Category List
    private func getSupplementSellerByCategoryApi(categoryID:String, latitude:Double, longitude:Double, search:String) {
        WebService.sharedInstance.SupplementSellerCategoryList(categoryId: categoryID, long: longitude, lat: latitude, Search: search) { list in
            self.supplementSellerList = list
            self.lblTitle.text = list.categoryName
            self.lblTopTitle.text = "Supplement".localiz()
            self.tblAllRestaurants.reloadData()
            self.lblNoDataFound.isHidden = self.supplementSellerList?.supplementSellers?.count ?? 0 > 0
        }
    }
    //MARK: Supplement All Seller List
    private func getAllSupplementSellersApi(longitude:Double, latitude:Double, Search:String) {
        WebService.sharedInstance.getAllSupplementSellersList(long:longitude, lat: latitude, Search: Search) { list in
            self.allSupplementSellerList = list
            self.lblTitle.text = "All Sellers".localiz()
            self.lblTopTitle.text = "Supplement".localiz()
            self.lblNoDataFound.isHidden = self.allSupplementSellerList.count > 0
            self.lblNoDataFound.text = "No Supplement Seller Found!".localiz()
            self.tblAllRestaurants.reloadData()
        }
    }
    //MARK: Add Remove fav Supplement All Seller
    private func addRemoveFavouriteSupplement(supSellerId:String, userId:String) {
        WebService.sharedInstance.supplementFavouriteAddRemove(supSellerId: supSellerId, userId: userId){ list in
            if self.screenType == 6{
                self.getSupplementSellerByCategoryApi(categoryID: self.categoryId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: "")
            }else if self.screenType == 7{
                self.getAllSupplementSellersApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "")
            }
        }
    }
    
    //MARK: Supplement All Seller List
    private func getAllSupplementSellersByOfferApi(offerID:String, longitude:Double, latitude:Double, Search:String) {
        WebService.sharedInstance.getAllSupplementSellersByOffer(offerId: offerID, long:longitude, lat: latitude, Search: Search) { list in
            self.allSupplementSellerList = list
            self.lblTitle.text = "All Sellers".localiz()
            self.lblTopTitle.text = "Supplement".localiz()
            self.lblNoDataFound.isHidden = self.allSupplementSellerList.count > 0
            self.lblNoDataFound.text = "No Supplement Seller Found!".localiz()
            self.tblAllRestaurants.reloadData()
        }
    }
    
    //MARK: Gym Category List//
    private func getGymByCategoryApi(categoryID:String, latitude:Double, longitude:Double, search:String) {
        WebService.sharedInstance.getGymListByCategory(categoryId: categoryID, long: longitude, lat: latitude, Search: search) { list in
            self.gymList = list
            self.lblTitle.text = list.categoryName
            self.lblTopTitle.text = "Gyms".localiz()
            self.tblAllRestaurants.reloadData()
            self.lblNoDataFound.isHidden = self.gymList?.gyms?.count ?? 0 > 0
            self.lblNoDataFound.text = "No Gym Found!".localiz()
        }
    }
    
    private func addRemoveFavouriteGym(gymId:String) {
        WebService.sharedInstance.gymFavouriteAddRemove(gymId: gymId){ list in
            if self.screenType == 10{
                self.getAllGymListByOfferApi(offerID: self.offerId ?? "", longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "")
            }else{
                self.getGymByCategoryApi(categoryID: self.categoryId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: "")
            }
        }
    }
    
    //MARK: All Gym List By Banner Offer
    private func getAllGymListByOfferApi(offerID:String, longitude:Double, latitude:Double, Search:String) {
        WebService.sharedInstance.getAllGymListByOffer(offerId: offerID, long:longitude, lat: latitude, Search: Search) { list in
            self.allGymList = list
            self.lblTitle.text = "Offer Gyms".localiz()
            self.lblTopTitle.text = "Gyms".localiz()
            self.lblNoDataFound.isHidden = self.allGymList.count > 0
            self.lblNoDataFound.text = "No Gym Found!".localiz()
            self.tblAllRestaurants.reloadData()
        }
    }
}

