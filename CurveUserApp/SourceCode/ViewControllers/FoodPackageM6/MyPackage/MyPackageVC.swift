//
//  MyPackageVC.swift
//  CurveUserApp
//
//  Created by fluper on 15/11/24.
//

import UIKit

class MyPackageVC: UIViewController {
    
    @IBOutlet weak var lblFoodPackage: UILabel!
    @IBOutlet weak var lblGymPackage: UILabel!
    @IBOutlet weak var viewFoodBottom: UIView!
    @IBOutlet weak var viewGymBottom: UIView!
    @IBOutlet weak var btnActive: CustomButton!
    @IBOutlet weak var btnPast: CustomButton!
    @IBOutlet weak var viewActive: UIView!{
        didSet{
            self.viewActive.layer.cornerRadius = 3
            self.viewActive.layer.maskedCorners = [.layerMinXMinYCorner, .layerMinXMaxYCorner]
        }
    }
    @IBOutlet weak var viewPast: UIView!{
        didSet{
            viewPast.layer.cornerRadius = 3
            self.viewPast.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMaxYCorner]
        }
    }
    @IBOutlet weak var tblPackage: UITableView!
    @IBOutlet weak var lblNoDataFound: UILabel!
    @IBOutlet weak var tblVerticalSpace: NSLayoutConstraint!
    
    var tableType = 0
    var arrOrderList:[FoodPackageOrderListModel] = []
    var renewOrderData:RenewFoodPackageModel?
    var arrGymSubscriptionsList:[getSubscriptionsModel] = []
    var upgradeGym:upgradeGymModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUpTableView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        
        if Global.shared.user?.mobileNumber == nil{
                kSharedSceneDelegate.navigateToLoginVc()
                return
        }
        if kSharedAppDelegate.myPackageType == 0{
            self.viewFoodBottom.isHidden = false
            self.viewGymBottom.isHidden = true
            self.lblFoodPackage.textColor = UIColor(hexString: "#333333")
            self.lblGymPackage.textColor = UIColor(hexString: "#9D9D9D")
            self.tblVerticalSpace.constant = 81
            if tableType == 0{
                self.getActiveOrderListApi(UserID: Global.shared.user?.Id ?? "")
            }else if tableType == 1{
                getpastOrderListApi(UserID: Global.shared.user?.Id ?? "")
            }
        }else if kSharedAppDelegate.myPackageType == 1{
            self.viewFoodBottom.isHidden = true
            self.viewGymBottom.isHidden = false
            self.lblGymPackage.textColor = UIColor(hexString: "#333333")
            self.lblFoodPackage.textColor = UIColor(hexString: "#9D9D9D")
            self.tblVerticalSpace.constant = 10
            self.getGymSubscriptionsApi()
        }
    }
    
    //MARK: setUp tableView
    func setUpTableView(){
        self.tblPackage.showsVerticalScrollIndicator = false
        tblPackage.register(UINib(nibName: FoodPackageActiveTableCell.identifier, bundle: nil), forCellReuseIdentifier: FoodPackageActiveTableCell.identifier)
        self.viewFoodBottom.isHidden = false
        self.viewGymBottom.isHidden = true
        self.lblFoodPackage.textColor = UIColor(hexString: "#333333")
        self.lblGymPackage.textColor = UIColor(hexString: "#9D9D9D")
        tblPackage.register(UINib(nibName: MyGymPackageTableCell.identifier, bundle: nil), forCellReuseIdentifier: MyGymPackageTableCell.identifier)
    }
    
    @IBAction func btnTapPackageType(_ sender: UIButton) {
        switch sender.tag {
        case 0:
            self.viewFoodBottom.isHidden = false
            self.viewGymBottom.isHidden = true
            self.lblFoodPackage.textColor = UIColor(hexString: "#333333")
            self.lblGymPackage.textColor = UIColor(hexString: "#9D9D9D")
            self.tblVerticalSpace.constant = 81
            kSharedAppDelegate.myPackageType = 0
            if tableType == 0{
                self.getActiveOrderListApi(UserID: Global.shared.user?.Id ?? "")
            }else if tableType == 1{
                getpastOrderListApi(UserID: Global.shared.user?.Id ?? "")
            }
        case 1:
            self.viewFoodBottom.isHidden = true
            self.viewGymBottom.isHidden = false
            self.lblGymPackage.textColor = UIColor(hexString: "#333333")
            self.lblFoodPackage.textColor = UIColor(hexString: "#9D9D9D")
            kSharedAppDelegate.myPackageType = 1
            self.tblVerticalSpace.constant = 10
            self.getGymSubscriptionsApi()
        default:
            break
        }
    }
    
    @IBAction func btnTapOrderType(_ sender: UIButton) {
        switch sender.tag {
        case 0:
            self.btnActive.backgroundColor = .white
            self.btnPast.backgroundColor = UIColor(hexString: "#EEEEEE")
            self.btnActive.setTitleColor(UIColor(hexString: "#33BD8C"), for: .normal)
            self.btnPast.setTitleColor(UIColor(hexString: "#9D9D9D"), for: .normal)
            tableType = 0
            tblPackage.reloadData()
            self.getActiveOrderListApi(UserID: Global.shared.user?.Id ?? "")
        case 1:
            self.btnPast.backgroundColor = .white
            self.btnActive.backgroundColor = UIColor(hexString: "#EEEEEE")
            self.btnPast.setTitleColor(UIColor(hexString: "#33BD8C"), for: .normal)
            self.btnActive.setTitleColor(UIColor(hexString: "#9D9D9D"), for: .normal)
            tableType = 1
            tblPackage.reloadData()
            getpastOrderListApi(UserID: Global.shared.user?.Id ?? "")
        default:
            break
        }
    }
}

