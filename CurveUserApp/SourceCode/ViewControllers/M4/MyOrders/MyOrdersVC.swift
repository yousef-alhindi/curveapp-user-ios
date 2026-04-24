//
//  MyOrdersVC.swift
//  CurveUserApp
//
//  Created by fluper on 16/09/24.
//

import UIKit
import GoogleMaps
import CoreLocation
import GooglePlaces

class MyOrdersVC: UIViewController {
    
    @IBOutlet var btnOrderType: [UIButton]!
    @IBOutlet weak var viewFoodOrderBottom: UIView!
    @IBOutlet weak var viewSupplementBottom: UIView!
    @IBOutlet weak var viewGroceryBottom: UIView!
    @IBOutlet weak var tblMyOrders: UITableView!
    @IBOutlet weak var lblNoDataFound: UILabel!
    @IBOutlet weak var lblSupplement: UILabel!
    @IBOutlet weak var lblFood: UILabel!
    @IBOutlet weak var lblGrocery: UILabel!
    
    var myOrderList:[GetOrderModel]?
    var userId = Global.shared.user?.Id
    var cancelReason = ""
    private var refreshControl = UIRefreshControl()
    var filterType = "all"
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUpTableView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.setUpUI()
        if kSharedAppDelegate.myOrderType == 0{
            Global.shared.user?.mobileNumber == nil ? kSharedSceneDelegate.navigateToLoginVc() : self.getOrderListApi(UserID: userId ?? "", filterBy: "all")
        }else if kSharedAppDelegate.myOrderType == 1{
            Global.shared.user?.mobileNumber == nil ? kSharedSceneDelegate.navigateToLoginVc() : self.getSupplementOrderListApi(filterBy: "all")
        }
    }
    
    func setUpUI(){
        if kSharedAppDelegate.myOrderType == 0{
            self.viewFoodOrderBottom.isHidden = false
            self.viewSupplementBottom.isHidden = true
            self.viewGroceryBottom.isHidden = true
            self.lblFood.textColor = UIColor(hexString: "#333333")
            self.lblGrocery.textColor = .lightGray
            self.lblSupplement.textColor = .lightGray
        }else if kSharedAppDelegate.myOrderType == 1{
            self.viewFoodOrderBottom.isHidden = true
            self.viewSupplementBottom.isHidden = false
            self.viewGroceryBottom.isHidden = true
            self.lblSupplement.textColor = UIColor(hexString: "#333333")
            self.lblGrocery.textColor = .lightGray
            self.lblFood.textColor = .lightGray
        }
    }
    
    //MARK: setUp tableView
    func setUpTableView(){
        self.tblMyOrders.showsVerticalScrollIndicator = false
        tblMyOrders.register(UINib(nibName: OngoingOrderTableCell.identifier, bundle: nil), forCellReuseIdentifier: OngoingOrderTableCell.identifier)
        tblMyOrders.register(UINib(nibName: PastOrdersTableCell.identifier, bundle: nil), forCellReuseIdentifier: PastOrdersTableCell.identifier)
        // Set up refresh control
        refreshControl.addTarget(self, action: #selector(refreshOrderList), for: .valueChanged)
        tblMyOrders.refreshControl = refreshControl
    }
    
    @objc private func refreshOrderList() {
        if kSharedAppDelegate.myOrderType == 0{
            self.getOrderListApi(UserID: userId ?? "", filterBy: "all")
        }else if kSharedAppDelegate.myOrderType == 1{
            self.getSupplementOrderListApi(filterBy: "all")
        }
        
    }
    
    @IBAction func btnTapFilter(_ sender: UIButton) {
        let vc = OrderFilterVC.instantiate(fromAppStoryboard: .Checkout)
        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve
        vc.orderFilterCallBack = { filterType in
            self.filterType = filterType
            if kSharedAppDelegate.myOrderType == 0{
                self.getOrderListApi(UserID: self.userId ?? "", filterBy: filterType)
            }else if kSharedAppDelegate.myOrderType == 1{
                self.getSupplementOrderListApi(filterBy: filterType)
            }
        }
//        vc.filterType = filterType
//        vc.supplementfilterType = filterType
        self.navigationController?.present(vc, animated: true)
    }
    
    @IBAction func btnTapOrderType(_ sender: UIButton) {
        switch sender.tag {
        case 0:
            self.viewFoodOrderBottom.isHidden = false
            self.viewSupplementBottom.isHidden = true
            self.viewGroceryBottom.isHidden = true
            self.getOrderListApi(UserID: self.userId ?? "", filterBy: filterType)
            self.lblFood.textColor = UIColor(hexString: "#333333")
            self.lblGrocery.textColor = .lightGray
            self.lblSupplement.textColor = .lightGray
            kSharedAppDelegate.myOrderType = 0
        case 1:
            self.viewFoodOrderBottom.isHidden = true
            self.viewSupplementBottom.isHidden = false
            self.viewGroceryBottom.isHidden = true
            self.lblSupplement.textColor = UIColor(hexString: "#333333")
            self.lblGrocery.textColor = .lightGray
            self.lblFood.textColor = .lightGray
            self.getSupplementOrderListApi(filterBy: "all")
            kSharedAppDelegate.myOrderType = 1
        case 2:
            self.viewFoodOrderBottom.isHidden = true
            self.viewSupplementBottom.isHidden = true
            self.viewGroceryBottom.isHidden = false
            self.lblGrocery.textColor = UIColor(hexString: "#333333")
            self.lblFood.textColor = .lightGray
            self.lblSupplement.textColor = .lightGray
        default:
            break
        }
    }
}

