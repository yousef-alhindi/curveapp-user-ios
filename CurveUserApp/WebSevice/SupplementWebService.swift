//
//  SupplementWebService.swift
//  CurveUserApp
//
//  Created by fluper on 31/12/24.
//

import Foundation
import UIKit
import Alamofire

extension WebService{
    func allSupplementCategoryList(long:Double, lat:Double, Search:String, completion:@escaping([AllSupplementCategoryDataModel])->Void) {
        let endpoint = NetworkURL.custom("\("/user/supplement/getSupplementSellerList?")\("&long=")\(long)\("&lat=")\(lat)\("&search=")\(Search)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [AllSupplementCategoryDataModel].self) { result, code in
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showSimpleAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
        }
    }
    
    func SupplementSellerCategoryList(categoryId:String, long:Double, lat:Double, Search:String, completion:@escaping(AllSupplementCategoryDataModel)->Void) {
        let endpoint = NetworkURL.custom("\("/user/supplement/")\(categoryId)\("/getSupplementSellerList?long=")\(long)\("&lat=")\(lat)\("&search=")\(Search)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: AllSupplementCategoryDataModel.self) { result, code in
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showSimpleAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
            
        }
    }
    
    func getAllSupplementSellersList(long:Double, lat:Double, Search:String, completion:@escaping([supplementSellersModel])->Void) {
        let endpoint = NetworkURL.custom("\("/user/supplement/getAllSupplementSellers?long=")\(long)\("&lat=")\(lat)\("&search=")\(Search)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [supplementSellersModel].self) { result, code in
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showSimpleAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
            
        }
    }
    
    func getSupplementSellersDetailPage(sellerId:String, long:Double, lat:Double, completion:@escaping(supplementSellersModel)->Void) {
        let endpoint = NetworkURL.custom("\("/user/supplement/getSupSellerDetail/")\(sellerId)\("?long=")\(long)\("&lat=")\(lat)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: supplementSellersModel.self) { result, code in
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showSimpleAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
            
        }
    }
    