extension MyPackageVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if kSharedAppDelegate.myPackageType == 0{
            if tableType == 0{
                return arrOrderList.count
            }else if tableType == 1{
                return arrOrderList.count
            }
        }else if kSharedAppDelegate.myPackageType == 1{
           return arrGymSubscriptionsList.count
        }
        return 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if kSharedAppDelegate.myPackageType == 0{
            let obj = arrOrderList[indexPath.row]
            let cell = tblPackage.dequeueReusableCell(withIdentifier: "FoodPackageActiveTableCell", for: indexPath) as! FoodPackageActiveTableCell
            if tableType == 0{
                if obj.category == "restaurantPackage"{
                    cell.btnRateOrder.isHidden = true
                    cell.btnRenew.isHidden = true
                    cell.viewStatus.backgroundColor = UIColor(hexString: "#EEEEEE")
                    cell.dateStackView.isHidden = false
                    cell.viewStatus.isHidden = false
                    cell.btnViewOrder.setTitle("View Order".localiz(), for: .normal)
                    cell.widthViewDetailBtn.constant = 105
                    cell.lblRestroName.text = obj.restaurentCartId?.restId?.resName
                    cell.lblPrice.text = "KD " + String.getString(obj.totalAmount)
                    cell.lblPlan.text = obj.restaurentCartId?.packageId?.name
                    cell.lblStatus.text = String.getString(obj.daysLeft)
                    cell.lblStatus.textColor = UIColor(hexString: "#EA4335")
                    if obj.suspended == true{
                        cell.lblPackageSuspend.isHidden = false
                        cell.verticalSpaceDottedLine.constant = 10
                    }else{
                        cell.lblPackageSuspend.isHidden = true
                        cell.verticalSpaceDottedLine.constant = -20
                    }
                    cell.lblMigrate.isHidden = !(obj.isMigrate ?? false)

                    if obj.restaurentCartId?.duration == 1{
                        cell.lblPackageType.text = "Weekly".localiz()
                    }else if obj.restaurentCartId?.duration == 2{
                        cell.lblPackageType.text = "Monthly".localiz()
                    }
                    
                    if let timestamp = obj.startDate {
                        // Ensure timestamp is valid and in milliseconds
                        let date = Date(timeIntervalSince1970: TimeInterval(timestamp) / 1000) // Convert to seconds
                        let dateFormatter = DateFormatter()
                        dateFormatter.dateFormat = "dd MMM, yyyy" // Desired format
                        dateFormatter.locale = Locale(identifier: "en_US_POSIX") // Use a consistent locale for formatting
                        let formattedDate = dateFormatter.string(from: date)
                        cell.lblStartDate.text = formattedDate
                    }
                    
                    cell.viewOrderCallBack = {
                        let vc = ViewOrderDetailVC.instantiate(fromAppStoryboard: .FoodPackage)
                        vc.ViewOrderScreenType = 0
                        vc.orderId = obj._id
                        vc.restroId = obj.restaurentCartId?.restId?._id
                        self.navigationController?.pushViewController(vc, animated: true)
                    }
                }else if obj.category == "adminPackage"{
                    cell.viewOrderCallBack = {
                        let vc = AdminPackageRestroVC.instantiate(fromAppStoryboard: .FoodPackage)
                        vc.orderId = obj._id
                        self.navigationController?.pushViewController(vc, animated: true)
                    }
                    cell.btnRateOrder.isHidden = true
                    cell.btnRenew.isHidden = true
                    cell.viewStatus.backgroundColor = UIColor(hexString: "#EEEEEE")
                    cell.dateStackView.isHidden = false
                    cell.viewStatus.isHidden = true
                    cell.btnViewOrder.setTitle("View Restaurants".localiz(), for: .normal)
                    cell.widthViewDetailBtn.constant = 130
                    cell.lblPrice.text = "KD " + String.getString(obj.totalAmount)
                    cell.lblRestroName.text = String.getString(obj.restaurants?.count) + " Restaurants".localiz()
                    cell.lblPlan.text = obj.cartId?.packageId?.name
                    cell.lblMigrate.isHidden = true
                    if obj.suspended == true{
                        cell.lblPackageSuspend.isHidden = false
                        cell.verticalSpaceDottedLine.constant = 10
                    }else{
                        cell.lblPackageSuspend.isHidden = true
                        cell.verticalSpaceDottedLine.constant = -20
                    }
                    if obj.cartId?.packageId?.duration == 1{
                        cell.lblPackageType.text = "Weekly".localiz()
                    }else if obj.cartId?.packageId?.duration == 2{
                        cell.lblPackageType.text = "Monthly".localiz()
                    }
                    if let timestamp = obj.restaurants?.first?.startDate {
                        // Ensure timestamp is valid and in milliseconds
                        let date = Date(timeIntervalSince1970: TimeInterval(timestamp) / 1000) // Convert to seconds
                        let dateFormatter = DateFormatter()
                        dateFormatter.dateFormat = "dd MMM, yyyy" // Desired format
                        dateFormatter.locale = Locale(identifier: "en_US_POSIX") // Use a consistent locale for formatting
                        let formattedDate = dateFormatter.string(from: date)
                        cell.lblStartDate.text = formattedDate
                    }
                }
            }else if tableType == 1{
                if obj.category == "restaurantPackage"{
                    cell.btnRateOrder.isHidden = false
                    cell.btnRenew.isHidden = false
                    cell.viewStatus.backgroundColor = UIColor(hexString: "#E7FFE5")
                    cell.lblStatus.text = "Completed".localiz()
                    cell.lblStatus.textColor = UIColor(hexString: "#0C8D02")
                    cell.dateStackView.isHidden = true
                    cell.viewStatus.isHidden = false
                    cell.btnViewOrder.setTitle("View Order".localiz(), for: .normal)
                    cell.widthViewDetailBtn.constant = 105
                    cell.lblRestroName.text = obj.restaurentCartId?.restId?.resName
                    cell.lblPrice.text = "KD " + String.getString(obj.totalAmount)
                    cell.lblPlan.text = obj.restaurentCartId?.packageId?.name
                    if obj.isMigrate == true{
                        cell.lblMigrate.isHidden = false
                    }else{
                        cell.lblMigrate.isHidden = true
                    }
                    cell.btnRateOrder.setTitle(obj.rating == nil ? "Rate Order".localiz() : "View Rating".localiz(), for: .normal)
                    cell.lblPackageType.text = (obj.cartId?.packageId?.duration == 1) ? "Weekly".localiz() : "Monthly".localiz()

                    cell.viewOrderCallBack = {
                        let vc = ViewOrderDetailVC.instantiate(fromAppStoryboard: .FoodPackage)
                        vc.ViewOrderScreenType = 1
                        vc.orderId = obj._id
                        vc.restroId = obj.restaurentCartId?.restId?._id
                        self.navigationController?.pushViewController(vc, animated: true)
                    }
                    
                    cell.rateCallBack = {
                        if cell.btnRateOrder.titleLabel!.text == "Rate Order"{
                            let vc = RestaurantRatingVC.instantiate(fromAppStoryboard: .FoodPackage)
                            vc.orderId = obj._id
                            vc.restId = obj.restaurentCartId?.restId?._id
                            vc.restroRatingScreenType = 0
                            self.navigationController?.pushViewController(vc, animated: true)
                        }else{
                            let vc = RestaurantRatingVC.instantiate(fromAppStoryboard: .FoodPackage)
                            vc.restroRatingScreenType = 1
                            vc.ratingDataArr = obj.rating ?? []
                            self.navigationController?.pushViewController(vc, animated: true)
                        }
                    }
                    cell.renewCallBack = {
                        self.renewOrderApi(orderId: obj._id ?? "")
                        let vc = RestaurantCartListVC.instantiate(fromAppStoryboard: .FoodPackage)
                        vc.restroID = obj.restaurentCartId?.restId?._id
                        self.navigationController?.pushViewController(vc, animated: true)
                    }
                }else if obj.category == "adminPackage"{
                    cell.btnRateOrder.isHidden = false
                    cell.btnRenew.isHidden = false
                    cell.viewStatus.backgroundColor = UIColor(hexString: "#E7FFE5")
                    cell.lblStatus.text = "Completed".localiz()
                    cell.lblStatus.textColor = UIColor(hexString: "#0C8D02")
                    cell.dateStackView.isHidden = true
                    cell.viewStatus.isHidden = false
                    cell.btnViewOrder.setTitle("View Restaurants".localiz(), for: .normal)
                    cell.widthViewDetailBtn.constant = 130
                    cell.lblPrice.text = "KD " + String.getString(obj.totalAmount)
                    cell.lblRestroName.text = String.getString(obj.restaurants?.count) + " Restaurants".localiz()
                    cell.lblPlan.text = obj.cartId?.packageId?.name
                    cell.lblMigrate.isHidden = true
                    cell.btnRateOrder.setTitle(obj.rating == nil ? "Rate Order".localiz() : "View Rating".localiz(), for: .normal)
                    cell.lblPackageType.text = (obj.cartId?.packageId?.duration == 1) ? "Weekly".localiz() : "Monthly".localiz()

                    cell.viewOrderCallBack = {
                        let vc = AdminPackageRestroVC.instantiate(fromAppStoryboard: .FoodPackage)
                        vc.orderId = obj._id
                        self.navigationController?.pushViewController(vc, animated: true)
                    }
                    
                    cell.rateCallBack = {
                        if cell.btnRateOrder.titleLabel!.text == "Rate Order"{
                            let vc = RateAdminRestroVC.instantiate(fromAppStoryboard: .FoodPackage)
                            vc.restaurant = obj.restaurants ?? []
                            vc.orderId = obj._id
                            vc.adminRestroRatingScreenType = 0
                            self.navigationController?.pushViewController(vc, animated: true)
                        }else{
                            let vc = RateAdminRestroVC.instantiate(fromAppStoryboard: .FoodPackage)
                            vc.adminRestroRatingScreenType = 1
                            vc.restaurant = obj.restaurants ?? []
                            vc.ratingDataArr = obj.rating ?? []
                            self.navigationController?.pushViewController(vc, animated: true)
                        }
                    }
                    
                    cell.renewCallBack = {
                        self.renewOrderApi(orderId: obj._id ?? "")
                        let vc = AdminPackageCartListVC.instantiate(fromAppStoryboard: .FoodPackage)
                        vc.packageId = obj.cartId?.packageId?._id
                        self.navigationController?.pushViewController(vc, animated: true)
                    }
                }
            }
            return cell
        }else if kSharedAppDelegate.myPackageType == 1{
            let obj = arrGymSubscriptionsList[indexPath.row]
            let cell = tblPackage.dequeueReusableCell(withIdentifier: "MyGymPackageTableCell", for: indexPath) as! MyGymPackageTableCell
            cell.lblGymName.text = obj.gymId?.name
            cell.lblPackageName.text = obj.gymCartId?.packageId?.name
            cell.lblPrice.text = "KD " + String.getString(obj.amountPaid)
            cell.lblDescription.text = obj.gymCartId?.packageId?.description
            cell.lblTermsCondition.text = obj.gymCartId?.packageId?.termAndCond
            cell.lblDuration.text = String.getString(obj.gymCartId?.duration) + " Month".localiz()
            if obj.gymId?.reviews?.count == 0{
                cell.viewRating.isHidden = true
                cell.btnRate.isHidden = false
            }else{
                cell.btnRate.isHidden = true
                cell.viewRating.isHidden = false
                cell.viewRating.rating = obj.gymId?.reviews?.first?.star ?? 0
            }
           
            if let timestamp = obj.startDate {
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "dd MMM, yyyy"
                dateFormatter.locale = Locale(identifier: "en_US_POSIX")
                cell.lblStartDate.text = dateFormatter.string(from: Date(timeIntervalSince1970: TimeInterval(timestamp) / 1000))
            }

            if let timestamp = obj.endDate {
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "dd MMM, yyyy"
                dateFormatter.locale = Locale(identifier: "en_US_POSIX")
                cell.lblEndDate.text = dateFormatter.string(from: Date(timeIntervalSince1970: TimeInterval(timestamp) / 1000))
            }
            
            if let timestamp = obj.createdAt {
                let date = Date(timeIntervalSince1970: TimeInterval(timestamp) / 1000.0)
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "dd MMM yyyy | h:mm a"
                cell.lblDateTime.text = dateFormatter.string(from: date)
            }
            if let timestamp = obj.endDate {
                let endDate = Date(timeIntervalSince1970: TimeInterval(timestamp) / 1000) // Convert to Date
                let currentDate = Date()

                if endDate > currentDate {
                    cell.lblExpired.isHidden = true
                    cell.viewBottom.isHidden = true
                    cell.verticalSpaceName.constant = -40
                    cell.bottomSpaceTC.constant = -60
                } else {
                    cell.lblExpired.isHidden = false
                    cell.viewBottom.isHidden = false
                    cell.verticalSpaceName.constant = 12
                    cell.bottomSpaceTC.constant = 10
                }
            }
            
            cell.rateCallBack = {
                let vc = RateGymPackageVC.instantiate(fromAppStoryboard: .GymPackage)
                vc.subscriptionId = obj._id
                self.navigationController?.pushViewController(vc, animated: true)
            }
            cell.upgradeCallBack = {
                self.upgradeGymSubscriptionsApi(subscriptionId: obj._id ?? "")
            }

            return cell
        }
        return UITableViewCell()
    }
}

