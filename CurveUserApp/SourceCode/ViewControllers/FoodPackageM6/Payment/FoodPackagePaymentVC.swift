//
//  FoodPackagePaymentVC.swift
//  CurveUserApp
//
//  Created by fluper on 25/11/24.
//

import UIKit

class FoodPackagePaymentVC: UIViewController {
    
    @IBOutlet weak var viewApplyPromoCode: CustomView!
    @IBOutlet weak var viewAppliedPromoCode: CustomView!
    @IBOutlet weak var lblPromoCodeTitle: UILabel!
    @IBOutlet weak var lblItemTotal: UILabel!
    @IBOutlet weak var lblDiscount: UILabel!
    @IBOutlet weak var lblDeliveryFee: UILabel!
    @IBOutlet weak var lblAmountToPay: UILabel!
    @IBOutlet weak var lblTotalAmount: UILabel!
    @IBOutlet weak var viewPromoCode: UIView!
    @IBOutlet weak var heightPromocode: NSLayoutConstraint!
    
    var promoCodeID:String?
    var promocodeName = ""
    var discountAmountValue:Double?
    var deliveryAmount:Double?
    var duration:Int?
    var dateTimeStamp:Int?
    var timeStamp:Int?
    var itemTotal:Double?
    var totalAmount:Double?
    var restId:String?
    var discountAmount:DiscountAmountModel?
    var restroCartId:String?
    var cartId:String?
    var orderData:RestroPackageOrderModel?
    var paymentScreenType = 0
    var dateTimeArray: [[String: Any]] = []
    var suggestion:String?
    var gymID:String?
    var applyPromoCode:ApplyGymPromocodeModel?
    var gymCheckout:checkoutGymModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        viewAppliedPromoCode.isHidden = true
    }
    
    override func viewWillAppear(_ animated: Bool) {
        if paymentScreenType == 0{
            setUpRestroData()
            self.viewPromoCode.isHidden = false
            heightPromocode.constant = 130
        }else if paymentScreenType == 1{
            self.viewPromoCode.isHidden = true
            heightPromocode.constant = 0
            setUpAdminData()
        }else if paymentScreenType == 3{
            setGymPackageData()
            self.viewPromoCode.isHidden = false
            heightPromocode.constant = 130
        }
    }
    
    func setUpRestroData(){
        self.lblDeliveryFee.text = "KD " + String.getString(deliveryAmount)
        self.lblItemTotal.text = "KD " + String.getString(itemTotal)
        let totalAmount = (deliveryAmount ?? 0) + (itemTotal ?? 0)
        self.lblTotalAmount.text = "KD " + String.getString(totalAmount)
        self.lblAmountToPay.text = "KD " + String.getString(totalAmount)
    }
    
    func setUpAdminData(){
        self.lblDeliveryFee.text = "KD " + String.getString(deliveryAmount)
        self.lblItemTotal.text = "KD " + String.getString(itemTotal)
        let totalAmount = (deliveryAmount ?? 0) + (itemTotal ?? 0)
        self.lblTotalAmount.text = "KD " + String.getString(totalAmount)
        self.lblAmountToPay.text = "KD " + String.getString(totalAmount)
    }
    
    func setGymPackageData(){
        self.lblItemTotal.text = "KD " + String.getString(totalAmount)
        self.lblTotalAmount.text = "KD " + String.getString(totalAmount)
        self.lblAmountToPay.text = "KD " + String.getString(totalAmount)
    }
    
    @IBAction func btnTapback(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapApplyPromoCode(_ sender: UIButton) {
        if paymentScreenType == 0 || paymentScreenType == 1{
            let vc = ApplyPromocodeVC.instantiate(fromAppStoryboard: .Checkout)
            vc.id = restId ?? ""
            vc.promoCode = .foodPackage
            vc.promocodeCallBack = { promoCodeId, name in
                self.promoCodeID = promoCodeId
                self.promocodeName = name
                self.viewAppliedPromoCode.isHidden = false
                self.lblPromoCodeTitle.text = self.promocodeName
                self.getDiscountAmountApi()
            }
            self.navigationController?.pushViewController(vc, animated: true)
        }else if paymentScreenType == 3{
            let vc = ApplyPromocodeVC.instantiate(fromAppStoryboard: .Checkout)
            vc.id = gymID ?? ""
            vc.promoCode = .gymPackage
            vc.promocodeCallBack = { promoCodeId, name in
                self.promoCodeID = promoCodeId
                self.promocodeName = name
                self.viewAppliedPromoCode.isHidden = false
                self.lblPromoCodeTitle.text = self.promocodeName
                self.applyGymPromocodeApi()
            }
            
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func btnTapRemove(_ sender: UIButton) {
        self.viewAppliedPromoCode.isHidden = true
        self.promoCodeID = ""
        self.discountAmountValue = 0
        self.lblDiscount.text = "-KD 0"
        let totalAmount = (deliveryAmount ?? 0) + (itemTotal ?? 0)
        self.lblTotalAmount.text = "KD " + String.getString(totalAmount)
        self.lblAmountToPay.text = "KD " + String.getString(totalAmount)
        setGymPackageData()
    }
    
    @IBAction func btnTapChange(_ sender: UIButton) {
        let vc = SelectPaymentMethodVC.instantiate(fromAppStoryboard: .Checkout)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapPay(_ sender: UIButton) {
        if paymentScreenType == 0{
            self.createRestroPackageOrderApi()
        }else if paymentScreenType == 1{
            self.createAdminPackageOrderApi()
        }else{
            self.createGymPackageOrderApi()
        }
    }
}

//MARK: API Integration
extension FoodPackagePaymentVC{
    private func getDiscountAmountApi() {
        let param:[String:Any] = [APIKeys.restId:restId ?? "",
                                  APIKeys.promoCodeId: promoCodeID ?? "",
                                  APIKeys.totalAmount: itemTotal ?? 0
        ]
        WebService.sharedInstance.discountAmount(dict: param) { [self] add in
            self.discountAmount = add
            self.discountAmountValue = add.discount
            self.lblDiscount.text = "-KD " + String.getString(self.discountAmountValue)
            let totalAmount = (deliveryAmount ?? 0) + (itemTotal ?? 0)
            let totalAmount1 = totalAmount - (self.discountAmountValue ?? 0)
            self.lblTotalAmount.text = "KD " + String.getString(totalAmount1)
            self.lblAmountToPay.text = "KD " + String.getString(totalAmount1)
        }
    }
    
    private func createRestroPackageOrderApi() {
        let param:[String:Any] = [APIKeys.userId:Global.shared.user?.Id ?? "",
                                  APIKeys.restaurentCartId:restroCartId ?? "",
                                  APIKeys.paymentMethod:2,
                                  APIKeys.paymentId:"",
                                  APIKeys.addressId:kSharedAppDelegate.addressId,
                                  APIKeys.promoCodeId:promoCodeID ?? "",
                                  APIKeys.packageType:1,
                                  APIKeys.duration:duration ?? 1,
                                  APIKeys.startDate:dateTimeStamp ?? "",
                                  APIKeys.startTime:timeStamp ?? "",
                                  APIKeys.anySuggestion:suggestion ?? ""
        ]
        
        WebService.sharedInstance.createRestroPackageOrder(dict: param) { add in
            self.orderData  = add
            let vc = DeleteAccountPopUpVC.instantiate(fromAppStoryboard: .Home)
            vc.modalTransitionStyle = .crossDissolve
            vc.modalPresentationStyle = .overFullScreen
            vc.popUpScreenType = 6
            vc.deleteCallBack = {
                kSharedAppDelegate.myPackageType = 0
                kSharedSceneDelegate.navigateToHomeVcSelecterIndex(selectedIndex: 1)
            }
            self.navigationController?.present(vc, animated: true)
        }
    }
    
    private func createAdminPackageOrderApi() {
        let param:[String:Any] = [APIKeys.userId:Global.shared.user?.Id ?? "",
                                  APIKeys.cartId:cartId ?? "",
                                  APIKeys.paymentMethod:2,
                                  APIKeys.paymentId:"",
                                  APIKeys.addressId:kSharedAppDelegate.addressId,
                                  APIKeys.packageType:1,
                                  APIKeys.duration:duration ?? 1,
                                  APIKeys.restaurants:dateTimeArray
        ]
        WebService.sharedInstance.createAdminPackageOrder(dict: param) { add in
            self.orderData  = add
            let vc = DeleteAccountPopUpVC.instantiate(fromAppStoryboard: .Home)
            vc.modalTransitionStyle = .crossDissolve
            vc.modalPresentationStyle = .overFullScreen
            vc.popUpScreenType = 6
            vc.deleteCallBack = {
                kSharedSceneDelegate.navigateToHomeVcSelecterIndex(selectedIndex: 1)
            }
            self.navigationController?.present(vc, animated: true)
        }
    }
    
    private func applyGymPromocodeApi() {
        let param:[String:Any] = [APIKeys.promoCode:promocodeName,
                                  APIKeys.cartId:cartId ?? "",
        ]
        WebService.sharedInstance.applyGymPromocode(dict: param) { add in
            self.applyPromoCode  = add
            self.lblItemTotal.text = "KD " + String.getString(self.applyPromoCode?.itemTotal)
            self.lblTotalAmount.text = "KD " + String.getString(self.applyPromoCode?.amountToPay)
            self.lblAmountToPay.text = "KD " + String.getString(self.applyPromoCode?.amountToPay)
            self.lblDiscount.text = "KD " + String.getString(self.applyPromoCode?.discount)
            self.totalAmount = self.applyPromoCode?.amountToPay
        }
    }
    
    private func createGymPackageOrderApi() {
        var param: [String: Any] = [
            APIKeys.gymCartId: cartId ?? "",
            APIKeys.amountPaid: totalAmount ?? 0,
            APIKeys.discount: self.applyPromoCode?.discount ?? 0,
            APIKeys.paymentMethod: 2,
            APIKeys.paymentId: "12345",
            APIKeys.startDate: dateTimeStamp ?? ""
        ]

        if ((promoCodeID?.isEmpty) == nil) {
            param[APIKeys.promoCodeId] = promoCodeID
        }
        WebService.sharedInstance.createGymPackageOrder(dict: param) { add in
            self.gymCheckout  = add
            let vc = DeleteAccountPopUpVC.instantiate(fromAppStoryboard: .Home)
            vc.modalTransitionStyle = .crossDissolve
            vc.modalPresentationStyle = .overFullScreen
            vc.popUpScreenType = 6
            vc.deleteCallBack = {
                kSharedAppDelegate.myPackageType = 1
                kSharedSceneDelegate.navigateToHomeVcSelecterIndex(selectedIndex: 1)
            }
            self.navigationController?.present(vc, animated: true)
        }
    }
}
