//
//  CheckoutVC.swift
//  CurveUserApp
//
//  Created by fluper on 16/09/24.
//

import UIKit
import GoogleMaps
import CoreLocation
import GooglePlaces

class CheckoutVC: UIViewController, GMSMapViewDelegate {

    @IBOutlet weak var mapView: GMSMapView!{
        didSet{
            mapView.layer.cornerRadius = 10
            self.mapView.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        }
    }
    @IBOutlet weak var lblAddress: UILabel!
    @IBOutlet weak var lblCity: UILabel!
    @IBOutlet weak var lblDeliveryTime: UILabel!
    @IBOutlet weak var lblStandardTime: UILabel!
    @IBOutlet weak var lblScheduleTime: UILabel!
    @IBOutlet weak var txtApplyPromoCode: UITextField!
    @IBOutlet weak var btnApply: UIButton!
    @IBOutlet weak var lblItemTotal: UILabel!
    @IBOutlet weak var lblDiscount: UILabel!
    @IBOutlet weak var lblDeliveryFee: UILabel!
    @IBOutlet weak var lblLoyalityPointApplied: UILabel!
    @IBOutlet weak var lblAmountToPay: UILabel!
    @IBOutlet weak var imgPaymentType: UIImageView!
    @IBOutlet weak var lblPaymentType: UILabel!
    @IBOutlet weak var lblTotalAmount: UILabel!
    @IBOutlet weak var lblSaveExtra: UILabel!
    @IBOutlet weak var btnSelectAddress: UIButton!
    @IBOutlet weak var lblPromocodeTitle: UILabel!
    @IBOutlet weak var viewAppliedPromocode: CustomView!
    @IBOutlet weak var imgLocation: UIImageView!
    @IBOutlet weak var stackViewTimeDate: UIStackView!
    @IBOutlet weak var stackViewHeight: NSLayoutConstraint!
    @IBOutlet weak var promocodeVerticalSpace: NSLayoutConstraint!
    
