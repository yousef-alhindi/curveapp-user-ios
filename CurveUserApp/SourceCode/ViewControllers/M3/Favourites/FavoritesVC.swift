//
//  FavoritesVC.swift
//  CurveUserApp
//
//  Created by fluper on 09/08/24.
//

import UIKit

class FavoritesVC: UIViewController {
    
    @IBOutlet weak var favoritesTableView: UITableView!
    @IBOutlet weak var lblNoDataFound: UILabel!
    @IBOutlet weak var viewOrderBottom: UIView!
    @IBOutlet weak var viewSupplementBottom: UIView!
    @IBOutlet weak var viewGymBottom: UIView!
    @IBOutlet weak var viewFoodBottom: UIView!
    @IBOutlet weak var lblOrderFood: UILabel!
    @IBOutlet weak var lblSupplemebts: UILabel!
    @IBOutlet weak var lblGymPackage: UILabel!
    @IBOutlet weak var lblFoodPackage: UILabel!
    @IBOutlet weak var tableTrailing: NSLayoutConstraint!
    @IBOutlet weak var tableLeading: NSLayoutConstraint!
    
    var wishlistRestro = [RestaurantListModel]()
    var wishlistSupplement = [supplementSellersModel]()
    var wishlistGym = [wishlistGymModel]()
    var serviceButtonType = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUpTableView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.getFavouriteRestaurants()
    }
    
    //MARK: setUp TableView
    func setUpTableView(){
        self.favoritesTableView.delegate = self
        self.favoritesTableView.dataSource = self
        self.favoritesTableView.showsVerticalScrollIndicator = false
        favoritesTableView.register(UINib(nibName: FavoritesTableCell.identifier, bundle: nil), forCellReuseIdentifier: FavoritesTableCell.identifier)
        favoritesTableView.register(UINib(nibName: AllSellersTableCell.identifier, bundle: nil), forCellReuseIdentifier: AllSellersTableCell.identifier)
        self.viewOrderBottom.isHidden = false
        self.viewSupplementBottom.isHidden = true
        self.viewGymBottom.isHidden = true
        self.viewFoodBottom.isHidden = true
        self.lblOrderFood.textColor = UIColor(hexString: "#333333")
        self.lblSupplemebts.textColor = UIColor(hexString: "9D9D9D")
        self.lblGymPackage.textColor = UIColor(hexString: "9D9D9D")
        self.lblFoodPackage.textColor = UIColor(hexString: "9D9D9D")
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSelectServiceType(_ sender: UIButton) {
        switch sender.tag {
        case 0:
            self.viewOrderBottom.isHidden = false
            self.viewSupplementBottom.isHidden = true
            self.viewGymBottom.isHidden = true
            self.viewFoodBottom.isHidden = true
            self.lblOrderFood.textColor = UIColor(hexString: "#333333")
            self.lblSupplemebts.textColor = UIColor(hexString: "9D9D9D")
            self.lblGymPackage.textColor = UIColor(hexString: "9D9D9D")
            self.lblFoodPackage.textColor = UIColor(hexString: "9D9D9D")
            self.serviceButtonType = 0
            self.getFavouriteRestaurants()
            self.tableLeading.constant = 0
            self.tableTrailing.constant = 0
        case 1:
            self.viewSupplementBottom.isHidden = false
            self.viewOrderBottom.isHidden = true
            self.viewGymBottom.isHidden = true
            self.viewFoodBottom.isHidden = true
            self.lblSupplemebts.textColor = UIColor(hexString: "#333333")
            self.lblOrderFood.textColor = UIColor(hexString: "9D9D9D")
            self.lblGymPackage.textColor = UIColor(hexString: "9D9D9D")
            self.lblFoodPackage.textColor = UIColor(hexString: "9D9D9D")
            self.serviceButtonType = 1
            self.getFavouriteSupplement()
            self.tableLeading.constant = 20
            self.tableTrailing.constant = 20
        case 2:
            self.viewOrderBottom.isHidden = true
            self.viewSupplementBottom.isHidden = true
            self.viewGymBottom.isHidden = false
            self.viewFoodBottom.isHidden = true
            self.lblOrderFood.textColor = UIColor(hexString: "9D9D9D")
            self.lblSupplemebts.textColor = UIColor(hexString: "9D9D9D")
            self.lblGymPackage.textColor = UIColor(hexString: "#333333")
            self.lblFoodPackage.textColor = UIColor(hexString: "9D9D9D")
            self.getFavouriteGym(lat: kSharedAppDelegate.latitude, long: kSharedAppDelegate.longitude)
            self.tableLeading.constant = 20
            self.tableTrailing.constant = 20
            self.serviceButtonType = 2
        case 3:
            self.viewOrderBottom.isHidden = true
            self.viewSupplementBottom.isHidden = true
            self.viewGymBottom.isHidden = true
            self.viewFoodBottom.isHidden = false
            self.lblOrderFood.textColor = UIColor(hexString: "9D9D9D")
            self.lblSupplemebts.textColor = UIColor(hexString: "9D9D9D")
            self.lblGymPackage.textColor = UIColor(hexString: "9D9D9D")
            self.lblFoodPackage.textColor = UIColor(hexString: "#333333")
            self.serviceButtonType = 3
        default:
            break
        }
        
    }
}
extension FavoritesVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if serviceButtonType == 0{
            return wishlistRestro.count
        }else if serviceButtonType == 1{
            return wishlistSupplement.count
        }else if serviceButtonType == 2{
            return wishlistGym.count
        }
        return 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if serviceButtonType == 0{
            let obj = wishlistRestro[indexPath.row]
            let cell = favoritesTableView.dequeueReusableCell(withIdentifier: "FavoritesTableCell", for: indexPath) as! FavoritesTableCell
            cell.btnViewMenu.isHidden = true
            cell.lblRestroName.text = obj.resName
            cell.lblDistance.text = String.getString(obj.distanceInKm)
            cell.imgRestaurant.sd_setImage(with: URL(string: String.getString(obj.addressDetails?.resLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
            if Global.shared.user?.mobileNumber != nil{
                if obj.isWishlist == true{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_active"), for: .normal)
                }else{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_inactive"), for: .normal)
                }
            }else{
                cell.btnFavourite.isHidden = true
            }
            
            cell.addFavCallBack = {
                self.addRemoveFavouriteRestaurants(restaurantID: obj._id ?? "")        }
            return cell
        }else if serviceButtonType == 1{
            let obj = wishlistSupplement[indexPath.row]
            let cell = favoritesTableView.dequeueReusableCell(withIdentifier: "AllSellersTableCell", for: indexPath) as! AllSellersTableCell
            cell.viewDeliveryFee.isHidden = false
            cell.lblName.text = obj.name
            cell.lblDistance.text = String.getString(obj.distanceInKm) + " km"
            cell.imgSupplement.sd_setImage(with: URL(string: String.getString(obj.addressDetails?.supLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
            cell.lblDeliveryFee.text = "KD " + String.getString(obj.deliveryAmount)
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
        }else if serviceButtonType == 2{
            let obj = wishlistGym[indexPath.row]
            let cell = favoritesTableView.dequeueReusableCell(withIdentifier: "AllSellersTableCell", for: indexPath) as! AllSellersTableCell
            cell.viewDeliveryFee.isHidden = true
            cell.lblName.text = obj.gymId?.name
            cell.lblDistance.text = String.getString(obj.distanceInKm) + " km"
            cell.imgSupplement.sd_setImage(with: URL(string: String.getString(obj.gymId?.addressDetails?.gymLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
            cell.lblDeliveryFee.text = "KD " + String.getString(obj.gymId?.deliveryAmount)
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
                self.addRemoveFavouriteGym(gymId: obj.gymId?._id ?? "")
            }
            return cell
        }
        return UITableViewCell()
    }
    
}

//MARK: Api Integration
extension FavoritesVC{
    private func getFavouriteRestaurants() {
        WebService.sharedInstance.getWishlistRestaurant { list in
            self.wishlistRestro = list
            self.favoritesTableView.reloadData()
            self.lblNoDataFound.isHidden = self.wishlistRestro.count > 0
            self.lblNoDataFound.text = "No Restaurant Found!".localiz()
        }
    }
    
    private func addRemoveFavouriteRestaurants(restaurantID:String) {
        WebService.sharedInstance.favouriteAddRemove(restroID: restaurantID) { list in
            self.getFavouriteRestaurants()
            self.favoritesTableView.reloadData()
            print(list)
        }
    }
    
    private func getFavouriteSupplement() {
        WebService.sharedInstance.getSupplementFavouriteList(lat: kSharedAppDelegate.latitude, long: kSharedAppDelegate.longitude) { list in
            self.wishlistSupplement = list
            self.favoritesTableView.reloadData()
            self.lblNoDataFound.isHidden = self.wishlistSupplement.count > 0
            self.lblNoDataFound.text = "No Supplement Seller Found!".localiz()
        }
    }
    
    private func addRemoveFavouriteSupplement(supSellerId:String, userId:String) {
        WebService.sharedInstance.supplementFavouriteAddRemove(supSellerId: supSellerId, userId: userId){ list in
            self.getFavouriteSupplement()
        }
    }
    
    private func getFavouriteGym(lat:Double, long:Double) {
        WebService.sharedInstance.getGymFavouriteList(lat: lat, long: long) { list in
            self.wishlistGym = list
            self.favoritesTableView.reloadData()
            self.lblNoDataFound.isHidden = self.wishlistGym.count > 0
            self.lblNoDataFound.text = "No Gym Found!".localiz()
        }
    }
    
    private func addRemoveFavouriteGym(gymId:String) {
        WebService.sharedInstance.gymFavouriteAddRemove(gymId: gymId){ list in
            self.getFavouriteGym(lat: kSharedAppDelegate.latitude, long: kSharedAppDelegate.longitude)
        }
    }
}