    func getSupplementBundle(sellerId:String, type:String, completion:@escaping([supplementBundleModel])->Void) {
       // CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/supplement/getSupplementBundles/")\(sellerId)\("?type=")\(type)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [supplementBundleModel].self) { result, code in
         //   CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showSimpleAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
            
        }
    }
    
    func getSupplementProduct(sellerId:String, type:String, search:String, completion:@escaping([supplementProductModel])->Void) {
       // CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/supplement/getSupplements/")\(sellerId)\("?type=")\(type)\("&search=")\(search)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [supplementProductModel].self) { result, code in
         //   CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showSimpleAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
            
        }
    }
    
    func getSupplementBannerDetailPage(sellerId:String,completion:@escaping([BannerOfferData])->Void) {
       // CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/supplement/")\(sellerId)\("/supOfferHighlight")")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [BannerOfferData].self) { result, code in
          //  CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showSimpleAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
        }
    }
    
    func getSupplementBundleDetailPage(supBundleID:String,completion:@escaping(supplementBundleDetailModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/supplement/supplementBundleDetails/")\(supBundleID)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: supplementBundleDetailModel.self) { result, code in
            CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showSimpleAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
        }
    }
    
    func getSupplementProductDetail(supplementId:String, completion:@escaping(supplementProductModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/supplement/supplementDetail/")\(supplementId)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: supplementProductModel.self) { result, code in
            CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showSimpleAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
            
        }
    }
    
    func addToCartSupplementProduct(dict:[String:Any], completion:@escaping(AddToCartSupplementProductModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.addToCartSupplementProduct), requestMethod: .post, requestParams: dict, encoding: JSONEncoding.default, requestModel: AddToCartSupplementProductModel.self) { result, code in
            
            CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response, message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
        }
    }
    
    func getSummarySellerCartView(supSellerId:String, completion:@escaping(summarySellerCartViewModel)->Void) {
        //CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/supplement/")\(supSellerId)\("/summarySellerCartView")")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: summarySellerCartViewModel.self) { result, code in
            //CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showSimpleAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
            
        }
    }
    
    func getSupplementMultiCartList(completion:@escaping([multiCartListModel])->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.mutiCartList), requestMethod: .get, requestModel: [multiCartListModel].self) { result, code in
            CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showSimpleAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
            
        }
    }
    
    func deleteSupplementCart(supSellerId:String, cartID:String, completion:@escaping(EmptyModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/supplement/removeCart/")\(supSellerId)\("/")\(cartID)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .delete, requestModel: EmptyModel.self) { result, code in
            CommonUtils.showHud(show: false)
            
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showSimpleAlert(msg: error)
                    }
                    return
                }
                CommonUtils.showToast(message: message ?? "")
                completion(response)
            }
        }
    }
    
    func getSupplementsingleCartViewList(cartID:String, completion:@escaping(supplementSingleCartListModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/supplement/singleCartView/")\(cartID)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: supplementSingleCartListModel.self) { result, code in
            CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showSimpleAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
            
        }
    }
    
    func getSupplementMustTryItemsList(supSellerId:String, userId:String, completion:@escaping([supplementProductModel])->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/supplement/mustTryItems/")\(supSellerId)\("/")\(userId)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [supplementProductModel].self) { result, code in
            CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showSimpleAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
            
        }
    }
    
    func supplementFavouriteAddRemove(supSellerId:String, userId:String, completion:@escaping (EmptyModel)-> Void) {
      //  CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/supplement/addAndRemoveWishlist/")\(supSellerId)\("/")\(userId)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .post, requestModel: EmptyModel.self) { result, code in
       //     CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showAlert(msg: error)
                    }
                    return
                }
                CommonUtils.showToast(message: message ?? "")
                completion(response)
            }
        }
    }
    func getSupplementFavouriteList(lat:Double, long:Double, completion:@escaping([supplementSellersModel])->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/supplement/listWishlist?long=")\(long)\("&lat=")\(lat)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [supplementSellersModel].self) { result, code in
            CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showSimpleAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
            
        }
    }
    
    func deleteSupplementSingleCart(itemId:String, type:String, completion:@escaping(EmptyModel?)->Void) {
        //CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/supplement/removeFromcart/")\(itemId)\("/")\(type)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .delete, requestModel: EmptyModel?.self) { result, code in
           // CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showSimpleAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
        }
    }
    
    func getSingleSupplementCartAdded(supID:String, completion:@escaping(supplementProductModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/supplement/getSingleSupplementCartAdded/")\(supID)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: supplementProductModel.self) { result, code in
            CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showSimpleAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
            
        }
    }
    
    func getAllSupplementSellersByOffer(offerId:String, long:Double, lat:Double, Search:String, completion:@escaping([supplementSellersModel])->Void) {
        let endpoint = NetworkURL.custom("\("/user/supplement/getSupSellersByOffers/")\(offerId)\("/offers?long=")\(long)\("&lat=")\(lat)\("&search=")\(Search)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [supplementSellersModel].self) { result, code in
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showSimpleAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
        }
    }
    
    func deliveryAmountSupplement(dict:[String:Any], completion:@escaping(deliveryAmountModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.getSupplementDeliveryFare), requestMethod: .post, requestParams: dict, encoding: JSONEncoding.default, requestModel: deliveryAmountModel.self) { result, code in
            
            CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response, message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
        }
    }
    
    func discountAmountSupplement(dict:[String:Any], completion:@escaping(DiscountAmountModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.getSupplementDiscountAmount), requestMethod: .post, requestParams: dict, encoding: JSONEncoding.default, requestModel: DiscountAmountModel.self) { result, code in
            
            CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response, message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
        }
    }
    
    func createSupplementOrder(dict:[String:Any], completion:@escaping(OrderModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.createSupplementOrder), requestMethod: .post, requestParams: dict, requestModel: OrderModel.self) { result, code in

            CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response, message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
        }
    }
    
    func getSupplementOrderList(filterBy:String, completion:@escaping([GetOrderModel])->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/supplement/myAllOrders/")\(filterBy)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [GetOrderModel].self) { result, code in
            CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showSimpleAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
        }
    }
    
    func getSupplementOrderDetailPage(OrderId:String, completion:@escaping(GetOrderDetailModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/supplement/getOrderDetails/")\(OrderId)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: GetOrderDetailModel.self) { result, code in
            CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showSimpleAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
        }
    }
    
    func getSupplementOrderItemList(OrderId:String, completion:@escaping([supplementsOrderedItemModel])->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/supplement/getOrderProducts/")\(OrderId)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [supplementsOrderedItemModel].self) { result, code in
            CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showSimpleAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
        }
    }
    
    func rateSupplementOrder(dict:[String:Any], completion:@escaping(RatingSupplementModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.ratingSupplement), requestMethod: .post, requestParams: dict, encoding: JSONEncoding.default, requestModel: RatingSupplementModel.self) { result, code in

            CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response, message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showAlert(msg: error)
                    }
                    return
                }
                completion(response)
            }
        }
    }
}
