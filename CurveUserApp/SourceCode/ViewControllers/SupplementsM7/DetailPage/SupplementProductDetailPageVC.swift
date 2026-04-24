//
//  SupplementProductDetailPageVC.swift
//  CurveUserApp
//
//  Created by fluper on 26/12/24.
//

import UIKit
import Cosmos

class SupplementProductDetailPageVC: UIViewController {
    
    @IBOutlet weak var tblRatings: TableViewDynamicHeight!
    @IBOutlet weak var baseTopView: UIView!
    @IBOutlet weak var viewImage: UIView!
    @IBOutlet weak var baseScrollView: UIScrollView!{
        didSet{
            self.baseScrollView.delegate = self
        }
    }
    @IBOutlet weak var btnBack: CustomButton!
    @IBOutlet weak var quantityCollectionView: UICollectionView!
    @IBOutlet weak var imgProduct: UIImageView!
    @IBOutlet weak var lblProductType: UILabel!
    @IBOutlet weak var lblRating: UILabel!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var lblDescription: UILabel!
    @IBOutlet weak var btnAddItem: CustomButton!
    @IBOutlet weak var collectionViewHeight: NSLayoutConstraint!
    @IBOutlet weak var lblSelectQuantity: UILabel!
    @IBOutlet weak var viewAddItem: CustomView!
    @IBOutlet weak var viewCart: CustomView!
    @IBOutlet weak var lblQuantityAndPrice: UILabel!
    
