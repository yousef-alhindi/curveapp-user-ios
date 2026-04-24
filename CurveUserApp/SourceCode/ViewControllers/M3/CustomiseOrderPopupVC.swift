//
//  CustomiseOrderPopupVC.swift
//  CurveUserApp
//
//  Created by shweta singh on 05/09/24.
//

import UIKit
import SDWebImage

class CustomiseOrderPopupVC: UIViewController {
    
    @IBOutlet weak var tblCustomiseOrder: UITableView!
    @IBOutlet weak var viewTop: UIView!{
        didSet{
            self.viewTop.layer.cornerRadius = 30
            self.viewTop.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        }
    }
    @IBOutlet var dismissView: UIView!
    
    var itemListArr:[Item] = []
    var itemID:String?
    var restroID:String?
    var customzationName:[String]? = []
    var confirmCallBack:(()->())?
    var addToCart: addToCartDataModel?
    var customIzationArray:[String]?
    var itemInstruction:String?
    var selectedDishQuantity:Int?
    var cameForm = 0
    var addToCartProduct:AddToCartSupplementProductModel?
    var deliveryType = 1
    var SingleSupplement:supplementProductModel?
    var supplementId = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupGesture()
        self.reloadXibs()
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissViewTapped))
                dismissView.addGestureRecognizer(tapGesture)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        cameForm == 0 ? self.getSingleItemAddedListApi(itemID: itemID ?? "", restroId: restroID ?? "") : self.getSingleSupplementItemAddedListApi(supID: supplementId)
    }
    
    func reloadXibs(){
        self.tblCustomiseOrder.delegate = self
        self.tblCustomiseOrder.dataSource = self
        self.tblCustomiseOrder.register(CartTableCell.nib, forCellReuseIdentifier: CartTableCell.identifier)
    }
    
    @IBAction func btnTapDismiss(_ sender: UIButton) {
        self.dismiss(animated: true, completion: {
            self.confirmCallBack?()
        })
    }
    
    @IBAction func btnTapConfirm(_ sender: UIButton) {
        self.dismiss(animated: true, completion: {
            self.confirmCallBack?()
        })
    }
    
    //MARK: Custom function to dismiss view when tap on dismissView (background view)
        @objc func dismissViewTapped() {
            self.dismiss(animated: true, completion: nil)
        }
}

extension CustomiseOrderPopupVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if cameForm == 0{
            return itemListArr.count
        }else if cameForm == 1{
            return SingleSupplement?.stock?.count ?? 0
        }
        return 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if cameForm == 0{
            let obj = itemListArr[indexPath.row]
            let cell = tblCustomiseOrder.dequeueReusableCell(withIdentifier: "CartTableCell", for: indexPath) as! CartTableCell
            cell.imgDish.sd_setImage(with: URL(string: String.getString(obj.itemDetails?.image)), placeholderImage: nil, options: .highPriority, completed: nil)
            cell.lblCustomizedName.isHidden = false
            cell.imgDish.layer.cornerRadius = 6
            cell.btnCustomize.isHidden = true
            cell.heightBtn.constant = 0
            cell.lblDishPrice.text =  "KD " + String.getString(obj.amount)
            cell.lblDishName.text = obj.itemDetails?.name
            cell.lblQuantity.text = String.getString(obj.quantity)
            cell.lblInstruction.text = obj.instructions
            if let customizationDetails = obj.customizeDetails {
                let customizationNames = customizationDetails.compactMap { $0.name }
                self.customzationName = customizationNames  // Append to customzationName array
                cell.lblCustomizedName.text = customizationNames.joined(separator: ", ")
            } else {
                cell.lblCustomizedName.text = ""
            }
            
            cell.removeCallBack = {
                guard let presentValue = Int(cell.lblQuantity.text ?? "") else { return }
                if presentValue > 1 {
                    let newValue = presentValue - 1
                    cell.lblQuantity.text = String(newValue)
                    self.selectedDishQuantity = newValue
                    self.customIzationArray = obj.customize
                    self.itemInstruction = obj.instructions
                    self.addToCartApi(itemId: obj.itemID ?? "", itemQuantity: 1, customItem: self.customIzationArray ?? [], instruction: self.itemInstruction ?? "", type: 2)
                }else{
                    if self.itemListArr.count == 1 {
                        self.deleteCartApi(itemID:obj._id ?? "" )
                        self.dismiss(animated: true, completion: {
                            self.confirmCallBack?()
                        })
                    }else{
                        self.deleteCartApi(itemID:obj._id ?? "" )
                        self.getSingleItemAddedListApi(itemID: self.itemID ?? "", restroId: self.restroID ?? "")
                    }
                }
            }
            
            cell.addCallBack = {
                if obj.customize == []{
                    self.itemInstruction = obj.instructions
                    self.addToCartApi(itemId: obj.itemID ?? "", itemQuantity: 1, customItem: [], instruction: self.itemInstruction ?? "", type: 1 )
                    cell.lblQuantity.text = String.getString(Int.getInt(cell.lblQuantity.text) + 1)
                }else{
                    self.customIzationArray = obj.customize
                    self.itemInstruction = obj.instructions
                    self.addToCartApi(itemId: obj.itemID ?? "", itemQuantity: 1, customItem: self.customIzationArray ?? [], instruction: self.itemInstruction ?? "", type: 1 )
                    
                    cell.lblQuantity.text = String.getString(obj.quantity)
                }
            }
            return cell
        }else if cameForm == 1{
            let obj = SingleSupplement?.stock?[indexPath.row]
            let cell = tblCustomiseOrder.dequeueReusableCell(withIdentifier: "CartTableCell", for: indexPath) as! CartTableCell
            cell.lblCustomizedName.text = String.getString(obj?.size) + " kg"
            cell.imgDish.layer.cornerRadius = 6
            cell.btnCustomize.isHidden = true
            cell.lblInstruction.isHidden = true
            cell.heightBtn.constant = 0
            cell.imgDish.sd_setImage(with: URL(string: SingleSupplement?.images?.first ?? ""), placeholderImage: UIImage(named: "supplementsnew"))
            cell.lblDishName.text = SingleSupplement?.name
            cell.lblQuantity.text = String.getString(obj?.addedQuantity)
            cell.lblDishPrice.text = "KD " + String.getString(obj?.sellingPrice)
            
            cell.removeCallBack = {
                if obj?.addedQuantity == 1{
                    if self.SingleSupplement?.stock?.count == 1 {
                        self.deleteSupplementCartApi(itemID: obj?.cartStockId ?? "", supplementType: "supplement")
                        self.dismiss(animated: true, completion: {
                            self.confirmCallBack?()
                        })
                    }else{
                        self.deleteSupplementCartApi(itemID: obj?.cartStockId ?? "", supplementType: "supplement")
                        self.getSingleSupplementItemAddedListApi(supID: self.supplementId)
                    }
                }else{
                    self.addToCartProductApi(itemId: self.SingleSupplement?._id ?? "", stockId: obj?._id ?? "", itemQuantity: 1, type: 2, cartType: "supplement", bundleId: "")
                }
            }
            
            cell.addCallBack = {
                self.addToCartProductApi(itemId: self.SingleSupplement?._id ?? "", stockId: obj?._id ?? "", itemQuantity: 1, type: 1, cartType: "supplement", bundleId: "")
            }
            
            return cell
        }
        return UITableViewCell()
    }
}

