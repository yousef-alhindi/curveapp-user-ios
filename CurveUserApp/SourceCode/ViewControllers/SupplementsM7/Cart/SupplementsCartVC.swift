//
//  SupplementsCartVC.swift
//  CurveUserApp
//
//  Created by fluper on 18/12/24.
//

import UIKit

class SupplementsCartVC: UIViewController {
    
    @IBOutlet weak var tblCart: TableViewDynamicHeight!
    @IBOutlet weak var mustTryCollectionView: UICollectionView!
    @IBOutlet weak var lblTotalAmount: UILabel!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var lblYouMustTry: UILabel!
    
    var cartId = ""
    var cartList:supplementSingleCartListModel?
    var addToCartProduct:AddToCartSupplementProductModel?
    var deliveryType:Int?
    var mustTryList:[supplementProductModel] = []
    var supplementCount:Int?
    var bundleCount:Int?
    var productCount:Int?
    var supplentSellerId:String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.reloadXibs()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.getSupplementCartApi(cartId: cartId)
    }
    
    func setUpData(){
        self.lblName.text = cartList?.supplementSeller?.name
        self.lblTotalAmount.text = "KD " + String.getString(cartList?.totalAmount)
    }
    
    //MARK: Reload Xibs
    func reloadXibs(){
        self.mustTryCollectionView.register(MustTrySupplementCollectionCell.nib, forCellWithReuseIdentifier: MustTrySupplementCollectionCell.identifier)
        self.tblCart.register(SupplementsCartTableCell.nib, forCellReuseIdentifier: SupplementsCartTableCell.identifier)
    }
    
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapAddItems(_ sender: UIButton) {
        let vc = SupplementDetailVC.instantiate(fromAppStoryboard: .Supplement)
        vc.supplementSellerId = cartList?.supplementSeller?._id ?? ""
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapCheckout(_ sender: UIButton) {
        let vc = CheckoutVC.instantiate(fromAppStoryboard: .Checkout)
        vc.checkoutScreenType = 1
        vc.cartID = cartId
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

//MARK: tableView Methods
extension SupplementsCartVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0{
            return cartList?.supplements?.count ?? 0
        }else if section == 1{
            return cartList?.bundles?.count ?? 0
        }
        return 0
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tblCart.dequeueReusableCell(withIdentifier: "SupplementsCartTableCell", for: indexPath) as! SupplementsCartTableCell
        if indexPath.section == 0 {
            let obj = cartList?.supplements?[indexPath.row]
            cell.lblItemName.text = obj?.data?.name
//            cell.lblPrice.text = "KD " + String.getString(obj?.data?.stock?.sellingPrice)
            let price = obj?.data?.stock?.sellingPrice ?? 0.0
            let quantity = obj?.quantity ?? 0
            let totalPrice = price * Double(quantity)
            cell.lblPrice.text = String(format: "KD %.2f", totalPrice)
            cell.lblOriginalPrice.text = "KD " + String.getString(obj?.data?.stock?.mrp)
//            cell.lblWeight.text = String.getString(obj?.data?.stock?.size) + " kg"
            cell.lblQuantity.text = String.getString(obj?.quantity)
            cell.lblQuan.text = "Qty: \(String.getString(obj?.quantity))"
            let size = obj?.data?.stock?.size ?? 0
            let totalWeight = size * quantity
            cell.lblWeight.text = "\(totalWeight) kg"
            cell.lblCut.isHidden = false
            cell.lblPrice.isHidden = false
            cell.lblOriginalPrice.font = UIFont(name: "Montserrat-Regular", size: 12)
            cell.imgItem.sd_setImage(with: URL(string: String.getString(obj?.data?.images?.first)), placeholderImage: UIImage(named: "supplementsnew"), options: .highPriority, completed: nil)
            cell.viewQuantity.isHidden = false
            cell.lblQuan.isHidden = false
            cell.constraintWidthViewQuan.constant = 60
            //MARK: Increase CallBack
            cell.increaseCallBack = {
                self.addToCartProductApi(itemId: obj?.itemId ?? "", stockId: obj?.stockId ?? "", itemQuantity: 1, type: 1, cartType: "supplement", bundleId: "")
            }
            
            //MARK: Decrease CallBack
            cell.decreaseCallBack = {
                if obj?.quantity == 1{
                    if self.cartList?.supplements?.count == 1 {
                        self.deleteSupplementCartApi(itemID: obj?._id ?? "", supplementType: "supplement")
                        if self.supplementCount == 1{
                            self.twoControllerBack()
                        }else{
                            self.getSupplementCartApi(cartId: self.cartId)
                        }
                    }else{
                        self.deleteSupplementCartApi(itemID: obj?._id ?? "", supplementType: "supplement")
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1){
                            self.getSupplementCartApi(cartId: self.cartId)
                        }
                    }
                }else{
                    self.addToCartProductApi(itemId: obj?.itemId ?? "", stockId: obj?.stockId ?? "", itemQuantity: 1, type: 2, cartType: "supplement", bundleId: "")
                }
            }
        }else if indexPath.section == 1{
            let obj1 = cartList?.bundles?[indexPath.row]
            cell.lblItemName.text = obj1?.data?.name
            cell.lblWeight.text = String.getString(obj1?.data?.products?.count) + " Product".localiz()
            cell.lblQuantity.text = String.getString(obj1?.quantity)
            cell.lblQuan.text = "Qty: \(String.getString(obj1?.quantity))"
            // cell.lblPrice.text = "KD " + String.getString(obj1?.data?.price)
            cell.lblOriginalPrice.text = "KD " + String.getString(obj1?.data?.price)
            cell.lblOriginalPrice.textColor = UIColor(hexString: "#333333")
            cell.lblOriginalPrice.font = UIFont(name: "Montserrat-Bold", size: 12)
            cell.lblCut.isHidden = true
            cell.lblPrice.isHidden = true
            cell.imgItem.sd_setImage(with: URL(string: String.getString(obj1?.data?.image)), placeholderImage: UIImage(named: "supplementsnew"), options: .highPriority, completed: nil)
            cell.viewQuantity.isHidden = false
            cell.lblQuan.isHidden = true
            cell.constraintWidthViewQuan.constant = 60
            //MARK: Increase CallBack
            cell.increaseCallBack = {
                self.addToCartProductApi(itemId: "", stockId: "", itemQuantity: 1, type: 1, cartType: "bundle", bundleId: obj1?.bundleId ?? "")
            }
            //MARK: Decrease CallBack
            cell.decreaseCallBack = {
                if obj1?.quantity == 1{
                    if self.cartList?.bundles?.count == 1 {
                        self.deleteSupplementCartApi(itemID: obj1?._id ?? "", supplementType: "bundle")
                        if self.supplementCount == 1{
                            self.twoControllerBack()
                        }else{
                            self.getSupplementCartApi(cartId: self.cartId)
                        }
                    }else{
                        self.deleteSupplementCartApi(itemID: obj1?._id ?? "", supplementType: "bundle")
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1){
                            self.getSupplementCartApi(cartId: self.cartId)
                        }
                    }
                }else{
                    self.addToCartProductApi(itemId: "", stockId: "", itemQuantity: 1, type: 2, cartType: "bundle", bundleId: obj1?.bundleId ?? "")
                }
            }
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}

