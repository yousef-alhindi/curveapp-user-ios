//
//  OrderDetailVC.swift
//  CurveUserApp
//
//  Created by fluper on 16/09/24.
//

import UIKit
import GooglePlaces
import CoreLocation
import GoogleMaps
import Cosmos

class OrderDetailVC: UIViewController, GMSMapViewDelegate {
    enum HasOrderDetailPageCame{
        case orderScheduled, completed, cancelled, completedWithRating
    }
    @IBOutlet weak var scrollView: UIScrollView!
    //StackView Outlets
    
    @IBOutlet weak var ViewMap: UIView!
    @IBOutlet weak var viewOrderDetail: UIView!
    @IBOutlet weak var viewDeliveringBy: UIView!
    @IBOutlet weak var viewOrderItems: UIView!
    @IBOutlet weak var viewBillDetails: UIView!
    @IBOutlet weak var viewRatings: UIView!
    @IBOutlet weak var viewButton: UIView!
    @IBOutlet weak var viewCompleted: UIView!
    
    @IBOutlet weak var mapView: GMSMapView!{
        didSet{
            mapView.layer.cornerRadius = 10
            self.mapView.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        }
    }
    @IBOutlet weak var tblItemList: TableViewDynamicHeight!
    @IBOutlet weak var lblRestroName: UILabel!
    @IBOutlet weak var lblOrderStatus: UILabel!
    @IBOutlet weak var imgOrderStauts: UIImageView!
    @IBOutlet weak var lblDateTime: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var lblRetroNameAddress: UILabel!
    @IBOutlet weak var lblUserAddress: UILabel!
    @IBOutlet weak var lblDeliveredOn: UILabel!
    @IBOutlet weak var lblOrderDeliveryTime: UILabel!
    @IBOutlet weak var imgDriver: UIImageView!
    @IBOutlet weak var lblDriverName: UILabel!
    @IBOutlet weak var lblDriverRating: UILabel!
    @IBOutlet weak var lblItemTotal: UILabel!
    @IBOutlet weak var lblDiscount: UILabel!
    @IBOutlet weak var lblDeliveryFee: UILabel!
    @IBOutlet weak var lblLoyalityPonitApplied: UILabel!
    @IBOutlet weak var lblAmountToPay: UILabel!
    @IBOutlet weak var btnRateOrder: UIButton!
    @IBOutlet weak var FoodItemRatingCollectionView: UICollectionView!
    @IBOutlet weak var heightFoodItemCV: NSLayoutConstraint!
    @IBOutlet weak var viewDriverRating: UIView!
    @IBOutlet weak var viewTrack: CustomView!
    @IBOutlet weak var lblTxtDeliveredOn: UILabel!
    @IBOutlet weak var viewSeperatorTop: NSLayoutConstraint!
    @IBOutlet weak var imgDash1: UIImageView!
    @IBOutlet weak var viewRestroRating: CosmosView!
    fileprivate let application = UIApplication.shared
    @IBOutlet weak var viewDriverStarRating: CosmosView!
    @IBOutlet weak var lblItemRatingTitle: UILabel!
    @IBOutlet weak var lblRatingTitle: UILabel!
    
    var delegate:HasOrderDetailPageCame?
    var driverID = ""
    var driverImage = ""
    var driverName = ""
    var orderDetailPage:GetOrderDetailModel?
    var orderId = ""
    private let refreshControl = UIRefreshControl()

    override func viewDidLoad() {
        super.viewDidLoad()
        tblItemList.layer.cornerRadius = 10
        setupRefreshControl()
    }
    
    //MARK: reload Xibs
    func setuptableView(){
        if kSharedAppDelegate.myOrderType == 0{
            tblItemList.register(UINib(nibName: ItemListTableViewCell.identifier, bundle: nil), forCellReuseIdentifier: ItemListTableViewCell.identifier)
        }else  if kSharedAppDelegate.myOrderType == 1{
            tblItemList.register(UINib(nibName: SupplementsCartTableCell.identifier, bundle: nil), forCellReuseIdentifier: SupplementsCartTableCell.identifier)
        }
        
    }
    
