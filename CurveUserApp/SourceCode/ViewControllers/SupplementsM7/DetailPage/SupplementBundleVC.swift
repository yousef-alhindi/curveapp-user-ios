//
//  SupplementBundleVC.swift
//  CurveUserApp
//
//  Created by fluper on 26/12/24.
//

import UIKit
import SDWebImage

class SupplementBundleVC: UIViewController {

    @IBOutlet weak var SupplementBundlesCollectionView: UICollectionView!
    @IBOutlet weak var collectionViewHeight: NSLayoutConstraint!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var lblDescription: UILabel!
    @IBOutlet weak var imgProduct: UIImageView!
    @IBOutlet weak var lblProductCount: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var viewCart: CustomView!
    @IBOutlet weak var btnAddBundle: UIButton!
    @IBOutlet weak var lblQuantityAndPrice: UILabel!
    @IBOutlet weak var btnSeeMore: UIButton!
    
    var bundleDetail:supplementBundleDetailModel?
    var supBundleId = ""
    var deliveryType:Int?
    var addToCartProduct:AddToCartSupplementProductModel?
    var summarySellerCart:summarySellerCartViewModel?
    var suppSellerId:String?
    var isExpanded = false
    var completeMessage = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUpCollectionView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.getSupplementBundleDetailApi(supBundleId: supBundleId)
    }
    
    //MARK: setUp collectionView
    func setUpCollectionView(){
        self.SupplementBundlesCollectionView.delegate = self
        self.SupplementBundlesCollectionView.dataSource = self
        self.SupplementBundlesCollectionView.register(SupplementProductsCollectionCell.nib, forCellWithReuseIdentifier: SupplementProductsCollectionCell.identifier)
    }
    //MARK: setUp data
    func setUpData(){
        self.lblName.text = bundleDetail?.name
        self.lblPrice.text = "KD " + String.getString(bundleDetail?.price)
     //   self.lblDescription.text = bundleDetail?.description
        
        self.completeMessage = bundleDetail?.description ?? ""
        self.lblProductCount.text = String.getString(bundleDetail?.products?.count)
        self.imgProduct.sd_setImage(with: URL(string: bundleDetail?.image ?? ""), placeholderImage: UIImage(named: "supplementsnew"))
        if bundleDetail?.quantity == 0{
            viewCart.isHidden = true
            btnAddBundle.isHidden = false
        }else{
            viewCart.isHidden = false
            btnAddBundle.isHidden = true
        }
        self.setThreeLinesOfMessage()
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapSeeMore(_ sender: UIButton) {
        isExpanded.toggle()
        if isExpanded {
            setCompleteMessage()
        } else {
            setThreeLinesOfMessage()
        }
    }
    
    @IBAction func btnTapAddBundle(_ sender: UIButton) {
        if Global.shared.user?.mobileNumber != nil{
            self.addToCartProductApi(itemId: "", stockId: "", itemQuantity: 1, type: 1, cartType: "bundle", bundleId: bundleDetail?._id ?? "")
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
                            self.getSummarySellerCartViewApi(supSellerId: self.suppSellerId ?? "")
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
                                    self.getSummarySellerCartViewApi(supSellerId: self.suppSellerId ?? "")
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
    
    @IBAction func btnTapViewCart(_ sender: UIButton) {
        let vc = SupplementsCartVC.instantiate(fromAppStoryboard: .Supplement)
        vc.cartId = summarySellerCart?._id ?? ""
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

extension SupplementBundleVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return bundleDetail?.products?.count ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let obj = bundleDetail?.products?[indexPath.row]
            let cell = SupplementBundlesCollectionView.dequeueReusableCell(withReuseIdentifier: "SupplementProductsCollectionCell", for: indexPath) as! SupplementProductsCollectionCell
        cell.btnAddToCart.isHidden = true
        cell.viewQuantity.isHidden = true
        cell.lblProductName.text = obj?.data?.name
        cell.lblPrice.text = "KD " + String.getString(obj?.data?.stock?.sellingPrice)
        cell.lblOriginalPrice.text = "KD " + String.getString(obj?.data?.stock?.mrp)
        cell.lblSize.text = String.getString(obj?.data?.stock?.size) + " kg"
        cell.imgProduct.sd_setImage(with: URL(string: obj?.data?.images?.first ?? ""), placeholderImage: UIImage(named: "supplementsnew"))
        self.collectionViewHeight.constant = SupplementBundlesCollectionView.contentSize.height
            return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let obj = bundleDetail?.products?[indexPath.row]
        let vc = SupplementProductDetailPageVC.instantiate(fromAppStoryboard: .Supplement)
        vc.productDetailPageType = 1
        vc.supplementID = obj?._id ?? ""
        vc.stockId = obj?.stockId ?? ""
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
            return CGSize(width: SupplementBundlesCollectionView.layer.frame.width / 2 - 0, height: 220)
        
    }
}
//MARK: API Integration
extension SupplementBundleVC{
    private func getSupplementBundleDetailApi(supBundleId:String) {
        WebService.sharedInstance.getSupplementBundleDetailPage(supBundleID: supBundleId) { list in
            self.bundleDetail = list
            self.setUpData()
            self.SupplementBundlesCollectionView.reloadData()
            if Global.shared.user?.mobileNumber != nil{
                self.getSummarySellerCartViewApi(supSellerId: self.suppSellerId ?? "")
            }
        }
    }
    
    private func addToCartProductApi(itemId:String,stockId:String, itemQuantity:Int, type:Int, cartType:String, bundleId:String) {
        let param:[String:Any] = [APIKeys.itemId: itemId,
                                  APIKeys.stockId: stockId,
                                  APIKeys.bundleId:bundleId,
                                  APIKeys.quantity:itemQuantity,
                                  APIKeys.type:type,
                                  APIKeys.deliveryOption:deliveryType ?? 1,
                                  APIKeys.cartType:cartType
        ]
        WebService.sharedInstance.addToCartSupplementProduct(dict: param) { add in
            self.addToCartProduct  = add
            self.getSummarySellerCartViewApi(supSellerId: self.suppSellerId ?? "")
        }
    }
    
    private func getSummarySellerCartViewApi(supSellerId:String) {
        WebService.sharedInstance.getSummarySellerCartView(supSellerId: supSellerId) { list in
            self.summarySellerCart = list
            self.viewCart.isHidden = self.summarySellerCart?.totalItems == 0
            self.lblQuantityAndPrice.text = (self.summarySellerCart?.totalItems == 0) ? "" : "\(String.getString(list.totalItems)) items | KD \(String.getString(list.totalAmount))"
        }
    }
}
extension SupplementBundleVC{
    func setThreeLinesOfMessage() {
        let maxCharacterCount = 100// Adjust this based on your requirement
        let truncatedMessage = truncateMessage(completeMessage, to: maxCharacterCount)
        lblDescription.text = truncatedMessage
        if truncatedMessage.count < 100{
            self.btnSeeMore.isHidden = true
        }else{
            self.btnSeeMore.isHidden = false
        }
    }
    
    func setCompleteMessage() {
        lblDescription.text = completeMessage
    }
    
    func truncateMessage(_ message: String, to count: Int) -> String {
        guard message.count > count else {
            return message
        }
        let endIndex = message.index(message.startIndex, offsetBy: count)
        return String(message[..<endIndex]) + "..."
    }
}