    var addressId = ""
    var suggestion = ""
    var orderType = 1
    var cartCheckout: GetAllCartListModel?
    var restId:String?
    var promoCodeID:String?
    var orderData: OrderModel?
    var restroCartId:String?
    var userId:String?
    var promocodeName = ""
    var discountAmount:DiscountAmountModel?
    var deliveryAmount:deliveryAmountModel?
    var discountAmountValue:Double?
    var deliveryAmountValue:Double?
    var userLatLong:[Double] = []
    var restLatLong:[Double] = []
    var date:String?
    var time:String?
    var dateTime: String?
    var checkoutScreenType = 0
    var cartList:supplementSingleCartListModel?
    var cartID = ""
    var sellerId:String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.getAddressApi()
        if checkoutScreenType == 0{
            self.viewAppliedPromocode.isHidden = true
            self.stackViewTimeDate.isHidden = false
            self.promocodeVerticalSpace.constant = 30
            stackViewHeight.constant = 79
            self.getCartCheckoutApi(restaurantID: restId ?? "")
        }else if checkoutScreenType == 1{
            self.viewAppliedPromocode.isHidden = true
            self.stackViewTimeDate.isHidden = true
            stackViewHeight.constant = 0
            self.promocodeVerticalSpace.constant = 0
            self.getSupplementCartApi(cartId: cartID)
        }else if checkoutScreenType == 3{
            
        }
    }
    
    func setUpAddress() {
        if kSharedAppDelegate.selectedAdreess == "" && kSharedAppDelegate.selectedCity == "" {
            lblAddress.isHidden = true
            lblCity.isHidden = true
            imgLocation.isHidden = true
        }else {
            lblAddress.isHidden = false
            lblCity.isHidden = false
            imgLocation.isHidden = false
            lblAddress.text = kSharedAppDelegate.selectedAdreess
            lblCity.text = kSharedAppDelegate.selectedCity
            if checkoutScreenType == 0{
                self.getDeliveryAmountApi()
            }else if checkoutScreenType == 1{
                self.getSupplementDeliveryAmountApi()
            }
            let deliveryTime = kSharedAppDelegate.deliveryTime ??  0
            let deliveryTimeInMinutes = Int(deliveryTime)

            if deliveryTimeInMinutes >= 60 {
                let hours = deliveryTimeInMinutes / 60
                let minutes = deliveryTimeInMinutes % 60
                self.lblDeliveryTime.text = "\(hours) hr \(minutes) mins"
            } else {
                self.lblDeliveryTime.text = "\(deliveryTimeInMinutes) mins"
            }
            self.btnSelectAddress.setTitle("Change Address".localiz(), for: .normal)
        }
    }
    func drawRouteOnMap() {
        
        guard kSharedAppDelegate.userLatLong.count == 2,
              kSharedAppDelegate.restLatLong.count == 2 else { return }
        
        // GeoJSON format: [longitude, latitude]
        let userLat = kSharedAppDelegate.userLatLong[1]
        let userLong = kSharedAppDelegate.userLatLong[0]
        
        let restLat = kSharedAppDelegate.restLatLong[1]
        let restLong = kSharedAppDelegate.restLatLong[0]
        
        mapView.clear()
        
        // Set camera
        let camera = GMSCameraPosition.camera(withLatitude: userLat,
                                              longitude: userLong,
                                              zoom: 12)
        mapView.animate(to: camera)
        
        // Draw route (Same helper you used in OngoingOrderTableCell)
        AKHelper.getPolylineRoute1(
            fromSourceLat: String(restLat),
            fromSourceLon: String(restLong),
            toDestinationLat: String(userLat),
            toDestinationLon: String(userLong),
            map: mapView
        )
    }
    
    override func viewWillAppear(_ animated: Bool) {
        let camera = GMSCameraPosition.camera(withLatitude: kSharedAppDelegate.latitude , longitude: kSharedAppDelegate.longitude , zoom: 12)
        self.mapView.camera = camera
//        self.setUpAddress()
       
        if checkoutScreenType == 0 {
            self.getCartCheckoutApi(restaurantID: restId ?? "")
        }else if checkoutScreenType == 1 {
            self.getSupplementCartApi(cartId: cartID)
        }
    }
    
    private func validFields() -> Bool {
        var errorMessage : AlertConstant = .none
        if kSharedAppDelegate.selectedAdreess == "" && kSharedAppDelegate.selectedCity == "" {
            errorMessage = .selectAddress
        }
        if (errorMessage != .none) {
            self.showAlert(msg: errorMessage.rawValue.localiz())
        }
        self.view.endEditing(true)
        return errorMessage == .none
    }
    
    func SetUpData(){
        self.lblItemTotal.text = "KD " + String.getString(cartCheckout?.amount)
        if kSharedAppDelegate.selectedAdreess == "" && kSharedAppDelegate.selectedCity == ""{
            self.lblTotalAmount.text = "KD " + String.getString(cartCheckout?.amount)
            self.lblAmountToPay.text = "KD " + String.getString(cartCheckout?.amount)
        }else{
            self.lblTotalAmount.text = "KD " + String.getString(kSharedAppDelegate.paymentAmount)
            self.lblAmountToPay.text = "KD " + String.getString(kSharedAppDelegate.paymentAmount)
        }
    }
    private func getAddressApi() {
        WebService.sharedInstance.getAddressList { list in
            if kSharedAppDelegate.selectedAdreess == "" && kSharedAppDelegate.selectedCity == "" {
                if list.first?.address == nil {
                    self.lblAddress.isHidden = true
                    self.lblCity.isHidden = true
                    self.imgLocation.isHidden = true
                }else {
                    self.lblAddress.isHidden = false
                    self.lblCity.isHidden = false
                    self.imgLocation.isHidden = false
                    let obj = list.first
//                    (obj?.address ?? "", obj?.landmarkName ?? "", obj?._id ?? "", obj?.location?.coordinates ?? [], obj?.addressLabel ?? 0, obj?.remark ?? "")
                    self.lblAddress.text = obj?.address
                    self.lblCity.text = obj?.landmarkName
                    kSharedAppDelegate.selectedAdreess = obj?.address ?? ""
                    kSharedAppDelegate.selectedCity = obj?.landmarkName ?? ""
                    kSharedAppDelegate.addressId = obj?._id ?? ""
                    self.addressId = obj?._id ?? ""
                    kSharedAppDelegate.userLatLong = obj?.location?.coordinates ?? []
                    self.userLatLong = obj?.location?.coordinates ?? []
//                    if self.checkoutScreenType == 0 {
//                        self.getDeliveryAmountApi()
//                    }else if self.checkoutScreenType == 1{
//                        self.getSupplementDeliveryAmountApi()
//                    }
                    let deliveryTime = kSharedAppDelegate.deliveryTime ??  0
                    let deliveryTimeInMinutes = Int(deliveryTime)
                    if deliveryTimeInMinutes >= 60 {
                        let hours = deliveryTimeInMinutes / 60
                        let minutes = deliveryTimeInMinutes % 60
                        self.lblDeliveryTime.text = "\(hours) hr \(minutes) mins"
                    } else {
                        self.lblDeliveryTime.text = "\(deliveryTimeInMinutes) mins"
                    }
                    self.btnSelectAddress.setTitle("Change Address".localiz(), for: .normal)
                }
            }else {
                self.lblAddress.isHidden = false
                self.lblCity.isHidden = false
                self.imgLocation.isHidden = false
                self.lblAddress.text = kSharedAppDelegate.selectedAdreess
                self.lblCity.text = kSharedAppDelegate.selectedCity
                if self.checkoutScreenType == 0{
                    self.getDeliveryAmountApi()
                }else if self.checkoutScreenType == 1{
                    self.getSupplementDeliveryAmountApi()
                }
                let deliveryTime = kSharedAppDelegate.deliveryTime ??  0
                let deliveryTimeInMinutes = Int(deliveryTime)

                if deliveryTimeInMinutes >= 60 {
                    let hours = deliveryTimeInMinutes / 60
                    let minutes = deliveryTimeInMinutes % 60
                    self.lblDeliveryTime.text = "\(hours) hr \(minutes) mins"
                } else {
                    self.lblDeliveryTime.text = "\(deliveryTimeInMinutes) mins"
                }
                self.btnSelectAddress.setTitle("Change Address".localiz(), for: .normal)
            }
        }
    }
    func SetUpSupplemetData(){
        self.lblItemTotal.text = "KD " + String.getString(cartList?.totalAmount)
        if kSharedAppDelegate.selectedAdreess == "" && kSharedAppDelegate.selectedCity == ""{
            self.lblTotalAmount.text = "KD " + String.getString(cartList?.totalAmount)
            self.lblAmountToPay.text = "KD " + String.getString(cartList?.totalAmount)
        }else{
            self.lblTotalAmount.text = "KD " + String.getString(kSharedAppDelegate.paymentAmount)
            self.lblAmountToPay.text = "KD " + String.getString(kSharedAppDelegate.paymentAmount)
        }
    }

    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapChangeAddress(_ sender: UIButton) {
        let vc = SavedAddressesVC.instantiate(fromAppStoryboard: .Checkout)
        vc.savedAddressScreenType = 1
        vc.getAddressCallBack = { adress, landmark , addressId , userCoordinates, addressLabel, remark in
            self.lblAddress.isHidden = false
            self.lblCity.isHidden = false
            self.imgLocation.isHidden = false
            kSharedAppDelegate.selectedAdreess = adress
            kSharedAppDelegate.selectedCity = landmark
            kSharedAppDelegate.addressId = addressId
            self.addressId = addressId
            self.lblAddress.text = adress
            self.lblCity.text = landmark
            self.userLatLong = userCoordinates
            kSharedAppDelegate.userLatLong = userCoordinates
            self.btnSelectAddress.setTitle("Change Address".localiz(), for: .normal)
            if self.checkoutScreenType == 0{
                self.getDeliveryAmountApi()
            }else if self.checkoutScreenType == 1{
                self.getSupplementDeliveryAmountApi()
            }
        }
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapSchedule(_ sender: UIButton) {
        let vc = ScheduleOrderVC.instantiate(fromAppStoryboard: .Checkout)
            vc.dateTimeCallBack = { date, time in
                self.date = date
                self.time = time
                let formattedDateTime = self.convertToISO8601(dateString: date, timeString: time)
                self.lblScheduleTime.text = "\(date) | \(time)"
                self.dateTime = formattedDateTime
            }
            self.navigationController?.pushViewController(vc, animated: true)
    }
        
    @IBAction func btnTapApplyPromocode(_ sender: UIButton) {
        let vc = ApplyPromocodeVC.instantiate(fromAppStoryboard: .Checkout)
        if self.checkoutScreenType == 0 {
            vc.id = restId ?? ""
            vc.isPromoCode = true
        }else if self.checkoutScreenType == 1 {
            vc.id = cartList?.supplementSeller?._id ?? ""
        }
        vc.promocodeCallBack = { promoCodeId, name in
            self.promoCodeID = promoCodeId
            self.promocodeName = name
            self.viewAppliedPromocode.isHidden = false
            self.lblPromocodeTitle.text = self.promocodeName
            if self.checkoutScreenType == 0{
                self.getDiscountAmountApi()
            }else if self.checkoutScreenType == 1{
                self.getSupplementDiscountAmountApi()
            }
        }
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapRemove(_ sender: UIButton) {
        self.viewAppliedPromocode.isHidden = true
        self.promoCodeID = ""
        self.discountAmountValue = 0
        self.lblDiscount.text = "-KD 0"
    }
    
    @IBAction func btnTapChange(_ sender: UIButton) {
        let vc = SelectPaymentMethodVC.instantiate(fromAppStoryboard: .Checkout)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapPay(_ sender: UIButton) {
        if (self.validFields()) {
            if checkoutScreenType == 0 {
                self.createFoodOrderApi()
            }else if checkoutScreenType == 1 {
                self.createSupplementOrderApi()
            }
        }
    }
}

//MARK: Api Integration
extension CheckoutVC{
    private func getCartCheckoutApi(restaurantID:String) {
        WebService.sharedInstance.getOneRestroCartList(restaurantId: restaurantID) { list in
            self.cartCheckout = list
            self.userId = list.userID
            self.restLatLong = list.restaurant?.location?.coordinates ?? []
            kSharedAppDelegate.restLatLong = list.restaurant?.location?.coordinates ?? []
            self.SetUpData()
            if kSharedAppDelegate.selectedAdreess != "" && kSharedAppDelegate.selectedCity != ""{
                self.getDeliveryAmountApi()
            }
            self.drawRouteOnMap()
        }
    }
    
    private func getSupplementCartApi(cartId:String) {
        WebService.sharedInstance.getSupplementsingleCartViewList(cartID: cartId) { list in
            self.cartList = list
            self.restLatLong = list.supplementSeller?.location?.coordinates ?? []
            kSharedAppDelegate.restLatLong = list.supplementSeller?.location?.coordinates ?? []
            self.SetUpSupplemetData()
            self.sellerId = list.supplementSeller?._id
            if kSharedAppDelegate.selectedAdreess != "" && kSharedAppDelegate.selectedCity != ""{
                self.getSupplementDeliveryAmountApi()
            }
//            self.getAddressApi()
            self.drawRouteOnMap()
        }
    }
    
    //MARK: food Order Delivery Amount and Time
    private func getDeliveryAmountApi() {
        let param:[String:Any] = [APIKeys.addressCoordinates:kSharedAppDelegate.userLatLong,
                                  APIKeys.restaurantCoordinates: kSharedAppDelegate.restLatLong
        ]
        WebService.sharedInstance.deliveryAmount(dict: param) { add in
            self.deliveryAmount = add
            self.deliveryAmountValue = add.deliveryAmount
            kSharedAppDelegate.deliveryAmountValue = add.deliveryAmount
            self.lblDeliveryFee.text = "KD " + String.getString(self.deliveryAmountValue)
            let totalAmount = (self.cartCheckout?.amount ?? 0)  + (self.deliveryAmountValue ?? 0)
            let totalAmount1 =  totalAmount - (self.discountAmountValue ?? 0)
            self.lblTotalAmount.text = "KD " + String.getString(totalAmount1)
            self.lblAmountToPay.text = "KD " + String.getString(totalAmount1)
            kSharedAppDelegate.paymentAmount = totalAmount1
            kSharedAppDelegate.deliveryTime = add.estimatedDeliveryTimeInMintutes
            let deliveryTime = kSharedAppDelegate.deliveryTime ??  0
            let deliveryTimeInMinutes = Int(deliveryTime)

            if deliveryTimeInMinutes >= 60 {
                let hours = deliveryTimeInMinutes / 60
                let minutes = deliveryTimeInMinutes % 60
                self.lblDeliveryTime.text = "\(hours) hr \(minutes) mins"
            } else {
                self.lblDeliveryTime.text = "\(deliveryTimeInMinutes) mins"
            }
        }
    }
    //MARK: supplement Order Delivery Amount and Time
    private func getSupplementDeliveryAmountApi() {
        let param:[String:Any] = [APIKeys.addressCoordinates:kSharedAppDelegate.userLatLong,
                                  APIKeys.supCoordinates: kSharedAppDelegate.restLatLong
        ]
        WebService.sharedInstance.deliveryAmountSupplement(dict: param) { add in
            self.deliveryAmount = add
            self.deliveryAmountValue = add.deliveryAmount
            kSharedAppDelegate.deliveryAmountValue = add.deliveryAmount
            self.lblDeliveryFee.text = "KD " + String.getString(self.deliveryAmountValue)
            let totalAmount = (self.cartList?.totalAmount ?? 0)  + (self.deliveryAmountValue ?? 0)
            let totalAmount1 =  totalAmount - (self.discountAmountValue ?? 0)
            self.lblTotalAmount.text = "KD " + String.getString(totalAmount1)
            self.lblAmountToPay.text = "KD " + String.getString(totalAmount1)
            kSharedAppDelegate.paymentAmount = totalAmount1
            kSharedAppDelegate.deliveryTime = add.estimatedDeliveryTimeInMintutes
            let deliveryTime = kSharedAppDelegate.deliveryTime ??  0
            let deliveryTimeInMinutes = Int(deliveryTime)
            if deliveryTimeInMinutes >= 60 {
                let hours = deliveryTimeInMinutes / 60
                let minutes = deliveryTimeInMinutes % 60
                self.lblDeliveryTime.text = "\(hours) hr \(minutes) mins"
            } else {
                self.lblDeliveryTime.text = "\(deliveryTimeInMinutes) mins"
            }
        }
    }
    
    private func getDiscountAmountApi() {
        let param:[String:Any] = [APIKeys.restId:restId ?? "",
                                  APIKeys.promoCodeId: promoCodeID ?? "",
                                  APIKeys.totalAmount: cartCheckout?.amount ?? 0
        ]
        WebService.sharedInstance.discountAmount(dict: param) { add in
            self.discountAmount = add
            self.discountAmountValue = add.discount
            self.lblDiscount.text = "-KD " + String.getString(self.discountAmountValue)
            let totalAmount = (self.cartCheckout?.amount ?? 0)  + (self.deliveryAmountValue ?? 0)
          let totalAmount1 =  totalAmount - (self.discountAmountValue ?? 0)
            self.lblTotalAmount.text = "KD " + String.getString(totalAmount1)
            self.lblAmountToPay.text = "KD " + String.getString(totalAmount1)
        }
    }
    
    private func getSupplementDiscountAmountApi() {
        let param:[String:Any] = ["supSellerId":sellerId ?? "",
                                  APIKeys.promoCodeId: promoCodeID ?? "",
                                  APIKeys.totalAmount: cartList?.totalAmount ?? 0
        ]
        WebService.sharedInstance.discountAmountSupplement(dict: param) { add in
            self.discountAmount = add
            self.discountAmountValue = add.discount
            self.lblDiscount.text = "-KD " + String.getString(self.discountAmountValue)
            let totalAmount = (self.cartList?.totalAmount ?? 0)  + (self.deliveryAmountValue ?? 0)
          let totalAmount1 =  totalAmount - (self.discountAmountValue ?? 0)
            self.lblTotalAmount.text = "KD " + String.getString(totalAmount1)
            self.lblAmountToPay.text = "KD " + String.getString(totalAmount1)
        }
    }
    
    //MARK: food order checkout
    private func createFoodOrderApi() {
        let param:[String:Any] = [APIKeys.userId:userId ?? "",
                                  APIKeys.restaurentCartId:restroCartId ?? "",
                                  APIKeys.addressId:kSharedAppDelegate.addressId,
                                  APIKeys.orderType: orderType,
                                  APIKeys.promoCodeId:promoCodeID ?? "",
                                  APIKeys.scheduledDate:dateTime ?? "",
                                  APIKeys.paymentMethod:2,
                                  APIKeys.paymentId:"",
                                  APIKeys.anySuggestion:suggestion
        ]
        WebService.sharedInstance.createOrder(dict: param) { add in
            self.orderData  = add
            let vc = DeleteAccountPopUpVC.instantiate(fromAppStoryboard: .Home)
            vc.popUpScreenType = 2
            vc.modalTransitionStyle = .crossDissolve
            vc.modalPresentationStyle = .overFullScreen
            vc.deleteCallBack = {
                self.dismiss(animated: true,completion: {
                    kSharedAppDelegate.myOrderType = 0
                    kSharedSceneDelegate.navigateToHomeVcSelecterIndex(selectedIndex: 2)
                })
            }
            self.navigationController?.present(vc, animated: true)
        }
    }
    
    //MARK: supplement order checkout
    private func createSupplementOrderApi() {
        let param:[String:Any] = [APIKeys.userId:Global.shared.user?.Id ?? "",
                                  APIKeys.supCartId:cartID ,
                                  APIKeys.addressId:kSharedAppDelegate.addressId,
                                  APIKeys.orderType: orderType,
                                  APIKeys.promoCodeId:promoCodeID ?? "",
                                  APIKeys.paymentMethod:2,
                                  APIKeys.paymentId:"",
        ]
        
        WebService.sharedInstance.createSupplementOrder(dict: param) { add in
            self.orderData  = add
            let vc = DeleteAccountPopUpVC.instantiate(fromAppStoryboard: .Home)
            vc.popUpScreenType = 2
            vc.modalTransitionStyle = .crossDissolve
            vc.modalPresentationStyle = .overFullScreen
            vc.deleteCallBack = {
                self.dismiss(animated: true,completion: {
                    kSharedAppDelegate.myOrderType = 1
                    kSharedSceneDelegate.navigateToHomeVcSelecterIndex(selectedIndex: 2)
                })
            }
            self.navigationController?.present(vc, animated: true)
        }
    }
}
extension CheckoutVC{
    func convertToISO8601(dateString: String, timeString: String) -> String? {
        let dateFormatter = DateFormatter()
        let cleanedDateString = dateString.replacingOccurrences(of: "(st|nd|rd|th)", with: "", options: .regularExpression)
        dateFormatter.dateFormat = "d MMM yy"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        guard let date = dateFormatter.date(from: cleanedDateString) else {
            print("Failed to parse date")
            return nil
        }
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "hh:mm a"
        guard let time = timeFormatter.date(from: timeString) else {
            print("Failed to parse time")
            return nil
        }
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: date)
        let timeComponents = calendar.dateComponents([.hour, .minute], from: time)
        components.hour = timeComponents.hour
        components.minute = timeComponents.minute
        
        guard let finalDate = calendar.date(from: components) else {
            print("Failed to combine date and time")
            return nil
        }
        let outputFormatter = ISO8601DateFormatter()
        outputFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return outputFormatter.string(from: finalDate)
    }
}
