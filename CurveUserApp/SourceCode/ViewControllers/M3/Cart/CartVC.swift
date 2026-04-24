//
//  CartVC.swift
//  CurveUserApp
//
//  Created by fluper on 16/05/24.
//

import UIKit

class CartVC: UIViewController {
    
    //MARK: outlets
    @IBOutlet weak var lblLocation: UILabel!
    @IBOutlet weak var cartTableView: TableViewDynamicHeight!
    @IBOutlet weak var mustTryCollectionView: UICollectionView!
    @IBOutlet weak var lblTotalAmount: UILabel!
    @IBOutlet weak var lblRestroName: UILabel!
    @IBOutlet weak var txtAddInstruction: UITextField!
    @IBOutlet weak var btnCheckoutBg: CustomButton!
    
    //MARK: variables
    var restroID:String?
    var cartList: GetAllCartListModel?
    var addToCart: addToCartDataModel?
    var updateCart: addToCartDataModel?
    var customIzationArray:[String]?
    var itemInstruction:String?
    var selectedDishQuantity:Int?
    var customzationName:[String]? = []
    var suggestedItem : [suggestedItemsModel]?
    var cartId:String?
    var instruction = ""
    var menuItemId = ""
    var currentDay:String?
    var colorCode:String?
    
    //MARK: life Cycle
    override func viewDidLoad() {
        super.viewDidLoad()
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE" // Full name of the day (e.g., Monday, Tuesday)
        currentDay = dateFormatter.string(from: Date())
        self.reloadXibs()
        btnCheckoutBg.backgroundColor = UIColor(hexString: colorCode ?? "")
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.lblLocation.text = LocationManager.sharedInstance.currentLocation
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1, execute: {
            self.getCartList(restaurantID: self.restroID ?? "")
        })
    }
    
    //MARK: functions
    func SetUpData(){
        self.lblTotalAmount.text = "KD " + String.getString(cartList?.amount)
        self.lblRestroName.text = cartList?.restaurant?.resName
        self.getSuggestedItemApi(restaurantID: self.restroID ?? "", userId: Global.shared.user?.Id ?? "")
    }
    
    func reloadXibs(){
        self.mustTryCollectionView.register(YouMustTryCollectionCell.nib, forCellWithReuseIdentifier: YouMustTryCollectionCell.identifier)
        self.cartTableView.register(CartTableCell.nib, forCellReuseIdentifier: CartTableCell.identifier)
    }
  
    //MARK: button Actions
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapSelectLocation(_ sender: UIButton) {
    }
    
    @IBAction func btnTapAddItems(_ sender: UIButton) {
        let vc = DetailPageVC.instantiate(fromAppStoryboard: .Home)
        vc.restroID = restroID
        vc.colorCode = colorCode
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapCheckout(_ sender: UIButton) {
        if self.cartList?.restaurant?.active == true && self.cartList?.restaurant?.documents?.workingDays?.contains(self.currentDay ?? "") == true {
            let vc = CheckoutVC.instantiate(fromAppStoryboard: .Checkout)
            vc.restId = cartList?.restaurant?._id
            vc.suggestion = self.txtAddInstruction.text ?? ""
            vc.restroCartId = cartId
            vc.checkoutScreenType = 0
            self.navigationController?.pushViewController(vc, animated: true)
        }else{
            self.showSimpleAlert(msg: "Restaurant is not accepting order today")
        }
    }
}

