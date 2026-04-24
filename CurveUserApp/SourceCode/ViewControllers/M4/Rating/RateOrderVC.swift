//
//  RateOrderVC.swift
//  CurveUserApp
//
//  Created by fluper on 16/09/24.
//

import UIKit
import Cosmos
import IQKeyboardManagerSwift

class RateOrderVC: UIViewController, UITextViewDelegate {
    
    @IBOutlet weak var tblItemRating: UITableView!
    @IBOutlet weak var viewRateDriver: CosmosView!
    @IBOutlet weak var viewRateRestaurant: CosmosView!
    @IBOutlet weak var txtReview: IQTextView!
    @IBOutlet weak var txtViewDriverReview: IQTextView!
    @IBOutlet weak var lblRatingTypeTilte: UILabel!
    @IBOutlet weak var lblItemTypeTitle: UILabel!
    @IBOutlet weak var lblReviewTitle: UILabel!
    
    var restroId:String?
    var starRating:Int?
    var orderID:String?
    var userID = Global.shared.user?.Id
    var items:[String]?
    var itemName:String?
    var itemsList:[GetItemModel]?
    var orderDetailPage:GetOrderDetailModel?
    var ratingArray: [[String: Any]] = []
    var likeStatus = ""
    var itemId = ""
    var itemList:[supplementsOrderedItemModel] = []
    var supplementRatingArray: [[String: Any]] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.tableViewXib()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.setUpUI()
    }
    
    func setUpUI(){
        if kSharedAppDelegate.myOrderType == 0{
            self.lblRatingTypeTilte.text = "Restaurant Rating".localiz()
            self.lblItemTypeTitle.text = "Food Item Rating".localiz()
            self.lblReviewTitle.text = "Write A Review Restaurant and Food".localiz()
            self.getOrderListApi(OrderID: orderID ?? "")
        }else if kSharedAppDelegate.myOrderType == 1{
            self.lblRatingTypeTilte.text = "Seller Rating".localiz()
            self.lblItemTypeTitle.text = "Supplememt Item Rating".localiz()
            self.lblReviewTitle.text = "Write A Review of Seller".localiz()
            self.getOrderItemListApi(OrderID: orderID ?? "")
        }
    }
    
    //MARK: reloadXib
    func tableViewXib(){
        tblItemRating.register(UINib(nibName: FoodItemRatingTableViewCell.identifier, bundle: nil), forCellReuseIdentifier: FoodItemRatingTableViewCell.identifier)
        tblItemRating.register(UINib(nibName: SupplementItemRatingTableCell.identifier, bundle: nil), forCellReuseIdentifier: SupplementItemRatingTableCell.identifier)
    }
    
    //MARK: Field Validation
    func validField() -> Bool{
        var errorMessage : AlertConstant = .none
        if self.viewRateDriver.rating == 0{
            errorMessage = .DriverRating
        }else if self.viewRateRestaurant.rating == 0{
            errorMessage = .Restauranttrating
        }
        
        if (errorMessage != .none) {
            self.showAlert(msg: errorMessage.rawValue.localiz())
        }
        self.view.endEditing(true)
        return errorMessage == .none
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapSubmit(_ sender: UIButton) {
        if validField(){
            if kSharedAppDelegate.myOrderType == 0{
                self.RateOrderApi()
            }else if kSharedAppDelegate.myOrderType == 1{
                // Filter and map the selected items into the desired dictionary format
                supplementRatingArray = itemList
                    .filter { $0.isSelected == true } // Filter items with `isSelected == true`
                    .map { item in
                        [
                            "itemId": item._id ?? "",
                            "rating":item.rating ?? 0, // Replace `cell` as needed
                            "review": item.review ?? "" // Replace `cell` as needed
                        ]
                    }
                print(supplementRatingArray, "=================")
                self.RateSupplementOrderApi()
            }
        }
    }
}