extension CustomiseOrderPopupVC{
    private func getSingleItemAddedListApi(itemID:String, restroId:String) {
        WebService.sharedInstance.getSingleItemAddedList(itemId: itemID, restroID: restroId) { list in
            self.itemListArr = list
            self.tblCustomiseOrder.reloadData()
        }
    }
    
    private func addToCartApi(itemId:String, itemQuantity:Int, customItem:[ String], instruction:String, type:Int) {
        let param:[String:Any] = [APIKeys.itemId: itemId,
                                  APIKeys.quantity: itemQuantity,
                                  APIKeys.customize:customItem,
                                  APIKeys.instructions:instruction,
                                  APIKeys.type:type
        ]
        WebService.sharedInstance.addToCart(dict: param) { add in
            self.addToCart  = add
            self.getSingleItemAddedListApi(itemID: self.itemID ?? "", restroId: self.restroID ?? "")
        }
    }
    
    private func deleteCartApi(itemID:String) {
        WebService.sharedInstance.deleteCart(itemId: itemID ) { list in
            self.getSingleItemAddedListApi(itemID: self.itemID ?? "", restroId: self.restroID ?? "")
        }
    }
    
    private func addToCartProductApi(itemId:String,stockId:String, itemQuantity:Int, type:Int, cartType:String, bundleId:String) {
        let param:[String:Any] = [APIKeys.itemId: itemId,
                                  APIKeys.stockId: stockId,
                                  APIKeys.bundleId:bundleId,
                                  APIKeys.quantity:itemQuantity,
                                  APIKeys.type:type,
                                  APIKeys.deliveryOption:deliveryType ,
                                  APIKeys.cartType:cartType
        ]
        WebService.sharedInstance.addToCartSupplementProduct(dict: param) { add in
            self.addToCartProduct  = add
            self.getSingleSupplementItemAddedListApi(supID: self.supplementId)
        }
    }
    
    private func getSingleSupplementItemAddedListApi(supID:String) {
        WebService.sharedInstance.getSingleSupplementCartAdded(supID: supID) { list in
            self.SingleSupplement = list
            self.tblCustomiseOrder.reloadData()
        }
    }
    
    private func deleteSupplementCartApi(itemID:String, supplementType:String) {
        WebService.sharedInstance.deleteSupplementSingleCart(itemId: itemID, type: supplementType ) { list in
            self.getSingleSupplementItemAddedListApi(supID: self.supplementId)
        }
    }
}