//MARK: collectionView Methods
extension SupplementsCartVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return mustTryList.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let obj = mustTryList[indexPath.row]
        let cell = mustTryCollectionView.dequeueReusableCell(withReuseIdentifier: "MustTrySupplementCollectionCell", for: indexPath) as! MustTrySupplementCollectionCell
        cell.lblItemName.text = obj.name
        cell.lblQuantityAndPrice.text = String.getString(obj.stock?.first?.size) + "kg  |  KD " + String.getString(obj.stock?.first?.sellingPrice)
        cell.addToCartCallBack = {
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
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let obj = mustTryList[indexPath.row]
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
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: mustTryCollectionView.layer.frame.width / 2.1 - 10, height: 225)
    }
}

//MARK: API Integration
extension SupplementsCartVC{
    private func getSupplementCartApi(cartId:String) {
        WebService.sharedInstance.getSupplementsingleCartViewList(cartID: cartId) { list in
            self.cartList = list
            self.setUpData()
            self.tblCart.reloadData()
            self.bundleCount = list.bundles?.count
            self.productCount = list.supplements?.count
            self.supplementCount = (self.bundleCount ?? 0) + (self.productCount ?? 0)
            self.supplentSellerId = list.supplementSeller?._id ?? ""
            self.getSupplementmustTryItemsApi(supSellerId: self.supplentSellerId ?? "", userId: Global.shared.user?.Id ?? "")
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
            self.getSupplementCartApi(cartId: self.cartId)
            self.getSupplementmustTryItemsApi(supSellerId: self.supplentSellerId ?? "", userId: Global.shared.user?.Id ?? "")
        }
    }
    
    private func getSupplementmustTryItemsApi(supSellerId:String, userId:String) {
        WebService.sharedInstance.getSupplementMustTryItemsList(supSellerId: supSellerId, userId: userId) { list in
            self.mustTryList = list
            if list.count == 0{
                self.lblYouMustTry.isHidden = true
            }else{
                self.lblYouMustTry.isHidden = false
            }
            self.mustTryCollectionView.reloadData()
        }
    }
    
    private func deleteSupplementCartApi(itemID:String, supplementType:String) {
        WebService.sharedInstance.deleteSupplementSingleCart(itemId: itemID, type: supplementType ) { list in
        }
    }
}