    var selectedIndex = -1
    var supplementID = ""
    var supplementDetail:supplementProductModel?
    var productDetailPageType = 0
    var stockId = ""
    var stock: [String]? = []
    var deliveryType = 1
    var addToCartProduct:AddToCartSupplementProductModel?
    var selectedStockId = ""
    var summarySellerCart:summarySellerCartViewModel?
    var supplementSellerId = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.setUpUI()
        self.getSupplementProductDetailApi(supplementId: supplementID)
        
    }
    
    func setUpUIByAPI(){
        if productDetailPageType == 0{
            if supplementDetail?.quantity == 0{
                self.viewAddItem.isHidden = false
                self.viewCart.isHidden = true
            }else{
                self.viewAddItem.isHidden = true
                self.viewCart.isHidden = false
            }
        }
    }
    
    func setUpUI(){
        if productDetailPageType == 0{
            self.lblSelectQuantity.text = "Select Quantity".localiz()
            self.collectionViewHeight.constant = 59
            self.quantityCollectionView.isHidden = false
            self.lblSelectQuantity.textColor = UIColor(hexString: "#333333")
            self.viewAddItem.isHidden = false
        }else{
            self.lblSelectQuantity.text = "Quantity : 1 Kg".localiz()
            self.lblSelectQuantity.textColor = UIColor(hexString: "#9D9D9D")
            self.collectionViewHeight.constant = 0
            self.quantityCollectionView.isHidden = true
            self.viewAddItem.isHidden = true
            self.viewCart.isHidden = true
        }
    }
    
    func setUpData(){
        self.lblName.text = supplementDetail?.name
        self.lblDescription.text = supplementDetail?.description
        self.imgProduct.sd_setImage(with: URL(string: supplementDetail?.images?.first ?? ""), placeholderImage: UIImage(named: "supplementsnew"))
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let view1FrameInScrollView = viewImage.convert(viewImage.bounds, to: baseScrollView)
        let view2FrameInScrollView = baseTopView.convert(baseTopView.bounds, to: baseScrollView)
        if view1FrameInScrollView.maxY < view2FrameInScrollView.maxY {
            self.baseTopView.backgroundColor = UIColor(hexString: "#F7F7F7")
            self.btnBack.backgroundColor = .clear
        }else{
            self.baseTopView.backgroundColor = .clear
            self.btnBack.backgroundColor = UIColor(hexString: "0B0B0B").withAlphaComponent(0.1)
        }
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapAddItem(_ sender: UIButton) {
        if Global.shared.user?.mobileNumber != nil{
            if selectedIndex == -1{
                showSimpleAlert(msg: "Please select Quantity")
            }else{
                self.addToCartProductApi(itemId: supplementDetail?._id ?? "", stockId: selectedStockId, itemQuantity: 1, type: 1, cartType: "supplement")
            }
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
        
    
    @IBAction func btnTapViewCart(_ sender: UIButton) {
        let vc = SupplementsCartVC.instantiate(fromAppStoryboard: .Supplement)
        vc.cartId = summarySellerCart?._id ?? ""
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

//MARK: TableView Extension
extension SupplementProductDetailPageVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 10
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tblRatings.dequeueReusableCell(withIdentifier: "SupplementRatingTableCell", for: indexPath) as! SupplementRatingTableCell
        return cell
    }
}

//MARK: CollectionView Extension
extension SupplementProductDetailPageVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return supplementDetail?.stock?.count ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = quantityCollectionView.dequeueReusableCell(withReuseIdentifier: "SupplementQuantityCollectionCell", for: indexPath) as! SupplementQuantityCollectionCell
        let obj = supplementDetail?.stock?[indexPath.item]
        cell.lblPrice.text = "KD " + String.getString(obj?.sellingPrice)
        cell.lblSize.text = String.getString(obj?.size) + "Kg"
        
        if selectedIndex == indexPath.row{
            cell.lblSize.textColor = UIColor(hexString: "#33BD8C")
            cell.lblPrice.textColor = UIColor(hexString: "#33BD8C")
            cell.viewBg.backgroundColor = UIColor(hexString: "#F5FFFB")
            cell.viewBg.borderColor = UIColor(hexString: "#33BD8C")
            cell.viewBg.borderWidth = 2
        }else{
            cell.lblSize.textColor = UIColor(hexString: "#333333")
            cell.lblPrice.textColor = UIColor(hexString: "#333333")
            cell.viewBg.backgroundColor = UIColor(hexString: "#EEEEEE")
            cell.viewBg.borderColor = UIColor(hexString: "#333333")
            cell.viewBg.borderWidth = 1
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let obj = supplementDetail?.stock?[indexPath.item]
        self.selectedStockId = obj?._id ?? ""
        selectedIndex = indexPath.row
        self.quantityCollectionView.reloadData()
        if obj?.addedQuantity == 0{
            viewCart.isHidden = true
            viewAddItem.isHidden = false
        }else{
            viewCart.isHidden = false
            viewAddItem.isHidden = true
        }
    }
}

//MARK: API Integration
extension SupplementProductDetailPageVC{
    private func getSupplementProductDetailApi(supplementId: String) {
        WebService.sharedInstance.getSupplementProductDetail(supplementId: supplementId) { data in
            self.supplementDetail = data
            self.setUpData()
            self.quantityCollectionView.reloadData()
            self.setUpUIByAPI()
            self.supplementSellerId = data.supplementSeller ?? ""
            self.stock?.append(contentsOf: data.stock?.compactMap({ $0._id }) ?? [])
            if let stockList = self.stock, stockList.contains(self.stockId) {
                if let selectedStock = data.stock?.first(where: { $0._id == self.stockId }) {
                    self.lblSelectQuantity.text = "Quantity : \(selectedStock.size ?? 0 ) kg"
                } else {
                    self.lblSelectQuantity.text = "Size not available".localiz()
                }
            }
            if self.productDetailPageType == 0{
                if Global.shared.user?.mobileNumber != nil{
                    self.getSummarySellerCartViewApi(supSellerId: self.supplementSellerId)
                }
            }
        }
    }
    
    private func addToCartProductApi(itemId:String,stockId:String, itemQuantity:Int, type:Int,cartType:String ) {
        let param:[String:Any] = [APIKeys.itemId: itemId,
                                  APIKeys.stockId: stockId,
                                  APIKeys.quantity:itemQuantity,
                                  APIKeys.type:type,
                                  APIKeys.deliveryOption:deliveryType,
                                  APIKeys.cartType:cartType
        ]
        WebService.sharedInstance.addToCartSupplementProduct(dict: param) { add in
            self.addToCartProduct  = add
            self.getSupplementProductDetailApi(supplementId: self.supplementID)
        }
    }
    
    private func getSummarySellerCartViewApi(supSellerId:String) {
        WebService.sharedInstance.getSummarySellerCartView(supSellerId: supSellerId) { list in
            self.summarySellerCart = list
            self.lblQuantityAndPrice.text = (self.summarySellerCart?.totalItems == 0) ? "" : "\(String.getString(list.totalItems)) items | KD \(String.getString(list.totalAmount))"
        }
    }
}

class SupplementRatingTableCell: UITableViewCell{
    @IBOutlet weak var imgProduct: CustomImageView!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var viewRating: CosmosView!
    @IBOutlet weak var lblDescription: UILabel!
}

class SupplementQuantityCollectionCell: UICollectionViewCell{
    @IBOutlet weak var lblSize: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var viewBg: CustomView!
}