/*11)  status = {
 PENDING: 1,
 PREPARING: 2,
 ONTHEWAY: 3,
 DELIVERED: 4,
 CANCEL:5,
 };*/
extension MyOrdersVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return myOrderList?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let obj = myOrderList?[indexPath.row]
        if obj?.status == 1 || obj?.status == 2 || obj?.status == 3{
            let cell = tableView.dequeueReusableCell(withIdentifier: "OngoingOrderTableCell", for: indexPath) as! OngoingOrderTableCell
            let camera = GMSCameraPosition.camera(withLatitude: kSharedAppDelegate.latitude , longitude: kSharedAppDelegate.longitude , zoom: 12)
            cell.mapView.animate(to:camera)
            if obj?.status == 1{
                cell.imgOrderStatus.image = UIImage(named: "stage_one_q")
            }else if obj?.status == 2{
                cell.imgOrderStatus.image = UIImage(named: "stage_two-w")
            }else if obj?.status == 3{
                cell.imgOrderStatus.image = UIImage(named: "stage_three-e")
            }
            cell.lblOrderID.text = "Order ID : #" + (obj?.orderId ?? "")
            cell.lblPrice.text = "KD " + String.getString(obj?.totalAmount)
            cell.draw()
            if kSharedAppDelegate.myOrderType == 0{
                cell.lblRestroName.text = obj?.restaurant?.resName
                cell.restroLong = obj?.restaurant?.location?.coordinates?[0]
                cell.restroLat = obj?.restaurant?.location?.coordinates?[1]
            }else if kSharedAppDelegate.myOrderType == 1{
                cell.lblRestroName.text = obj?.SupplementSeller?.name
                cell.restroLong = obj?.SupplementSeller?.location?.coordinates?[0]
                cell.restroLat = obj?.SupplementSeller?.location?.coordinates?[1]
            }
            if let timestamp = obj?.createdAt {
                let date = Date(timeIntervalSince1970: TimeInterval(timestamp) / 1000.0)
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "dd MMM yyyy | h:mm a" // Example: "24 Feb 2024 | 10 PM"
                cell.lblDateTime.text = dateFormatter.string(from: date)
            }
            cell.trackOrderCallBack = {
                let vc = TrackOrderVC.instantiate(fromAppStoryboard: .Checkout)
                if kSharedAppDelegate.myOrderType == 0{
                    vc.restroLat = obj?.restaurant?.location?.coordinates?[1]
                    vc.restroLong = obj?.restaurant?.location?.coordinates?[0]
                }else if kSharedAppDelegate.myOrderType == 1{
                    vc.restroLat = obj?.SupplementSeller?.location?.coordinates?[1]
                    vc.restroLong = obj?.SupplementSeller?.location?.coordinates?[0]
                }
                vc.orderID = obj?._id
                self.navigationController?.pushViewController(vc, animated: true)
            }
            cell.cancelOrderCallBack = {
                let vc = CancelOrderPopUpVC.instantiate(fromAppStoryboard: .Checkout)
                vc.orderId = obj?._id ?? ""
                vc.dismissCallBack = { reason in
                    let vc = CancelPopupVC.instantiate(fromAppStoryboard: .Checkout)
                    vc.modalTransitionStyle = .crossDissolve
                    vc.modalPresentationStyle = .overFullScreen
                    vc.cancelScreen = 0
                    self.cancelReason = reason
                    vc.yesCallBack = {
                        if kSharedAppDelegate.myOrderType == 1 {
                            self.CancelOrderApi(orderId: obj?._id ?? "", reason: self.cancelReason, isFoodOrder: false)
                        }else {
                            self.CancelOrderApi(orderId: obj?._id ?? "", reason: self.cancelReason, isFoodOrder: true)
                        }
                    }
                    self.navigationController?.present(vc, animated: true)
                }
                self.navigationController?.present(vc, animated: true)
            }
            cell.viewOrderCallBack = {
                let vc = OrderDetailVC.instantiate(fromAppStoryboard: .Checkout)
                vc.delegate = .orderScheduled
                vc.orderId = obj?._id ?? ""
                self.navigationController?.pushViewController(vc, animated: true)
            }
            return cell
        }else if obj?.status == 4 || obj?.status == 5{
            let cell = tableView.dequeueReusableCell(withIdentifier: "PastOrdersTableCell", for: indexPath) as! PastOrdersTableCell
            if obj?.status == 4{
                cell.lblOrderStauts.textColor = UIColor(hexString: "#051117")
                cell.lblOrderStauts.text = "Completed".localiz()
                if kSharedAppDelegate.myOrderType == 0{
                    if let rating = obj?.rating {
                        if rating.items?.isEmpty == true && rating.restId != nil {
                            cell.viewRating.isHidden = false
                            cell.btnRateOrder.isHidden = true
                            cell.viewRating.rating = rating.star ?? 0
                        } else if rating.items?.isEmpty == true {
                            cell.viewRating.isHidden = true
                            cell.btnRateOrder.isHidden = false
                        } else {
                            cell.viewRating.isHidden = false
                            cell.btnRateOrder.isHidden = true
                            cell.viewRating.rating = rating.star ?? 0
                        }
                    }
                }else if kSharedAppDelegate.myOrderType == 1{
                    if let rating = obj?.orderRating {
                        if rating.itemRatings?.isEmpty == true && rating._id != nil {
                            cell.viewRating.isHidden = false
                            cell.btnRateOrder.isHidden = true
                            cell.viewRating.rating = rating.sellerRating ?? 0
                        } else if rating.itemRatings?.isEmpty == true {
                            cell.viewRating.isHidden = true
                            cell.btnRateOrder.isHidden = false
                        } else {
                            cell.viewRating.isHidden = false
                            cell.btnRateOrder.isHidden = true
                            cell.viewRating.rating = rating.sellerRating ?? 0
                        }
                    }
                }
            }else if obj?.status == 5{
                cell.lblOrderStauts.text = "Cancelled".localiz()
                cell.lblOrderStauts.textColor = UIColor(hexString: "#EA4335")
                cell.btnRateOrder.isHidden = true
                cell.viewRating.isHidden = true
            }
            cell.lblPrice.text = "KD " + String.getString(obj?.totalAmount)
            //MARK: according to service type
            if kSharedAppDelegate.myOrderType == 0{
                cell.lblTotalItems.text = "Total Items: " + String.getString(obj?.restaurentCartId?.items?.count)
                cell.lblRestroName.text = obj?.restaurant?.resName
            }else if kSharedAppDelegate.myOrderType == 1{
                let bundleCount = obj?.supplementCartId?.bundles?.count ?? 0
                let itemCount = obj?.supplementCartId?.items?.count ?? 0
                let totalCount = bundleCount + itemCount
                cell.lblTotalItems.text = "Total Items: " + String.getString(totalCount)
                cell.lblRestroName.text = obj?.SupplementSeller?.name
            }

            cell.lblOrderId.text = "Order ID : #" + (obj?.orderId ?? "")
            if let timestamp = obj?.createdAt {
                let date = Date(timeIntervalSince1970: TimeInterval(timestamp) / 1000.0)
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "dd MMM yyyy | h:mm a"
                cell.lblDateTime.text = dateFormatter.string(from: date)
            }
            cell.rateOrderCallBack = {
                let vc = RateOrderVC.instantiate(fromAppStoryboard: .Checkout)
                vc.itemsList = obj?.restaurentCartId?.items
                vc.orderID = obj?._id
                vc.restroId = obj?.restaurant?._id
                self.navigationController?.pushViewController(vc, animated: true)
            }
            cell.viewOrderCallBack = {
                let vc = OrderDetailVC.instantiate(fromAppStoryboard: .Checkout)
                vc.orderId = obj?._id ?? ""
                
                if obj?.status == 4 {
                    if kSharedAppDelegate.myOrderType == 0{
                        if let rating = obj?.rating {
                            if rating.items?.isEmpty == true && rating.restId != nil {
                                vc.delegate = .completedWithRating
                            } else if rating.items?.isEmpty == true {
                                vc.delegate = .completed
                            } else {
                                vc.delegate = .completedWithRating
                            }
                        }
                    }else if kSharedAppDelegate.myOrderType == 1{
                        if let rating = obj?.orderRating {
                            if rating.itemRatings?.isEmpty == true && rating.supplementSellerId != nil {
                                vc.delegate = .completedWithRating
                            } else if rating.itemRatings?.isEmpty == true {
                                vc.delegate = .completed
                            } else {
                                vc.delegate = .completedWithRating
                            }
                        }
                    }
                 
                } else if obj?.status == 5 {
                    vc.delegate = .cancelled
                }
                self.navigationController?.pushViewController(vc, animated: true)
            }
            return cell
        }
        return UITableViewCell()
    }
}