    private func setupRefreshControl() {
        refreshControl.addTarget(self, action: #selector(refreshData), for: .valueChanged)
        scrollView.refreshControl = refreshControl
    }
    
    @objc private func refreshData() {
      if kSharedAppDelegate.myOrderType == 0{
            self.getFoodOrderDetailApi(OrderID: orderId)
      }else  if kSharedAppDelegate.myOrderType == 1{
          self.getSupplementOrderDetailApi(OrderID: orderId)
      }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.setuptableView()
        let camera = GMSCameraPosition.camera(withLatitude: kSharedAppDelegate.latitude , longitude: kSharedAppDelegate.longitude , zoom: 12)
        self.mapView.camera = camera
        if kSharedAppDelegate.myOrderType == 0{
              self.getFoodOrderDetailApi(OrderID: orderId)
        }else  if kSharedAppDelegate.myOrderType == 1{
            self.getSupplementOrderDetailApi(OrderID: orderId)
        }
    }
    
    func drawPolyline(){
        let lat = kSharedAppDelegate.latitude
        let long = kSharedAppDelegate.longitude
        if kSharedAppDelegate.myOrderType == 0{
            let restLat = orderDetailPage?.restaurentCartId?.restId?.location?.coordinates?[1]
            let restLong = orderDetailPage?.restaurentCartId?.restId?.location?.coordinates?[0]
            AKHelper.getPolylineRoute1(fromSourceLat: String(restLat ?? 0.0), fromSourceLon: String(restLong ?? 0.0), toDestinationLat: (String(lat)), toDestinationLon: String(long), map: mapView)
        }else if kSharedAppDelegate.myOrderType == 1{
            let restLat = orderDetailPage?.supplementCartId?.supplementSeller?.location?.coordinates?[1]
            let restLong = orderDetailPage?.supplementCartId?.supplementSeller?.location?.coordinates?[0]
            AKHelper.getPolylineRoute1(fromSourceLat: String(restLat ?? 0.0), fromSourceLon: String(restLong ?? 0.0), toDestinationLat: (String(lat)), toDestinationLon: String(long), map: mapView)
        }
    }
    
    func updateOrderStatusImage(for status: Int?) {
        switch status {
        case 1:
            self.imgOrderStauts.image = UIImage(named: "stage_one_q")
        case 2:
            self.imgOrderStauts.image = UIImage(named: "stage_two-w")
        case 3:
            self.imgOrderStauts.image = UIImage(named: "stage_three-e")
        case .some:
            self.imgOrderStauts.image = UIImage(named: "stage_four-r")
        default:
            self.imgOrderStauts.image = UIImage(named: "cancel_stage")
        }
    }
    
    func updateScheduledDateLabel(_ dateString: String?) {
        guard let dateString = dateString else {
            lblDeliveredOn.isHidden = true
            lblTxtDeliveredOn.isHidden = true
            viewSeperatorTop.constant = -20
            imgDash1.isHidden = true
            return
        }
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        if let date = dateFormatter.date(from: dateString) {
            dateFormatter.dateFormat = "dd MMM yyyy, h a"
            dateFormatter.amSymbol = "AM"
            dateFormatter.pmSymbol = "PM"
            self.lblDeliveredOn.text = dateFormatter.string(from: date)
        }
    }
    func setUpUI(){
        self.drawPolyline()
        switch self.delegate {
        case .orderScheduled:
            viewRatings.isHidden = true
            viewButton.isHidden = true
            lblOrderStatus.isHidden = true
            updateOrderStatusImage(for: orderDetailPage?.status)
            viewCompleted.isHidden = true
            viewDriverRating.isHidden = true
            updateScheduledDateLabel(orderDetailPage?.scheduledDate)
            viewTrack.isHidden = false
            viewDeliveringBy.isHidden = false
            lblDriverName.text = orderDetailPage?.deliveryData?.deliveryBoyId?.name
            self.lblDriverRating.text = String.getString(orderDetailPage?.deliveryData?.deliveryBoyRating)
            imgDriver.sd_setImage(with: URL(string: String.getString(orderDetailPage?.deliveryData?.deliveryBoyId?.profileImage)), placeholderImage: nil, options: .highPriority, completed: nil)
        case .completedWithRating:
            ViewMap.isHidden = true
            viewRatings.isHidden = false
            viewButton.isHidden = (self.delegate == .completedWithRating)
            lblOrderStatus.isHidden = true
            updateOrderStatusImage(for: orderDetailPage?.status)
            viewCompleted.isHidden = (self.delegate != .completedWithRating)
            viewDriverRating.isHidden = (self.delegate != .completedWithRating)
            updateScheduledDateLabel(orderDetailPage?.scheduledDate)
            if kSharedAppDelegate.myOrderType == 0{
                viewRestroRating.rating = orderDetailPage?.rating?.star ?? 0
                lblItemRatingTitle.text = "Food Item Rating".localiz()
                lblRatingTitle.text = "Restaurant Rating".localiz()
            }else if kSharedAppDelegate.myOrderType == 1{
                self.viewRestroRating.rating = orderDetailPage?.orderRating?.sellerRating ?? 0
                lblItemRatingTitle.text = "Supplement Rating".localiz()
                lblRatingTitle.text = "Seller Rating".localiz()
            }
            lblDriverName.text = orderDetailPage?.deliveryData?.deliveryBoyId?.name
            self.lblDriverRating.text = String.getString(orderDetailPage?.deliveryData?.deliveryBoyRating)
            imgDriver.sd_setImage(with: URL(string: String.getString(orderDetailPage?.deliveryData?.deliveryBoyId?.profileImage)), placeholderImage: nil, options: .highPriority, completed: nil)
            viewDriverStarRating.rating = orderDetailPage?.deliveryData?.deliveryBoyId?.rating ?? 0
        case .completed:
            ViewMap.isHidden = true
            viewRatings.isHidden = true
            viewButton.isHidden = (self.delegate == .completedWithRating)
            lblOrderStatus.isHidden = true
            updateOrderStatusImage(for: orderDetailPage?.status)
            viewCompleted.isHidden = false
            viewDriverRating.isHidden = true
            viewDeliveringBy.isHidden = true
            updateScheduledDateLabel(orderDetailPage?.scheduledDate)
        case .cancelled:
            viewRatings.isHidden = true
            viewButton.isHidden = true
            viewDeliveringBy.isHidden = true
            lblOrderStatus.isHidden = false
            updateOrderStatusImage(for: nil) // Cancelled status image
            viewCompleted.isHidden = true
            viewTrack.isHidden = true
            lblDeliveredOn.isHidden = true
            lblTxtDeliveredOn.isHidden = true
            viewSeperatorTop.constant = -20
            imgDash1.isHidden = true
        default:
            break
        }
        
        if kSharedAppDelegate.myOrderType == 0{
            self.lblPrice.text = "KD " + String.getString(orderDetailPage?.totalAmount)
            self.lblRestroName.text = orderDetailPage?.restaurentCartId?.restId?.resName
            self.lblItemTotal.text = "KD " + String.getString(orderDetailPage?.restaurentCartId?.amount)
            let remarkText = orderDetailPage?.restaurentCartId?.restId?.resName ?? ""
            let addressText = orderDetailPage?.restaurentCartId?.restId?.addressDetails?.address ?? ""
            lblRetroNameAddress.attributedText = createAttributedString(boldText: remarkText, regularText: addressText)
            self.viewRestroRating.rating = orderDetailPage?.rating?.star ?? 0
        }else if kSharedAppDelegate.myOrderType == 1{
            self.lblPrice.text = "KD " + String.getString(orderDetailPage?.totalAmount)
            self.lblRestroName.text = orderDetailPage?.supplementCartId?.supplementSeller?.name
            self.lblItemTotal.text = "KD " + String.getString(orderDetailPage?.supplementCartId?.amount)
            let remarkText = orderDetailPage?.supplementCartId?.supplementSeller?.name ?? ""
            let addressText = orderDetailPage?.supplementCartId?.supplementSeller?.addressDetails?.address ?? ""
            lblRetroNameAddress.attributedText = createAttributedString(boldText: remarkText, regularText: addressText)
            self.viewRestroRating.rating = orderDetailPage?.orderRating?.sellerRating ?? 0
        }
       
        if let timestamp = orderDetailPage?.createdAt {
            let date = Date(timeIntervalSince1970: TimeInterval(timestamp) / 1000.0)
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "dd MMM yyyy | h:mm a"
            self.lblDateTime.text = dateFormatter.string(from: date)
        }
       
        self.lblAmountToPay.text = "KD " + String.getString(orderDetailPage?.totalAmount)
        self.lblDiscount.text = "- KD " + String.getString(orderDetailPage?.discountedAmount)
        self.lblDeliveryFee.text = "KD " + String.getString(orderDetailPage?.deliveryAmount)
       
        
        func createAttributedString(boldText: String, regularText: String) -> NSMutableAttributedString {
            let attributedString = NSMutableAttributedString(
                string: "\(boldText)  |  \(regularText)",
                attributes: [.font: UIFont(name: "Montserrat-Regular", size: lblUserAddress.font.pointSize) ?? UIFont.systemFont(ofSize: lblUserAddress.font.pointSize)]
            )
            attributedString.addAttribute(.font, value: UIFont(name: "Montserrat-Bold", size: lblUserAddress.font.pointSize) ?? UIFont.boldSystemFont(ofSize: lblUserAddress.font.pointSize), range: NSRange(location: 0, length: boldText.count))
            return attributedString
        }
        
        // Handling address label cases
        if let addressLabel = orderDetailPage?.addressId?.addressLabel {
            let addressText = orderDetailPage?.addressId?.address ?? ""
            let boldText: String
            switch addressLabel {
            case 1:
                boldText = "Home"
            case 2:
                boldText = "Work"
            case 3:
                boldText = orderDetailPage?.addressId?.remark ?? ""
            default:
                boldText = ""
            }
            self.lblUserAddress.attributedText = createAttributedString(boldText: boldText, regularText: addressText)
        }
    }
    
    @IBAction func btnTapback(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapTrack(_ sender: UIButton) {
        let vc = TrackOrderVC.instantiate(fromAppStoryboard: .Checkout)
        if kSharedAppDelegate.myOrderType == 0{
            vc.restroLat = orderDetailPage?.restaurentCartId?.restId?.location?.coordinates?[1]
            vc.restroLong = orderDetailPage?.restaurentCartId?.restId?.location?.coordinates?[0]
        }else if kSharedAppDelegate.myOrderType == 1{
            vc.restroLat = orderDetailPage?.supplementCartId?.supplementSeller?.location?.coordinates?[1]
            vc.restroLong = orderDetailPage?.supplementCartId?.supplementSeller?.location?.coordinates?[0]
        }
       
        vc.orderID = orderId
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapChat(_ sender: UIButton) {
        if let data = orderDetailPage {
            let vc = ChatVC.instantiate(fromAppStoryboard: .Checkout)
            vc.setUpData(orderInfo: data)
            vc.setUpViewModel(data)
            vc.driverID = self.orderDetailPage?.deliveryData?.deliveryBoyId?._id ?? ""
            vc.userName = self.orderDetailPage?.deliveryData?.deliveryBoyId?.name ?? ""
            vc.driverImg = self.orderDetailPage?.deliveryData?.deliveryBoyId?.profileImage ?? ""
            vc.orderId = orderDetailPage?._id ?? ""
            vc.deliveryDetail = orderDetailPage
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func btnTapCall(_ sender: UIButton) {
        if let phoneURL = URL(string: "tel://" + "\(String(describing: orderDetailPage?.deliveryData?.deliveryBoyId?.mobileNumber))"){
            if application.canOpenURL(phoneURL){
                application.open(phoneURL, options: [:], completionHandler: nil)
            } else {
                //alert
            }
        }
    }
    
    @IBAction func btnTapRateOrder(_ sender: UIButton) {
        let vc = RateOrderVC.instantiate(fromAppStoryboard: .Checkout)
        vc.orderID = orderDetailPage?._id
        vc.restroId = orderDetailPage?.restaurentCartId?.restId?._id
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

//MARK: tableView Extension
extension OrderDetailVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if kSharedAppDelegate.myOrderType == 0{
            return orderDetailPage?.restaurentCartId?.items?.count ?? 0
        }else  if kSharedAppDelegate.myOrderType == 1{
            if section == 0{
                return orderDetailPage?.supplementCartId?.items?.count ?? 0
            }else if section == 1{
                return orderDetailPage?.supplementCartId?.bundles?.count ?? 0
            }
        }
      return 0
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        if kSharedAppDelegate.myOrderType == 1{
            return 2
        }else{
            return 1
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if kSharedAppDelegate.myOrderType == 0{
            let obj = orderDetailPage?.restaurentCartId?.items?[indexPath.row]
            let cell = tblItemList.dequeueReusableCell(withIdentifier: "ItemListTableViewCell", for: indexPath) as! ItemListTableViewCell
            cell.lblDishName.text = obj?.itemId?.name
            cell.lblQuantity.text = "X " + String.getString(obj?.quantity)
            cell.lblDishPrice.text = "KD " + String.getString(obj?.amount)
            return cell
        }else  if kSharedAppDelegate.myOrderType == 1{
            let cell = tblItemList.dequeueReusableCell(withIdentifier: "SupplementsCartTableCell", for: indexPath) as! SupplementsCartTableCell
            if indexPath.section == 0{
                let obj = orderDetailPage?.supplementCartId?.items?[indexPath.row]
                cell.lblItemName.text = obj?.itemId?.name
                cell.lblQuan.isHidden = false
                cell.lblQuan.text = "Qty: \(obj?.quantity ?? 0)"
                cell.lblPrice.text = "KD " + String.getString(obj?.itemId?.stock?.sellingPrice)
                cell.lblOriginalPrice.text = "KD " + String.getString(obj?.itemId?.stock?.mrp)
                cell.lblWeight.text = String.getString(obj?.itemId?.stock?.quantity) + " kg"
                cell.lblQuantity.text = String.getString(obj?.quantity)
                cell.lblCut.isHidden = false
                cell.lblPrice.isHidden = false
                cell.lblOriginalPrice.font = UIFont(name: "Montserrat-Regular", size: 12)
                cell.imgItem.sd_setImage(with: URL(string: String.getString(obj?.itemId?.images?.first)), placeholderImage: UIImage(named: "supplementsnew"), options: .highPriority, completed: nil)
                cell.constraintWidthViewQuan.constant = 0
                cell.viewQuantity.isHidden = true
            }else if indexPath.section == 1{
                let obj1 = orderDetailPage?.supplementCartId?.bundles?[indexPath.row]
                cell.lblItemName.text = obj1?.bundleId?.name
                cell.lblWeight.text = String.getString(obj1?.bundleId?.products?.count) + " Product".localiz()
                cell.lblQuantity.text = String.getString(obj1?.quantity)
                cell.lblOriginalPrice.text = "KD " + String.getString(obj1?.bundleId?.price)
                cell.lblOriginalPrice.textColor = UIColor(hexString: "#333333")
                cell.lblOriginalPrice.font = UIFont(name: "Montserrat-Bold", size: 12)
                cell.lblCut.isHidden = true
                cell.lblPrice.isHidden = true
                cell.imgItem.sd_setImage(with: URL(string: String.getString(obj1?.bundleId?.image)), placeholderImage: UIImage(named: "supplementsnew"), options: .highPriority, completed: nil)
                cell.constraintWidthViewQuan.constant = 0
                cell.viewQuantity.isHidden = true
                cell.lblQuan.isHidden = false
                cell.lblQuan.text = "Qty: \(obj1?.quantity ?? 0)"
            }
            return cell
        }
        return UITableViewCell()
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}

extension OrderDetailVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if kSharedAppDelegate.myOrderType == 0{
            return orderDetailPage?.rating?.items?.count ?? 0
        }else if kSharedAppDelegate.myOrderType == 1{
            return orderDetailPage?.orderRating?.itemRatings?.count ?? 0
        }
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        if kSharedAppDelegate.myOrderType == 0{
            let obj = orderDetailPage?.rating?.items?[indexPath.row]
            let cell = FoodItemRatingCollectionView.dequeueReusableCell(withReuseIdentifier: "FoodItemRatingCollectionCell", for: indexPath) as! FoodItemRatingCollectionCell
            cell.view1.isHidden = false
            cell.view2.isHidden = true
            cell.lblItemName.text = obj?.name
            if obj?.rating == "like"{
                cell.imgLikeDislike.image = UIImage(named: "like_small")
            }else{
                cell.imgLikeDislike.image = UIImage(named: "unlike_small")
            }
            return cell
        }else if kSharedAppDelegate.myOrderType == 1{
            let obj = orderDetailPage?.orderRating?.itemRatings?[indexPath.row]
            let cell = FoodItemRatingCollectionView.dequeueReusableCell(withReuseIdentifier: "FoodItemRatingCollectionCell", for: indexPath) as! FoodItemRatingCollectionCell
            cell.lblSupplementItemName.text = obj?.itemId?.name
            cell.view1.isHidden = true
            cell.view2.isHidden = false
            cell.viewItemRating.rating = obj?.rating ?? 0
            return cell
        }
        self.heightFoodItemCV.constant = FoodItemRatingCollectionView.contentSize.height
       return UICollectionViewCell()
    }
}

//MARK: Api Integration
extension OrderDetailVC{
    private func getFoodOrderDetailApi(OrderID:String) {
        WebService.sharedInstance.getOrderDetailPage(OrderId: OrderID){ data in
            self.orderDetailPage = data
            self.setUpUI()
            self.FoodItemRatingCollectionView.reloadData()
            self.tblItemList.reloadData()
            self.refreshControl.endRefreshing() 
        }
    }
    
    private func getSupplementOrderDetailApi(OrderID:String) {
        WebService.sharedInstance.getSupplementOrderDetailPage(OrderId: OrderID){ data in
            self.orderDetailPage = data
            self.setUpUI()
            self.FoodItemRatingCollectionView.reloadData()
            self.tblItemList.reloadData()
            self.refreshControl.endRefreshing()
        }
    }
}