extension RateOrderVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if kSharedAppDelegate.myOrderType == 0{
            return orderDetailPage?.restaurentCartId?.items?.count ?? 0
        }else if kSharedAppDelegate.myOrderType == 1{
            return itemList.count
        }
        return 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if kSharedAppDelegate.myOrderType == 0{
            let obj = itemsList?[indexPath.row]
            let obj1 = orderDetailPage?.restaurentCartId?.items?[indexPath.row].itemId?.name
            let cell = tblItemRating.dequeueReusableCell(withIdentifier: "FoodItemRatingTableViewCell", for: indexPath) as! FoodItemRatingTableViewCell
            cell.lblDishName.text = obj1
            
            // Helper function to find and update rating in the array
            func updateRating(for id: String, with rating: String) {
                if let index = self.ratingArray.firstIndex(where: { $0["_id"] as? String == id }) {
                    self.ratingArray[index]["rating"] = rating
                } else {
                    let params: [String: Any] = [
                        "rating": rating,
                        "_id": id
                    ]
                    self.ratingArray.append(params)
                }
            }
            // Like button action
            cell.likeCallBack = {
                if let itemId = obj?.itemId {
                    updateRating(for: itemId, with: "like")
                    cell.btnLikeRating.setImage(UIImage(named: "like_g"), for: .normal)
                    cell.btnDislikeRating.setImage(UIImage(named: "unlike_w"), for: .normal) // Reset dislike image
                    print("Like-------", self.ratingArray)
                }
            }
            // Dislike button action
            cell.dislikeCallBack = {
                if let itemId = obj?.itemId {
                    updateRating(for: itemId, with: "unlike")
                    cell.btnDislikeRating.setImage(UIImage(named: "unlike_g"), for: .normal)
                    cell.btnLikeRating.setImage(UIImage(named: "like_w"), for: .normal) // Reset like image
                    print("Dislike-------", self.ratingArray)
                }
            }
            return cell
        }else if kSharedAppDelegate.myOrderType == 1{
            let cell = tblItemRating.dequeueReusableCell(withIdentifier: "SupplementItemRatingTableCell", for: indexPath) as! SupplementItemRatingTableCell
            cell.lblItemName.text = itemList[indexPath.row].name
            
            cell.ratingView.didFinishTouchingCosmos = { rating in
                self.itemList[indexPath.row].rating = rating
            }
            cell.txtReview.delegate = self
            cell.txtReview.tag = indexPath.row
            return cell
        }
        return UITableViewCell()
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if kSharedAppDelegate.myOrderType == 1{
           itemList[indexPath.row].isSelected = true
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}

extension RateOrderVC{
    private func RateOrderApi() {
        let param:[String:Any] = [APIKeys.restId:restroId ?? "",
                                  APIKeys.star:viewRateRestaurant.rating,
                                  APIKeys.deliveryBoyRating: viewRateDriver.rating,
                                  APIKeys.driverReview:txtViewDriverReview.text ?? "",
                                  APIKeys.orderId:orderID ?? "",
                                  APIKeys.userId:userID ?? "",
                                  APIKeys.items:ratingArray,
                                  APIKeys.review:self.txtReview.text ?? ""]
        WebService.sharedInstance.rateOrder(dict: param) { add in
            let vc = DeleteAccountPopUpVC.instantiate(fromAppStoryboard: .Home)
            vc.popUpScreenType = 3
            vc.modalTransitionStyle = .crossDissolve
            vc.modalPresentationStyle = .overFullScreen
            vc.deleteCallBack = {
                self.dismiss(animated: true,completion: {
                    kSharedSceneDelegate.navigateToHomeVcSelecterIndex(selectedIndex: 3)
                })
            }
            self.navigationController?.present(vc, animated: true)
        }
    }
    
    private func getOrderListApi(OrderID:String) {
        WebService.sharedInstance.getOrderDetailPage(OrderId: OrderID){ list in
            self.orderDetailPage = list
            self.tblItemRating.reloadData()
        }
    }
    
    private func getOrderItemListApi(OrderID:String) {
        WebService.sharedInstance.getSupplementOrderItemList(OrderId: OrderID){ list in
            self.itemList = list
            self.tblItemRating.reloadData()
        }
    }
    
    private func RateSupplementOrderApi() {
        let param:[String:Any] = [ APIKeys.orderId:orderID ?? "",
                                   "sellerRating":viewRateRestaurant.rating,
                                   "sellerReview":self.txtReview.text ?? "",
                                   "deliveryRating":viewRateDriver.rating,
                                   "deliveryReview":txtViewDriverReview.text ?? "",
                                   "itemRatings":supplementRatingArray
        ]
        WebService.sharedInstance.rateSupplementOrder(dict: param) { add in
            let vc = DeleteAccountPopUpVC.instantiate(fromAppStoryboard: .Home)
            vc.popUpScreenType = 3
            vc.modalTransitionStyle = .crossDissolve
            vc.modalPresentationStyle = .overFullScreen
            vc.deleteCallBack = {
                self.dismiss(animated: true,completion: {
                    kSharedSceneDelegate.navigateToHomeVcSelecterIndex(selectedIndex: 3)
                })
            }
            self.navigationController?.present(vc, animated: true)
        }
    }
}

extension RateOrderVC{
    func textViewDidChange(_ textView: UITextView) {
        self.itemList[textView.tag].review = textView.text
    }
}