//MARK: tableView Extension
extension CartVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return cartList?.items.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = cartTableView.dequeueReusableCell(withIdentifier: "CartTableCell", for: indexPath) as! CartTableCell
        let obj = cartList?.items[indexPath.row]
        cell.btnDecreaseImg.tintImage(with: colorCode ?? "")
        cell.btnIncreaseImg.tintImage(with: colorCode ?? "")
        cell.lblCustomizedName.isHidden = true
        cell.lblDishName.text = obj?.itemDetails?.name
        cell.lblQuantity.text = String.getString(obj?.quantity)
        cell.imgDish.sd_setImage(with: URL(string: String.getString(obj?.itemDetails?.image)), placeholderImage: nil, options: .highPriority, completed: nil)
        cell.imgDish.layer.cornerRadius = 6
        cell.lblDishPrice.text =  "KD " + String.getString(obj?.amount)
        cell.lblInstruction.text = obj?.instructions
        if let customizationDetails = obj?.customizeDetails {
            let customizationNames = customizationDetails.compactMap { $0.name }
            self.customzationName = customizationNames  // Append to customzationName array
            cell.lblCustomizedName.text = customizationNames.joined(separator: ", ")
        } else {
            cell.lblCustomizedName.text = ""
        }
        
        //Hide customize button
        if let customize = obj?.customize, !customize.isEmpty || obj?.instructions != ""{
            cell.btnCustomize.isHidden = false
            cell.heightBtn.constant = 16
        } else {
            cell.btnCustomize.isHidden = true
            cell.heightBtn.constant = 0
        }

        cell.CustomizeCallBack = {
            if self.cartList?.restaurant?.active == true && self.cartList?.restaurant?.documents?.workingDays?.contains(self.currentDay ?? "") == true {
                let vc = CustomizationsVC.instantiate(fromAppStoryboard: .Home)
                vc.modalTransitionStyle = .crossDissolve
                vc.modalPresentationStyle = .overFullScreen
                vc.itemId = obj?.itemID ?? ""
                vc.customItemIdArray1 = obj?.customize ?? []
                vc.instruction = obj?.instructions ?? ""
                vc.colorCode = self.colorCode
                vc.addToCartCallBack = { itemID, customizationItemId, instruction in
                    self.customIzationArray = customizationItemId
                    self.updateCustomItemApi(cartId: self.cartId ?? "", itemId: obj?.itemID ?? "", customItem: customizationItemId, customizationId: obj?._id ?? "", instructions: instruction)
                }
                self.navigationController?.present(vc, animated: true)
            }else{
                self.showSimpleAlert(msg: "Restaurant is not accepting order today")
            }
           
        }
        
        cell.addCallBack = {
            if self.cartList?.restaurant?.active == true{
                self.customIzationArray = obj?.customize
                self.itemInstruction = obj?.instructions
                self.addToCartApi(itemId: obj?.itemID ?? "", itemQuantity: 1, customItem: self.customIzationArray ?? [], instruction: self.itemInstruction ?? "", type: 1 )
                cell.lblQuantity.text = String.getString(Int.getInt(cell.lblQuantity.text) + 1)
            }else{
                self.showSimpleAlert(msg: "Restaurant is not accepting order today".localiz())
            }
           
        }
        
        cell.removeCallBack = {
            guard let presentValue = Int(cell.lblQuantity.text ?? "") else { return }
            if presentValue > 1 {
                let newValue = presentValue - 1
                cell.lblQuantity.text = String(newValue)
                self.selectedDishQuantity = newValue
                self.customIzationArray = obj?.customize
                self.itemInstruction = obj?.instructions
                self.addToCartApi(itemId: obj?.itemID ?? "", itemQuantity: 1, customItem: self.customIzationArray ?? [], instruction: self.itemInstruction ?? "", type: 2 )
            }else{
                if self.cartList?.items.count ?? 0 == 1 {
                    self.deleteCartApi(itemID:obj?._id ?? "")
                    self.twoControllerBack()
                }else{
                    self.deleteCartApi(itemID:obj?._id ?? "")
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2){
                        self.getCartList(restaurantID: self.restroID ?? "")
                    }
                }
            }
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}
//MARK: collectionView Extension

