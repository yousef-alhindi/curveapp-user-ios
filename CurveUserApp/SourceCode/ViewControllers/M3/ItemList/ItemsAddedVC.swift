//
//  ItemsAddedVC.swift
//  CurveUserApp
//
//  Created by fluper on 08/08/24.
//

import UIKit

class ItemsAddedVC: UIViewController {

    @IBOutlet weak var itemsTableView: UITableView!
    @IBOutlet weak var lblNoDataFound: UILabel!
    
    var allCartList: [GetAllCartListModel] = []
    var itemsList: [Item] = []
    var itemCount = 0
    var restoPackageCart:[RestroPackageCartListModel] = []
    var restroListScreenType = 0
    var adminPackageCart:[GetCartAdminPackageModel] = []
    var multiCartList:[multiCartListModel] = []
    var gymPackageCart:[GymPackageSingleCartModel] = []
    var colorCode: String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        itemsTableView.showsVerticalScrollIndicator = false
    }
    
    override func viewWillAppear(_ animated: Bool) {
        if restroListScreenType == 0{
            self.getAllCartApi()
        }else if restroListScreenType == 1{
            getRestaurantPackageCartApi()
        }else if restroListScreenType == 2{
            getAdminPackageCartApi()
        }else if restroListScreenType == 3{
           getSupplementMultiCartApi()
        }else if restroListScreenType == 4{
           getGymPackageMultiCartApi()
         }
      
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension ItemsAddedVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if restroListScreenType == 0{
            return allCartList.count
        }else if restroListScreenType == 1{
            return restoPackageCart.count
        }else if restroListScreenType == 2{
            return adminPackageCart.count
        }else if restroListScreenType == 3{
            return multiCartList.count
        }else if restroListScreenType == 4{
            return gymPackageCart.count
        }
       return 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if restroListScreenType == 0{
            let obj = allCartList[indexPath.row]
           // let item = itemsList[indexPath.row]
            let color = allCartList[indexPath.row].restaurant?.colorCode
            let cell = itemsTableView.dequeueReusableCell(withIdentifier: "ItemsAddedTableCell", for: indexPath) as! ItemsAddedTableCell
            cell.btnViewCart.backgroundColor = UIColor(hexString: color ?? "")
            print("obj.colorCode:\(color ?? "")")
            cell.btnDelete.tintImage(with: obj.colorCode ?? "")
            cell.lblPrice.text = "KD " + String.getString(obj.amount)
            self.itemCount = obj.items.count
            cell.lblItemQuantity.text = String.getString(itemCount) + " items"
            cell.lblRestroName.text = obj.restaurant?.resName
            cell.imgRestaurant.sd_setImage(with: URL(string: String.getString(obj.restaurant?.addressDetails?.resLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
            
            cell.viewCartCallBack = {
                let vc = CartVC.instantiate(fromAppStoryboard: .Home)
                vc.restroID = obj.restaurant?._id
                vc.cartId = obj.id
                vc.colorCode = color
                self.navigationController?.pushViewController(vc, animated: true)
            }
            
            cell.viewStoreCallBack = {
                let vc = DetailPageVC.instantiate(fromAppStoryboard: .Home)
                vc.restroID = obj.restaurant?._id
                vc.colorCode = color
                self.navigationController?.pushViewController(vc, animated: true)
            }
            
            cell.deleteCartCallBack = {
                self.deleteCartByRestaurantApi(restroId: obj.restaurant?._id ?? "", cartId: obj.id ?? "")
            }
            return cell
        }else if restroListScreenType == 1{
            let obj = restoPackageCart[indexPath.row]
            let cell = itemsTableView.dequeueReusableCell(withIdentifier: "ItemsAddedTableCell", for: indexPath) as! ItemsAddedTableCell
            cell.btnViewCart.backgroundColor = UIColor(hexString: colorCode ?? "")
            cell.btnDelete.tintImage(with: colorCode ?? "")
            cell.lblRestroName.text = obj.restaurant?.resName
            cell.lblPrice.text = "KD " + String.getString(obj.amount)
            cell.imgRestaurant.sd_setImage(with: URL(string: String.getString(obj.restaurant?.addressDetails?.resLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
            cell.lblItemQuantity.text = obj.packageName
            cell.deleteCartCallBack = {
                self.deleteCartRestaurantPackageApi(restroId: obj.restaurant?._id ?? "", cartId: obj._id ?? "")
            }
            
            cell.viewStoreCallBack = {
                let vc = FoodPackageDetailVC.instantiate(fromAppStoryboard: .FoodPackage)
                vc.restroId = obj.restaurant?._id
                self.navigationController?.pushViewController(vc, animated: true)
            }
            cell.viewCartCallBack = {
                let vc = RestaurantCartListVC.instantiate(fromAppStoryboard: .FoodPackage)
                vc.restroID = obj.restaurant?._id
                self.navigationController?.pushViewController(vc, animated: true)
            }
            return cell
        }else if restroListScreenType == 2{
            let obj = adminPackageCart[indexPath.row]
            let cell = itemsTableView.dequeueReusableCell(withIdentifier: "ItemsAddedTableCell", for: indexPath) as! ItemsAddedTableCell
            cell.btnViewCart.backgroundColor = UIColor(hexString: colorCode ?? "")
            cell.btnDelete.tintImage(with: colorCode ?? "")
            cell.lblRestroName.text = obj.adminPackage?.name
            cell.lblPrice.text = "KD " + String.getString(obj.totalAmount)
            cell.imgRestaurant.sd_setImage(with: URL(string: String.getString(obj.adminPackage?.image)), placeholderImage: nil, options: .highPriority, completed: nil)
            cell.lblItemQuantity.text = String.getString(obj.totalRestaurants) + " restaurants"
            cell.deleteCartCallBack = {
                self.deleteCartAdminPackageApi(packageID: obj.adminPackage?._id ?? "", cartId: obj._id ?? "")
            }
            
            cell.viewStoreCallBack = {
                let vc = RestaurantsVC.instantiate(fromAppStoryboard: .FoodPackage)
                vc.packageId = obj.adminPackage?._id ?? ""
                self.navigationController?.pushViewController(vc, animated: true)
            }
            cell.viewCartCallBack = {
                let vc = AdminPackageCartListVC.instantiate(fromAppStoryboard: .FoodPackage)
                vc.packageId = obj.adminPackage?._id
                self.navigationController?.pushViewController(vc, animated: true)
            }
            return cell
        }else if restroListScreenType == 3{
            let obj = multiCartList[indexPath.row]
            let cell = itemsTableView.dequeueReusableCell(withIdentifier: "ItemsAddedTableCell", for: indexPath) as! ItemsAddedTableCell
            cell.btnViewCart.backgroundColor = UIColor(hexString: colorCode ?? "")
            cell.btnDelete.tintImage(with: colorCode ?? "")
            cell.lblRestroName.text = obj.supplementSeller?.name
            cell.lblPrice.text = "KD " + String.getString(obj.amount)
            cell.imgRestaurant.sd_setImage(with: URL(string: String.getString(obj.supplementSeller?.addressDetails?.supLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
            cell.lblItemQuantity.text = String.getString(obj.quantity) + " items"
            cell.deleteCartCallBack = {
                self.deleteSupplementCartApi(supSellerId: obj.supplementSeller?._id ?? "", cartId: obj._id ?? "")
            }
            
            cell.viewStoreCallBack = {
                let vc = SupplementDetailVC.instantiate(fromAppStoryboard: .Supplement)
                vc.supplementSellerId = obj.supplementSeller?._id ?? ""
                self.navigationController?.pushViewController(vc, animated: true)
            }
            cell.viewCartCallBack = {
                let vc = SupplementsCartVC.instantiate(fromAppStoryboard: .Supplement)
                vc.cartId = obj._id ?? ""
                self.navigationController?.pushViewController(vc, animated: true)
            }
            return cell
        }else if restroListScreenType == 4{
            let obj = gymPackageCart[indexPath.row]
            let cell = itemsTableView.dequeueReusableCell(withIdentifier: "ItemsAddedTableCell", for: indexPath) as! ItemsAddedTableCell
            cell.btnViewCart.backgroundColor = UIColor(hexString: colorCode ?? "")
            cell.btnDelete.tintImage(with: colorCode ?? "")
            cell.lblRestroName.text = obj.gymId?.name
            cell.lblPrice.text = "KD " + String.getString(obj.amount)
            cell.imgRestaurant.sd_setImage(with: URL(string: String.getString(obj.gymId?.addressDetails?.gymLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
            cell.lblItemQuantity.text = obj.packageId?.name
            cell.deleteCartCallBack = {
                self.deleteGymPackageCartApi(cartId: obj._id ?? "")
            }
            
            cell.viewStoreCallBack = {
                let vc = GymDetailVC.instantiate(fromAppStoryboard: .GymPackage)
                vc.gymId = obj.gymId?._id ?? ""
                self.navigationController?.pushViewController(vc, animated: true)
            }
            cell.viewCartCallBack = {
                let vc = GymCartVC.instantiate(fromAppStoryboard: .GymPackage)
                vc.cartId = obj._id ?? ""
                self.navigationController?.pushViewController(vc, animated: true)
            }
            return cell
        }
        return UITableViewCell()
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}

extension ItemsAddedVC{
    //MARK: get restaurant cart
    private func getAllCartApi() {
        WebService.sharedInstance.getAllCartList { list in
            self.allCartList = list
            self.itemsList = self.allCartList.compactMap { $0.items }.flatMap { $0 }
            self.itemCount = self.itemsList.count
            self.lblNoDataFound.isHidden = self.itemCount == 0 ? false : true
            self.itemsTableView.reloadData()
        }
    }
    //MARK: delete restaurant cart
    private func deleteCartByRestaurantApi(restroId:String, cartId:String) {
        WebService.sharedInstance.deleteCartByRestaurant(restaurantId: restroId, carttID: cartId) { list in
            self.getAllCartApi()
            self.itemsTableView.reloadData()
        }
    }
    //MARK: get restaurant package
    private func getRestaurantPackageCartApi() {
        WebService.sharedInstance.getRestaurantPackageCart { list in
            self.restoPackageCart = list
            self.lblNoDataFound.isHidden = self.restoPackageCart.count == 0 ? false : true
            self.itemsTableView.reloadData()
        }
    }
    //MARK: delete restaurant package
    private func deleteCartRestaurantPackageApi(restroId:String, cartId:String) {
        WebService.sharedInstance.deleteCartRestaurantPackage(restaurantId: restroId, carttID: cartId) { list in
            self.getRestaurantPackageCartApi()
            self.itemsTableView.reloadData()
        }
    }
    //MARK: get Admin Package
    private func getAdminPackageCartApi() {
        WebService.sharedInstance.getAdminPackageCart { list in
            self.adminPackageCart = list
            self.lblNoDataFound.isHidden = self.adminPackageCart.count == 0 ? false : true
            self.itemsTableView.reloadData()
        }
    }
    //MARK: delete Admin package
    private func deleteCartAdminPackageApi(packageID:String, cartId:String) {
        WebService.sharedInstance.deleteCartAdminPackage(packageID: packageID, cartID:cartId) { list in
            self.getAdminPackageCartApi()
            self.itemsTableView.reloadData()
        }
    }
    //MARK: get Supplement
    private func getSupplementMultiCartApi() {
        WebService.sharedInstance.getSupplementMultiCartList{ list in
            self.multiCartList = list
            self.lblNoDataFound.isHidden = self.multiCartList.count == 0 ? false : true
            self.itemsTableView.reloadData()
        }
    }
    //MARK: delete Supplement
    private func deleteSupplementCartApi(supSellerId:String, cartId:String) {
        WebService.sharedInstance.deleteSupplementCart(supSellerId: supSellerId, cartID: cartId) { list in
            self.getSupplementMultiCartApi()
            self.itemsTableView.reloadData()
        }
    }
    //MARK: get gym Packages
    private func getGymPackageMultiCartApi() {
        WebService.sharedInstance.getCartGymPackage{ list in
            self.gymPackageCart = list
            self.lblNoDataFound.isHidden = self.gymPackageCart.count == 0 ? false : true
            self.itemsTableView.reloadData()
        }
    }
    
    //MARK: delete gymPackage
    private func deleteGymPackageCartApi(cartId:String) {
        WebService.sharedInstance.deleteGymPackageCart(cartID: cartId) { list in
            self.getGymPackageMultiCartApi()
            self.itemsTableView.reloadData()
        }
    }
}

class ItemsAddedTableCell: UITableViewCell{
    
    @IBOutlet weak var imgRestaurant: UIImageView!
    @IBOutlet weak var lblRestroName: UILabel!
    @IBOutlet weak var lblItemQuantity: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var btnDelete: UIButton!
    @IBOutlet weak var btnViewStore: UIButton!
    @IBOutlet weak var btnViewCart: UIButton!
    
    var viewStoreCallBack:(() -> ())?
    var viewCartCallBack:(() -> ())?
    var deleteCartCallBack:(() -> ())?
    
    @IBAction func btnTapDelete(_ sender: UIButton) {
        self.deleteCartCallBack?()
    }
    
    @IBAction func btnTapViewStore(_ sender: UIButton) {
        self.viewStoreCallBack?()
    }
    
    @IBAction func btnTapViewCart(_ sender: UIButton) {
        self.viewCartCallBack?()
    }
    
}
