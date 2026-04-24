//
//  SupplementDetailVC.swift
//  CurveUserApp
//
//  Created by fluper on 24/12/24.
//

import UIKit
import SDWebImage
import SkeletonView

class SupplementDetailVC: UIViewController, UITextFieldDelegate {
    
    @IBOutlet weak var lbltitle: UILabel!
    @IBOutlet weak var bannerCollectionView: UICollectionView!
    @IBOutlet weak var SupplementBundleCollectionView: UICollectionView!
    @IBOutlet weak var SupplementProductsCollectionView: UICollectionView!
    @IBOutlet weak var baseTopView: UIView!
    @IBOutlet weak var viewCartDetail: CustomView!
    @IBOutlet weak var pageController: UIPageControl!
    @IBOutlet weak var baseScrollView: UIScrollView!
    @IBOutlet weak var viewRestroImage: UIView!
    @IBOutlet weak var viewBackButton: CustomView!
    @IBOutlet weak var viewShare: CustomView!
    @IBOutlet weak var viewTopSearch: CustomView!
    @IBOutlet weak var viewSearch: CustomView!
    @IBOutlet weak var productsCollectionViewHeight: NSLayoutConstraint!
    @IBOutlet weak var txtSearchSupplement: UITextField!
    @IBOutlet weak var imgProduct: UIImageView!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var lblRating: UILabel!
    @IBOutlet weak var lblPricingFees: UILabel!
    @IBOutlet weak var lblDeliveryTime: UILabel!
    @IBOutlet weak var lblFreeDeliveryAmount: UILabel!
    @IBOutlet weak var lblAddress: UILabel!
    @IBOutlet weak var bannerCollectionHeight: NSLayoutConstraint!
    @IBOutlet weak var bundleViewVerticalSpacing: NSLayoutConstraint!
    @IBOutlet weak var lblQuantityAndPrice: UILabel!
    @IBOutlet weak var btnFavourite: UIButton!
    @IBOutlet weak var viewBundle: UIView!
    @IBOutlet weak var viewBundleHeight: NSLayoutConstraint!
    @IBOutlet weak var lblNoProductFound: UILabel!
    @IBOutlet var btnDeliveryTakeaway: [UIButton]!
    @IBOutlet weak var btnBundleFilter: UIButton!
    @IBOutlet weak var btnSupplementFilter: UIButton!
    @IBOutlet weak var lblNoBundleFound: UILabel!
    @IBOutlet weak var viewDeliveryDetail: CustomView!
    @IBOutlet weak var viewDiscount: UIView!
    @IBOutlet weak var lblBundle: UILabel!
    @IBOutlet weak var lblProduct: UILabel!
    @IBOutlet weak var lblRatingCount: UILabel!
    @IBOutlet weak var btnAddress: UIButton!
    @IBOutlet weak var viewDelivertTakeaway: CustomView!
    @IBOutlet weak var imgStar: UIImageView!
    