//MARK: API Integration
extension MyPackageVC{
    private func getActiveOrderListApi(UserID: String) {
        WebService.sharedInstance.getFoodPackageActiveOrderList(userId: UserID){ list in
            self.arrOrderList = list
            self.tblPackage.reloadData()
            self.lblNoDataFound.isHidden = list.count != 0 ? true : false
        }
    }
    
    private func getpastOrderListApi(UserID: String) {
        WebService.sharedInstance.getFoodPackagePastOrderList(userId: UserID){ list in
            self.arrOrderList = list
            self.tblPackage.reloadData()
            self.lblNoDataFound.isHidden = list.count != 0 ? true : false
        }
    }
    
    private func renewOrderApi(orderId:String) {
        let param:[String:Any] = [APIKeys.orderId:orderId ]
        WebService.sharedInstance.RenewFoodPackage(dict: param) { add in
            self.renewOrderData  = add
        }
    }
    
    private func getGymSubscriptionsApi() {
        WebService.sharedInstance.getGymSubscriptions{ list in
            self.arrGymSubscriptionsList = list.reversed()
            self.tblPackage.reloadData()
            self.lblNoDataFound.isHidden = list.count != 0 ? true : false
        }
    }
    
    private func upgradeGymSubscriptionsApi(subscriptionId:String) {
        WebService.sharedInstance.upgradeGymPackage(subscriptionId: subscriptionId){ data in
            self.upgradeGym = data
            let vc = GymCartVC.instantiate(fromAppStoryboard: .GymPackage)
            vc.cartId = data._id
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}