//MARK: Api Integration
extension MyOrdersVC{
    private func getOrderListApi(UserID:String, filterBy:String) {
        WebService.sharedInstance.getOrderList(UserId: UserID, filterBy: filterBy){ list in
            self.myOrderList = list
            self.lblNoDataFound.isHidden = self.myOrderList?.count ?? 0 > 0
            self.tblMyOrders.reloadData()
            self.refreshControl.endRefreshing()
        }
    }
    
    private func getSupplementOrderListApi(filterBy:String) {
        WebService.sharedInstance.getSupplementOrderList(filterBy: filterBy){ list in
            self.myOrderList = list
            self.lblNoDataFound.isHidden = self.myOrderList?.count ?? 0 > 0
            self.tblMyOrders.reloadData()
            self.refreshControl.endRefreshing()
        }
    }
    
    private func CancelOrderApi(orderId:String, reason:String, isFoodOrder:Bool) {
        let param:[String:Any] = ["cancellationReason":reason ]
        WebService.sharedInstance.cancelOrder(orderId: orderId,isFoodOrder: isFoodOrder, dict: param) { add in
            let vc = DeleteAccountPopUpVC.instantiate(fromAppStoryboard: .Home)
            vc.modalTransitionStyle = .crossDissolve
            vc.modalPresentationStyle = .overFullScreen
            vc.popUpScreenType = 4
            vc.deleteCallBack = {
                kSharedSceneDelegate.navigateToHomeVcSelecterIndex(selectedIndex: 3)
            }
            self.navigationController?.present(vc, animated: true)
        }
    }
}