    var currentIndex = 0
    var supplementSellerId = ""
    var sellerDetailPage:supplementSellersModel?
    var supplementBundleList:[supplementBundleModel] = []
    var supplementProductList:[supplementProductModel] = []
    var bundleFilterType:String?
    var productFilterType:String?
    var arrBannerData: [BannerOfferData] = []
    var timer = Timer()
    var counter = 0
    var deliveryType = 1
    var addToCartProduct:AddToCartSupplementProductModel?
    var summarySellerCart:summarySellerCartViewModel?
    var searchTimer: Timer?
    var isbundleFilterApplied = false
    var isProductFilterApplied = false
    var currentDay:String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.skeletonStartView()
        baseScrollView.delegate = self
        bannerCollectionView.collectionViewLayout = getBannerCollectionLayout()
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE" // Full name of the day (e.g., Monday, Tuesday)
        currentDay = dateFormatter.string(from: Date())
        self.setupSearchTextField()
        self.setUpCollectionView()
        self.baseTopView.backgroundColor = .clear
        self.viewSearch.isHidden = true
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.getSupplementDetialPageApi(sellerID: supplementSellerId, longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude)
    }
    
    func setUpData(){
        self.lbltitle.text = sellerDetailPage?.name
        self.lblName.text = sellerDetailPage?.name
        self.lblPricingFees.text =  "KD " + String.getString(sellerDetailPage?.deliveryAmount) + " Delivery Fee".localiz()
        self.imgProduct.sd_setImage(with: URL(string: sellerDetailPage?.addressDetails?.supLogo ?? ""), placeholderImage: nil)
        self.lblAddress.text = String.getString(sellerDetailPage?.distanceInKm) + " km"
        self.lblDeliveryTime.text = sellerDetailPage?.deliveryEstimatedTime
        self.lblFreeDeliveryAmount.text = "Get Free Delivery Order above KD ".localiz() + String.getString(sellerDetailPage?.freeDeliveryAmount)
//        if let amount = sellerDetailPage?.freeDeliveryAmount {
//            let format = NSLocalizedString("Get Free Delivery Order above KD %@".localiz(), comment: "Free delivery threshold label")
//            self.lblFreeDeliveryAmount.text = String(format: format, amount)
//        }
        if sellerDetailPage?.isWishlist == true{
            self.btnFavourite.setImage(UIImage(named: "faavourite_active"), for: .normal)
        }else{
            self.btnFavourite.setImage(UIImage(named: "faavourite_inactive"), for: .normal)
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let view1FrameInScrollView = viewRestroImage.convert(viewRestroImage.bounds, to: baseScrollView)
        let view2FrameInScrollView = baseTopView.convert(baseTopView.bounds, to: baseScrollView)
        if view1FrameInScrollView.maxY < view2FrameInScrollView.maxY {
            self.baseTopView.backgroundColor = UIColor(hexString: "#F7F7F7")
            self.viewBackButton.backgroundColor = .clear
            self.viewShare.backgroundColor = .clear
            self.viewTopSearch.backgroundColor = .clear
        }else{
            self.baseTopView.backgroundColor = .clear
            self.viewBackButton.backgroundColor = UIColor(hexString: "0B0B0B").withAlphaComponent(0.1)
            self.viewShare.backgroundColor = UIColor(hexString: "0B0B0B").withAlphaComponent(0.1)
            self.viewTopSearch.backgroundColor = UIColor(hexString: "0B0B0B").withAlphaComponent(0.1)
        }
    }
    
    //MARK: setUp collectionView
    func setUpCollectionView(){
        self.SupplementBundleCollectionView.delegate = self
        self.SupplementBundleCollectionView.dataSource = self
        self.SupplementBundleCollectionView.register(SupplementBundleCollectionCell.nib, forCellWithReuseIdentifier: SupplementBundleCollectionCell.identifier)
        self.bannerCollectionView.delegate = self
        self.bannerCollectionView.dataSource = self
        self.SupplementProductsCollectionView.delegate = self
        self.SupplementProductsCollectionView.dataSource = self
        self.SupplementProductsCollectionView.register(SupplementProductsCollectionCell.nib, forCellWithReuseIdentifier: SupplementProductsCollectionCell.identifier)
    }
    
    //MARK: serch Function
    private func setupSearchTextField() {
        txtSearchSupplement.delegate = self
        txtSearchSupplement.addTarget(self, action: #selector(textFieldDidEditingChanged(_:)), for: .editingChanged)
    }
    
    @objc func textFieldDidEditingChanged(_ textField: UITextField) {
        if searchTimer != nil {
            searchTimer?.invalidate()
            searchTimer = nil
        }
        searchTimer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(searchForKeyword(_:)), userInfo: textField.text!, repeats: false)
    }
    
    @objc func searchForKeyword(_ timer: Timer) {
        if let keyword = timer.userInfo as? String {
            if !keyword.isEmpty {
                self.getSupplementProductApi(sellerID: self.supplementSellerId, type: "", search: keyword)
            }else {
                supplementProductList.removeAll()
                self.getSupplementProductApi(sellerID: self.supplementSellerId, type: "", search: "")
                SupplementProductsCollectionView.reloadData()
            }
        }
    }
    
    func setUpPicksType(index:Int){
        self.btnDeliveryTakeaway.forEach{
            $0.backgroundColor = UIColor(hexString: "#DAF4EB")
            $0.setTitleColor(UIColor(hexString: "#333333"), for: .normal)
        }
        self.btnDeliveryTakeaway[index].backgroundColor = UIColor(hexString: "#33BD8C")
        self.btnDeliveryTakeaway[index].setTitleColor(UIColor(hexString: "#FFFFFF"), for: .normal)
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapShare(_ sender: UIButton) {
    }
    
    @IBAction func btnTapSearch(_ sender: UIButton) {
        viewSearch.isHidden = false
    }
    
    @IBAction func btnTapCross(_ sender: UIButton) {
        self.viewSearch.isHidden = true
        self.txtSearchSupplement.text = ""
        self.getSupplementProductApi(sellerID: self.supplementSellerId, type: "", search: "")
    }
    
    @IBAction func btnTapFavourite(_ sender: UIButton) {
        self.addRemoveFavouriteSupplement(supSellerId: supplementSellerId, userId: Global.shared.user?.Id ?? "")
    }
    
    @IBAction func btnTapLocation(_ sender: UIButton) {
        let vc = RestroDetailVC.instantiate(fromAppStoryboard: .Home)
        vc.supplementSellerDetail = sellerDetailPage
        vc.restroLong = sellerDetailPage?.location?.coordinates?[0]
        vc.restroLat = sellerDetailPage?.location?.coordinates?[1]
        vc.restroDetailPage = 1
        self.navigationController?.present(vc, animated: true)
    }
    
    @IBAction func btnTapDeliveryTakeaway(_ sender: UIButton) {
        self.setUpPicksType(index: sender.tag)
        if sender.tag == 0{
            deliveryType = 1
        }else{
            deliveryType = 0
        }
    }
    
    @IBAction func btnTapBundeleFilter(_ sender: UIButton) {
        let vc = SupplementFilterByVC.instantiate(fromAppStoryboard: .Supplement)
        vc.supplementFilterScreenType = 0
        vc.applyCallBack = { filterType in
            self.getSupplementBundleApi(sellerID: self.supplementSellerId, type: filterType)
            self.bundleFilterType = filterType
            self.isbundleFilterApplied = true
        }
        vc.clearCallBack = {
            self.getSupplementBundleApi(sellerID: self.supplementSellerId, type: "")
            self.bundleFilterType = ""
        }
        vc.selectedFilterType = bundleFilterType
        self.navigationController?.present(vc, animated: true)
    }
    
    @IBAction func btnTapProductFilter(_ sender: UIButton) {
        let vc = SupplementFilterByVC.instantiate(fromAppStoryboard: .Supplement)
        vc.supplementFilterScreenType = 1
        vc.applyCallBack = { filterType in
            self.getSupplementProductApi(sellerID: self.supplementSellerId, type: filterType, search: "")
            self.productFilterType = filterType
            self.isProductFilterApplied = true
        }
        vc.clearCallBack = {
            self.getSupplementProductApi(sellerID: self.supplementSellerId, type: "", search: "")
            self.productFilterType = ""
        }
        vc.selectedFilterType = productFilterType
        self.navigationController?.present(vc, animated: true)
    }
    
    @IBAction func btnTapViewCart(_ sender: UIButton) {
        let vc = SupplementsCartVC.instantiate(fromAppStoryboard: .Supplement)
        vc.cartId = summarySellerCart?._id ?? ""
        vc.deliveryType = deliveryType
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

//MARK: CollectionView Extension
extension SupplementDetailVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        switch collectionView {
        case bannerCollectionView:
            return arrBannerData.count > 1 ? Int.max : self.arrBannerData.count
        case SupplementBundleCollectionView:
            return supplementBundleList.count
        case SupplementProductsCollectionView:
            return supplementProductList.count
        default:
            break
        }
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        switch collectionView {
        case bannerCollectionView:
            let cell = bannerCollectionView.dequeueReusableCell(withReuseIdentifier: "SupplementBannerCollectionCell", for: indexPath) as! SupplementBannerCollectionCell
            let obj = arrBannerData[indexPath.row % arrBannerData.count]
           
            if obj.eligibityCriteria == 1{
                cell.lblDescription.text = "Eligible for First Order".localiz()
            }else if obj.eligibityCriteria == 2{
                cell.lblDescription.text = "Eligible for Every Order".localiz()
            }
            
            if obj.percentDiscountValue != 0{
                if let discountValue = obj.percentDiscountValue {
                    cell.lblDiscountPercentage.text = "GET \(discountValue)% OFF"
                }
            }else if obj.flatDiscountValue != 0{
                if let discountValue = obj.flatDiscountValue {
                    cell.lblDiscountPercentage.text = "GET \(discountValue) FLAT OFF"
                }
            }else if obj.bogoValues?.buy != 0 && obj.bogoValues?.get != 0{
                cell.lblDiscountPercentage.text = "BUY \(String.getString(obj.bogoValues?.buy)) GET \(String.getString(obj.bogoValues?.get)) OFF"
            }
            return cell
            
        case SupplementBundleCollectionView:
            let obj = supplementBundleList[indexPath.row]
            let cell = SupplementBundleCollectionView.dequeueReusableCell(withReuseIdentifier: "SupplementBundleCollectionCell", for: indexPath) as! SupplementBundleCollectionCell
            cell.lblBundleName.text = obj.name
            cell.lblDescription.text = obj.description
            cell.lblPrice.text = "KD " + String.getString(obj.price)
            cell.imgProduct.sd_setImage(with: URL(string: String.getString(obj.image ?? "")), placeholderImage: UIImage(named: "supplementsnew"), options: .highPriority, completed: nil)
            cell.lblProductQuantity.text = String.getString(obj.products?.count)
            cell.lblQuantity.text = String.getString(obj.products?.count)
            cell.viewQuantity.isHidden = true
            if obj.quantity == 0{
                cell.viewQuantity.isHidden = true
            }else{
                cell.viewQuantity.isHidden = false
                cell.lblQuantity.text = String.getString(obj.quantity)
            }
            //MARK: Add to cart Call Back
            cell.addToCartCallBack = {
                if Global.shared.user?.mobileNumber != nil{
                    self.addToCartProductApi(itemId: "", stockId: "", itemQuantity: 1, type: 1, cartType: "bundle", bundleId: obj._id ?? "")
//                    if self.sellerDetailPage?.active == true && self.sellerDetailPage?.documents?.workingDays?.contains(self.currentDay ?? "") == true {
//                        self.addToCartProductApi(itemId: "", stockId: "", itemQuantity: 1, type: 1, cartType: "bundle", bundleId: obj._id ?? "")
//                    }else{
//                        self.showSimpleAlert(msg: "Supplement Seller is not accepting order today")
//                    }
                    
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
                                    self.getSupplementBundleApi(sellerID: self.supplementSellerId , type: "")
                                    cell.lblQuantity.text = String.getString(obj.quantity)
                                    self.getSummarySellerCartViewApi(supSellerId: self.supplementSellerId)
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
                                            self.getSupplementBundleApi(sellerID: self.supplementSellerId , type: "")
                                            cell.lblQuantity.text = String.getString(obj.quantity)
                                            self.getSummarySellerCartViewApi(supSellerId: self.supplementSellerId)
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
            }
            
             //MARK: increase Call Back
            cell.increaseCallBack = {
//                if self.sellerDetailPage?.active == true && self.sellerDetailPage?.documents?.workingDays?.contains(self.currentDay ?? "") == true {
//                    self.addToCartProductApi(itemId: "", stockId: "", itemQuantity: 1, type: 1, cartType: "bundle", bundleId: obj._id ?? "")
//                }else{
//                    self.showSimpleAlert(msg: "Supplement Seller is not accepting order today")
//                }
                self.addToCartProductApi(itemId: "", stockId: "", itemQuantity: 1, type: 1, cartType: "bundle", bundleId: obj._id ?? "")
            }
            
            //MARK: decrease Call Back
            cell.decreaseCallBack = {
                if obj.quantity == 1{
                    self.deleteSupplementCartApi(itemID: obj.bundleCartId ?? "", supplementType: "bundle")
                }else{
                    self.addToCartProductApi(itemId: "", stockId: "", itemQuantity: 1, type: 2, cartType: "bundle", bundleId: obj._id ?? "")
                }
            }
            return cell
        case SupplementProductsCollectionView:
            let obj = supplementProductList[indexPath.row]
            let cell = SupplementProductsCollectionView.dequeueReusableCell(withReuseIdentifier: "SupplementProductsCollectionCell", for: indexPath) as! SupplementProductsCollectionCell
            cell.lblProductName.text = obj.name
            cell.lblSize.text = String.getString(obj.stock?.first?.size) + " kg"
            cell.lblPrice.text = "KD " + String.getString(obj.stock?.first?.sellingPrice)
            cell.lblOriginalPrice.text = "KD " + String.getString(obj.stock?.first?.mrp)
            cell.imgProduct.sd_setImage(with: URL(string: String.getString(obj.images?.first ?? "")), placeholderImage: UIImage(named: "supplementsnew"), options: .highPriority, completed: nil)
            cell.btnAddToCart.isHidden = false
            
            if obj.quantity == 0{
                cell.viewQuantity.isHidden = true
            }else{
                cell.viewQuantity.isHidden = false
                cell.lblQuantity.text = String.getString(obj.quantity)
            }
            
            //MARK: Add to cart Call Back
            cell.addToCartCallBack = {
                if Global.shared.user?.mobileNumber != nil{
                        let vc = ProductSizePopUpVC.instantiate(fromAppStoryboard: .Supplement)
                        vc.stockList = obj.stock ?? []
                        vc.name = obj.name
                        vc.image = obj.images
                        vc.titleHeader = obj.name
                        
                        vc.addToCartProductCallBack = { stockID in
                            self.addToCartProductApi(itemId: obj._id ?? "", stockId: stockID, itemQuantity: 1, type: 1, cartType: "supplement", bundleId: "")
                        }
                        self.navigationController?.present(vc, animated: true)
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
                                    self.getSupplementProductApi(sellerID: self.supplementSellerId, type: self.productFilterType ?? "", search: "")
                                    cell.lblQuantity.text = String.getString(obj.quantity)
                                    self.getSummarySellerCartViewApi(supSellerId: self.supplementSellerId)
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
                                            self.getSupplementProductApi(sellerID: self.supplementSellerId, type: self.productFilterType ?? "", search: "")
                                            cell.lblQuantity.text = String.getString(obj.quantity)
                                            self.getSummarySellerCartViewApi(supSellerId: self.supplementSellerId)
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
            }
            
             //MARK: increase Call Back
            cell.increaseCallBack = {
//                if self.sellerDetailPage?.active == true && self.sellerDetailPage?.documents?.workingDays?.contains(self.currentDay ?? "") == true {
//                    let vc = ProductSizePopUpVC.instantiate(fromAppStoryboard: .Supplement)
//                    vc.stockList = obj.stock ?? []
//                    vc.name = obj.name
//                    vc.image = obj.image
//                    vc.titleHeader = obj.name
//                    vc.addToCartProductCallBack = { stockID in
//                        self.addToCartProductApi(itemId: obj._id ?? "", stockId: stockID, itemQuantity: 1, type: 1, cartType: "supplement", bundleId: "")
//                    }
//                    self.navigationController?.present(vc, animated: true)
//                }else{
//                    self.showSimpleAlert(msg: "Supplement Seller is not accepting order today")
//                }
                let vc = ProductSizePopUpVC.instantiate(fromAppStoryboard: .Supplement)
                vc.stockList = obj.stock ?? []
                vc.name = obj.name
                vc.image = obj.images
                vc.titleHeader = obj.name
                vc.addToCartProductCallBack = { stockID in
                    self.addToCartProductApi(itemId: obj._id ?? "", stockId: stockID, itemQuantity: 1, type: 1, cartType: "supplement", bundleId: "")
                }
                self.navigationController?.present(vc, animated: true)
            }
            
            //MARK: decrease Call Back
            cell.decreaseCallBack = {
                let vc = CustomiseOrderPopupVC.instantiate(fromAppStoryboard: .Home)
                vc.cameForm = 1
                vc.supplementId = obj._id ?? ""
                vc.confirmCallBack = {
                    self.getSupplementProductApi(sellerID: self.supplementSellerId, type: self.productFilterType ?? "", search: "")
                }
                self.navigationController?.present(vc, animated: true)
            }
            
            self.productsCollectionViewHeight.constant = SupplementProductsCollectionView.contentSize.height
            return cell
        default:
            break
        }
       return UICollectionViewCell()
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        switch collectionView {
        case bannerCollectionView:
           break
        case SupplementBundleCollectionView:
            let obj = supplementBundleList[indexPath.row]
            let vc = SupplementBundleVC.instantiate(fromAppStoryboard: .Supplement)
            vc.supBundleId = obj._id ?? ""
            vc.deliveryType = deliveryType
            vc.suppSellerId = supplementSellerId
            self.navigationController?.pushViewController(vc, animated: true)
        case SupplementProductsCollectionView:
            let obj = supplementProductList[indexPath.row]
            let vc = SupplementProductDetailPageVC.instantiate(fromAppStoryboard: .Supplement)
            vc.supplementID = obj._id ?? ""
            vc.productDetailPageType = 0
            vc.deliveryType = deliveryType
            self.navigationController?.pushViewController(vc, animated: true)
        default:
            break
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        switch collectionView {
        case bannerCollectionView:
            return bannerCollectionView.frame.size
        case SupplementBundleCollectionView:
            return SupplementBundleCollectionView.frame.size
        case SupplementProductsCollectionView:
             return CGSize(width: SupplementProductsCollectionView.layer.frame.width / 2 - 0, height: 220)
        default:
            break
        }
        return collectionView.frame.size
    }
}

//MARK: API Integration
extension SupplementDetailVC{
    private func getSupplementDetialPageApi(sellerID:String, longitude:Double, latitude:Double) {
        WebService.sharedInstance.getSupplementSellersDetailPage(sellerId: sellerID, long: longitude, lat: latitude) { data in
            self.sellerDetailPage = data
            self.setUpData()
            self.getSupplementBundleApi(sellerID: self.supplementSellerId , type: "")
            self.getBanner(sellerId: self.supplementSellerId)
            self.skeletonStopView()
        }
    }
    
    private func getSupplementBundleApi(sellerID:String, type:String) {
        WebService.sharedInstance.getSupplementBundle(sellerId: sellerID, type: type) { list in
            self.supplementBundleList = list
            self.SupplementBundleCollectionView.reloadData()
            self.getSupplementProductApi(sellerID: self.supplementSellerId, type: "", search: "")
            if list.count == 0{
                self.lblNoBundleFound.isHidden = false
                if self.isbundleFilterApplied == false{
                   self.btnBundleFilter.isUserInteractionEnabled = false
                }
            }else{
                self.viewBundle.isHidden = false
                self.viewBundleHeight.constant = 165
                self.lblNoBundleFound.isHidden = true
                self.btnBundleFilter.isUserInteractionEnabled = true
            }
        }
    }
    
    private func getSupplementProductApi(sellerID:String, type:String, search:String) {
        WebService.sharedInstance.getSupplementProduct(sellerId: sellerID, type: type, search: search) { list in
            self.supplementProductList = list
            self.SupplementProductsCollectionView.reloadData()
            self.lblNoProductFound.isHidden = list.count != 0
            if list.count == 0 {
                self.productsCollectionViewHeight.constant = 0
                if self.isProductFilterApplied == false{
                    self.btnSupplementFilter.isUserInteractionEnabled = false
                }
            }else{
                self.productsCollectionViewHeight.constant = 100
                self.btnSupplementFilter.isUserInteractionEnabled = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now()  + 0.1, execute: {
                if Global.shared.user?.mobileNumber != nil{
                    self.getSummarySellerCartViewApi(supSellerId: self.supplementSellerId)
                }
            })
        }
    }
    
    private func getBanner(sellerId:String) {
        WebService.sharedInstance.getSupplementBannerDetailPage(sellerId: sellerId){ list in
            self.arrBannerData = list
            let isBannerListEmpty = self.arrBannerData.isEmpty
            self.bannerCollectionHeight.constant = isBannerListEmpty ? 0 : 83
            self.bundleViewVerticalSpacing.constant = isBannerListEmpty ? 0 : 20
            self.bannerCollectionView.reloadData()
            self.pageControlConfigure()
        }
    }
    
    private func addToCartProductApi(itemId:String,stockId:String, itemQuantity:Int, type:Int, cartType:String, bundleId:String) {
        let param:[String:Any] = [APIKeys.itemId: itemId,
                                  APIKeys.stockId: stockId,
                                  APIKeys.bundleId:bundleId,
                                  APIKeys.quantity:itemQuantity,
                                  APIKeys.type:type,
                                  APIKeys.deliveryOption:deliveryType,
                                  APIKeys.cartType:cartType
        ]
        WebService.sharedInstance.addToCartSupplementProduct(dict: param) { add in
            self.addToCartProduct  = add
            self.getSupplementProductApi(sellerID: self.supplementSellerId, type: self.productFilterType ?? "", search: "")
            self.getSupplementBundleApi(sellerID: self.supplementSellerId , type: "")
        }
    }
    
    private func getSummarySellerCartViewApi(supSellerId:String) {
        WebService.sharedInstance.getSummarySellerCartView(supSellerId: supSellerId) { list in
            self.summarySellerCart = list
            self.viewCartDetail.isHidden = self.summarySellerCart?.totalItems == 0
            self.lblQuantityAndPrice.text = (self.summarySellerCart?.totalItems == 0) ? "" : "\(String.getString(list.totalItems)) items | KD \(String.getString(list.totalAmount))"
        }
    }
    
    private func addRemoveFavouriteSupplement(supSellerId:String, userId:String) {
        WebService.sharedInstance.supplementFavouriteAddRemove(supSellerId: supSellerId, userId: userId){ list in
            self.getSupplementDetialPageApi(sellerID: self.supplementSellerId, longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude)
        }
    }
    
    private func deleteSupplementCartApi(itemID:String, supplementType:String) {
        WebService.sharedInstance.deleteSupplementSingleCart(itemId: itemID, type: supplementType ) { list in
            self.getSupplementBundleApi(sellerID: self.supplementSellerId , type: "")
        }
    }
}

//MARK: Banner Collection View Cell
class SupplementBannerCollectionCell: UICollectionViewCell{
    @IBOutlet weak var viewBanner: UIView!
    
    @IBOutlet weak var imgDiscount: UIImageView!{
        didSet{
            imgDiscount.layer.cornerRadius = 24
        }
    }
    @IBOutlet weak var lblDiscountPercentage: UILabel!
    @IBOutlet weak var lblDescription: UILabel!
}

extension SupplementDetailVC{
    func getBannerCollectionLayout() -> UICollectionViewLayout {
        return UICollectionViewCompositionalLayout { (sec, env) -> NSCollectionLayoutSection? in
            let item = NSCollectionLayoutItem(layoutSize: .init(widthDimension: .fractionalWidth(1.0), heightDimension: .fractionalHeight(1.0)))
            let group = NSCollectionLayoutGroup.horizontal(layoutSize: .init(widthDimension: .fractionalWidth(1.0), heightDimension: .fractionalHeight(1.0)), subitems: [item])
            let sec = NSCollectionLayoutSection(group: group)
            sec.orthogonalScrollingBehavior = .groupPagingCentered
            sec.visibleItemsInvalidationHandler = { visibleItems, scrollOffset, environment in
                let pageWidth = environment.container.contentSize.width
                let currentPage = Int((scrollOffset.x / pageWidth).rounded())
                if self.pageController.numberOfPages >= Int.getInt(currentPage % self.arrBannerData.count) {
                    self.pageController.currentPage = Int.getInt(currentPage % self.arrBannerData.count)
                    self.currentIndex = Int.getInt(currentPage)
                }
            }
            return sec
        }
    }
    
    //MARK: Page Controller
    func pageControlConfigure(){
        self.pageController.currentPage = 0
        pageController.numberOfPages = arrBannerData.count
    }
    
    @objc func slideToNextPage() {
        if counter == arrBannerData.count {
            counter = 0
            let index = IndexPath.init(item: counter, section: 0)
            self.bannerCollectionView.scrollToItem(at: index, at: .centeredHorizontally, animated: false)
            counter = 1
        } else {
            let index = IndexPath.init(item: counter, section: 0)
            self.bannerCollectionView.scrollToItem(at: index, at: .centeredHorizontally, animated: true)
            counter = counter + 1
        }
    }
}
extension SupplementDetailVC: SkeletonCollectionViewDelegate, SkeletonCollectionViewDataSource {
    func collectionSkeletonView(_ skeletonView: UICollectionView, cellIdentifierForItemAt indexPath: IndexPath) -> SkeletonView.ReusableCellIdentifier {
        if skeletonView == SupplementBundleCollectionView {
            return "SupplementBundleCollectionCell"
        } else if skeletonView == SupplementProductsCollectionView {
            return "SupplementProductsCollectionCell"
        } else {
            fatalError("Unknown collection view")
        }
    }
}

// MARK: Skeleton View Functionality
extension SupplementDetailVC {
    private var skeletonableViews: [UIView] {
        return [
            SupplementBundleCollectionView,
            viewShare, viewBackButton, viewTopSearch, viewDeliveryDetail,
            viewDiscount, viewCartDetail, btnAddress, lblBundle, viewRestroImage,
            lblProduct, lblRating, lblRatingCount, imgStar, pageController, SupplementProductsCollectionView, viewDelivertTakeaway
        ]
    }

    private var skeletonableViewsWithCornerRadius: [(view: UIView, cornerRadius: CGFloat)] {
        return [
            (SupplementBundleCollectionView, 8),
            (viewShare, 16),
            (viewBackButton, 22),
            (viewTopSearch, 16),
            (viewDeliveryDetail, 8),
            (viewDiscount, 12),
            (viewCartDetail, 8),
            (btnAddress, 20),
            (lblBundle, 4),
            (lblProduct, 4),
            (lblRating, 4),
            (lblRatingCount, 4),
            (viewRestroImage, 4),
            (imgStar, 8),
            (pageController, 4),
            (SupplementProductsCollectionView, 10),
            (viewDelivertTakeaway, 13)
        ]
    }
    
    func skeletonStartView() {
        skeletonableViewsWithCornerRadius.forEach { entry in
            applySkeleton(to: entry.view, cornerRadius: entry.cornerRadius)
        }
    }
    
    func skeletonStopView() {
            self.stopAndHideSkeleton(for: self.skeletonableViews)
        self.SupplementBundleCollectionView.reloadData()
    }
  
    private func applySkeleton(to view: UIView, cornerRadius: CGFloat) {
        view.isSkeletonable = true
        view.layer.cornerRadius = cornerRadius
        view.layer.masksToBounds = true
        
        let gradientColor = UIColor(hexString: "#F7F7F7") // Base skeleton color
        view.showAnimatedGradientSkeleton(
            usingGradient: SkeletonGradient(baseColor: gradientColor),
            animation: nil,
            transition: .crossDissolve(0.25)
        )
    }
    /// Stops skeleton animation for a list of views.
    /// - Parameter views: The views to stop skeleton animation for.
    private func stopAndHideSkeleton(for views: [UIView]) {
        views.forEach { view in
            view.stopSkeletonAnimation()
            view.hideSkeleton(reloadDataAfter: true, transition: .crossDissolve(0.25))
        }
    }
}