extension CartVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return suggestedItem?.count ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let obj = suggestedItem?[indexPath.row]
        let cell = mustTryCollectionView.dequeueReusableCell(withReuseIdentifier: "YouMustTryCollectionCell", for: indexPath) as! YouMustTryCollectionCell
        cell.btnAddImg.tintImage(with: colorCode ?? "")
        cell.btnDecreaseImg.tintImage(with: colorCode ?? "")
        cell.btnIncreaseImg.tintImage(with: colorCode ?? "")
        cell.lblDishName.text = obj?.name
        cell.lblPrice.text = "KD " + String.getString(obj?.price)
        cell.imgDish.sd_setImage(with: URL(string: String.getString(obj?.image)), placeholderImage: nil, options: .highPriority, completed: nil)
        cell.imgDish.layer.cornerRadius = 9
        cell.imgDish.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        cell.viewQuantity.isHidden = true
        if obj?.quantity == 0{
            cell.viewQuantity.isHidden = true
        }else{
            cell.viewQuantity.isHidden = false
            cell.lblQuantity.text = String.getString(obj?.quantity)
        }
        
        if obj?.itemType == 1{
            cell.imgDishType.image = UIImage(named: "veg")
        }else{
            cell.imgDishType.image = UIImage(named: "non_veg")
        }
        
        //MARK: add to cart call back
        cell.addToCartCallBack = {
            if self.cartList?.restaurant?.active == true && self.cartList?.restaurant?.documents?.workingDays?.contains(self.currentDay ?? "") == true {
                let vc = CustomizationsVC.instantiate(fromAppStoryboard: .Home)
                vc.itemId = obj?._id ?? ""
                vc.colorCode = self.colorCode
                vc.addToCartCallBack = { getMenuId , customIdArray, itemInstruction in
                    self.customIzationArray = customIdArray
                    self.instruction = itemInstruction
                    self.menuItemId = getMenuId ?? ""
                    if obj?.quantity != 1{
                        self.addToCartApi(itemId: obj?._id ?? "", itemQuantity: 1, customItem: self.customIzationArray ?? [], instruction: self.instruction, type: 1)
                        cell.lblQuantity.text = "1"
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2){
                            self.getCartList(restaurantID: self.restroID ?? "")
                        }
                    }else{
                        self.addToCartApi(itemId: obj?._id ?? "", itemQuantity: 1, customItem: self.customIzationArray ?? [], instruction: self.instruction, type: 1)
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2){
                            self.getCartList(restaurantID: self.restroID ?? "")
                        }
                    }
                    self.getCartList(restaurantID: self.restroID ?? "")
                    if getMenuId == obj?._id{
                        cell.viewQuantity.isHidden = false
                    }else{
                        cell.viewQuantity.isHidden = true
                    }
                }
                self.navigationController?.present(vc, animated: true)
            }else{
                self.showSimpleAlert(msg: "Restaurant is not accepting order today")
            }
           
        }
        //MARK: increase call back
        cell.increaseCallBack = {
            let vc = CustomizationsVC.instantiate(fromAppStoryboard: .Home)
            vc.itemId = obj?._id ?? ""
            vc.colorCode = self.colorCode
            vc.addToCartCallBack = { getMenuId , customIdArray, itemInstruction in
                self.customIzationArray = customIdArray
                self.instruction = itemInstruction
                self.menuItemId = getMenuId ?? ""
                self.addToCartApi(itemId: obj?._id ?? "", itemQuantity: 1, customItem: self.customIzationArray ?? [], instruction: self.instruction, type: 1)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1){
                        cell.lblQuantity.text = String.getString(obj?.quantity)
                        self.getCartList(restaurantID: self.restroID ?? "")
                    }
                self.getCartList(restaurantID: self.restroID ?? "")
                if getMenuId == obj?._id{
                    cell.viewQuantity.isHidden = false
                }else{
                    cell.viewQuantity.isHidden = true
                }
            }
            self.navigationController?.present(vc, animated: true)
        }
        //MARK: decrease call back
        cell.decreaseCallBack = {
            let vc = CustomiseOrderPopupVC.instantiate(fromAppStoryboard: .Home)
            vc.itemID = obj?._id
            vc.cameForm = 0
            vc.confirmCallBack = {
                self.getCartList(restaurantID: self.restroID ?? "")
            }
            self.navigationController?.present(vc, animated: true)
        }
        
        return cell
    }
    
//    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
//        let obj = suggestedItem?[indexPath.row]
//        let cell = mustTryCollectionView.dequeueReusableCell(withReuseIdentifier: "YouMustTryCollectionCell", for: indexPath) as! YouMustTryCollectionCell
//        let vc = CustomizationsVC.instantiate(fromAppStoryboard: .Home)
//        vc.itemId = obj?._id ?? ""
//        vc.colorCode = self.colorCode
//        vc.addToCartCallBack = { getMenuId , customIdArray, itemInstruction in
//            self.customIzationArray = customIdArray
//            self.menuItemId = getMenuId ?? ""
//            self.addToCartApi(itemId: obj?._id ?? "", itemQuantity: 1, customItem: self.customIzationArray ?? [], instruction: itemInstruction, type: 1)
//            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1){
//                self.getCartList(restaurantID: self.restroID ?? "")
//                cell.lblQuantity.text = String.getString(obj?.quantity)
//               
//            }
//            self.getCartList(restaurantID: self.restroID ?? "")
//            if getMenuId == obj?._id{
//                cell.viewQuantity.isHidden = false
//            }else{
//                cell.viewQuantity.isHidden = true
//            }
//        }
//        self.navigationController?.present(vc, animated: true)
//    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {

        let obj = suggestedItem?[indexPath.row]

        guard let cell = collectionView.cellForItem(at: indexPath) as? YouMustTryCollectionCell else {
            return
        }

        let vc = CustomizationsVC.instantiate(fromAppStoryboard: .Home)
        vc.itemId = obj?._id ?? ""
        vc.colorCode = self.colorCode

        vc.addToCartCallBack = { getMenuId , customIdArray, itemInstruction in
            self.customIzationArray = customIdArray
            self.menuItemId = getMenuId ?? ""

            self.addToCartApi(
                itemId: obj?._id ?? "",
                itemQuantity: 1,
                customItem: self.customIzationArray ?? [],
                instruction: itemInstruction,
                type: 1
            )

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.getCartList(restaurantID: self.restroID ?? "")
                cell.lblQuantity.text = String.getString(obj?.quantity)
            }

            cell.viewQuantity.isHidden = (getMenuId != obj?._id)
        }

        self.navigationController?.present(vc, animated: true)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: mustTryCollectionView.layer.frame.width / 2.3 - 10, height: 215)
    }
}
//MARK: Api Integration
extension CartVC{
    private func getCartList(restaurantID:String) {
        WebService.sharedInstance.getOneRestroCartList(restaurantId: restaurantID) { list in
            self.cartList = list
            self.SetUpData()
            self.cartTableView.reloadData()
        }
    }
    
    private func getSuggestedItemApi(restaurantID:String, userId:String) {
        WebService.sharedInstance.getMustTryItem(restaurantId: restaurantID, userId: userId) { list in
            self.suggestedItem = list
            self.mustTryCollectionView.reloadData()
        }
    }
    
    private func addToCartApi(itemId:String, itemQuantity:Int, customItem:[String], instruction:String, type:Int) {
        let param:[String:Any] = [APIKeys.itemId: itemId,
                                  APIKeys.quantity: itemQuantity,
                                  APIKeys.customize:customItem,
                                  APIKeys.instructions:instruction,
                                  APIKeys.type:type
        ]
        WebService.sharedInstance.addToCart(dict: param) { add in
            self.addToCart  = add
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2){
                self.getCartList(restaurantID: self.restroID ?? "")
                self.getSuggestedItemApi(restaurantID: self.restroID ?? "", userId: Global.shared.user?.Id ?? "")            }
        }
    }
    
    private func updateCustomItemApi(cartId:String, itemId:String, customItem:[String], customizationId:String, instructions:String) {
        let param:[String:Any] = [APIKeys.itemId: itemId,
                                  "cartId": cartId,
                                  APIKeys.customize:customItem,
                                  APIKeys.instructions:instructions,
                                  "customizationId":customizationId
        ]
        WebService.sharedInstance.updateCustomItem(dict: param) { add in
            self.updateCart  = add
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2){
                self.getCartList(restaurantID: self.restroID ?? "")
            }
        }
    }
    
    private func addToCartWithCustomizationApi(itemId:String, itemQuantity:Int, customItem:[String]) {
        let param:[String:Any] = [APIKeys.itemId: itemId,
                                  APIKeys.quantity: itemQuantity,
                                  APIKeys.customize:customItem
        ]
        WebService.sharedInstance.addToCustomCart(dict: param) { add in
            self.addToCart  = add
            self.getCartList(restaurantID: self.restroID ?? "")
        }
    }
    
    private func deleteCartApi(itemID:String) {
        WebService.sharedInstance.deleteCart(itemId: itemID ) { list in
            
        }
    }
}


