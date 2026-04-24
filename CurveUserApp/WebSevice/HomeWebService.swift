//
//  HomeWebService.swift
//  CurveUserApp
//
//  Created by fluper on 06/05/24.
//

import Foundation
import UIKit
import Alamofire

extension WebService {
    
    func getBanner(completion:@escaping([Banner])->Void) {
      //  CommonUtils.showHud(show: false)
        NetworkManager.shared.request(withAPI: .endpoint(.banner), requestMethod: .get, requestModel: [Banner].self) { result, code in
        //    CommonUtils.showHud(show: false)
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
    
    func getDeliveryTakeawayRest(deliveryType:Int, long:Double, lat:Double, Search:String, completion:@escaping([RestaurantListModel])->Void) {
      //  CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/dashboard/restaurantListByDeliveryType?")\("&deliveryType=")\(deliveryType)\("&long=")\(long)\("&lat=")\(lat)\("&search=")\(Search)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [RestaurantListModel].self) { result, code in
        //    CommonUtils.showHud(show: false)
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
    
    func allRestaurant(long:Double, lat:Double,search:String, completion:@escaping([RestaurantListModel])->Void) {
     //   CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/restaurants/getAllRestaurants?long=")\(long)\("&lat=")\(lat)\("&search=")\(search)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [RestaurantListModel].self) { result, code in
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
    
    func Cuisine(completion:@escaping([cuisineListModel])->Void) {
       // CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.cuisine), requestMethod: .get, requestModel: [cuisineListModel].self) { result, code in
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

    
    func getDetailPage(restaurantId : String, lat:Double, long:Double, completion:@escaping(DetailPageModel)->Void) {
       // CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/restaurants/")\(restaurantId)\("?lat=")\(lat)\("&long=")\(long)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: DetailPageModel.self) { result, code in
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
    
    func getBannerDetailPage(restaurantId : String,completion:@escaping([BannerOfferData])->Void) {
       // CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/restaurants/")\(restaurantId)\("/highlights")")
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
    
    func getMenuList(restaurantId : String, itemType:Int, itemID:String, searchText:String, completion:@escaping([MenuListDataModel])->Void) {
      //  CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/restaurants/")\(restaurantId)\("/items?search=")\(searchText)\("&itemId=")\(itemID)\("&itemType=")\(itemType)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [MenuListDataModel].self) { result, code in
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
    
    func getCustomizationMenuList(itemID:String,completion:@escaping(MenuModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/restaurants/items/")\(itemID)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: MenuModel.self) { result, code in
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
    
    func getMenuCount(restaurantId : String,completion:@escaping([menuCountListModel])->Void) {
       // CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/restaurants/")\(restaurantId)\("/menus")")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [menuCountListModel].self) { result, code in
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
    
    func addToCart(dict:[String:Any], completion:@escaping(addToCartDataModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.addToCart), requestMethod: .post, requestParams: dict, encoding: JSONEncoding.default, requestModel: addToCartDataModel.self) { result, code in
            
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
    
    func addToCustomCart(dict:[String:Any], completion:@escaping(addToCartDataModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.addToWithCustomizationCart), requestMethod: .post, requestParams: dict, encoding: JSONEncoding.default, requestModel: addToCartDataModel.self) { result, code in
            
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
    
    
    func UpdateAccount(withParams dictParams: Dictionary<String, Any>,
                       completion:@escaping (_ user:User)-> Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.updateProfile), requestMethod: .post, requestParams: dictParams, encoding: JSONEncoding.default, requestModel: User.self) { result, code in
            
            CommonUtils.showHud(show: false)
            
            self.evaluateWebServiceResponse(response: result) { response, message,error  in
                guard let user = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showAlert(msg: error)
                    }
                    return
                }
                kSharedUserDefaults.saveValue(Key: .accessToken, value: String.getString(user.accessToken))
                kSharedUserDefaults.saveModelFor(key: .user, value: user)
                Global.shared.user = user
                completion(user)
            }
        }
    }
    
    func deleteAccountVerifyOTP(withParams dictParams: Dictionary<String, Any>,
                                completion:@escaping (_ user:EmptyModel)-> Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.deleteAccount), requestMethod: .post, requestParams: dictParams, encoding: JSONEncoding.default, requestModel: EmptyModel.self) { result, code in
            
            CommonUtils.showHud(show: false)
            
            self.evaluateWebServiceResponse(response: result) { response, message,error in
                guard let user = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showAlert(msg: error)
                    }
                    return
                }
                completion(user)
            }
        }
    }
    
    func logout(completion:@escaping (_ user:EmptyModel)-> Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.logout), requestMethod: .post, requestParams: [:],
                                      encoding: JSONEncoding.default, requestModel: EmptyModel.self) { result, code in
            
            CommonUtils.showHud(show: false)
            
            self.evaluateWebServiceResponse(response: result) { response, message,error  in
                guard let user = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showAlert(msg: error)
                    }
                    return
                }
                CommonUtils.showToast(message: message ?? "")
                completion(user)
            }
        }
    }
    
    func allCategoryRestaurant(cuisineName:String, long:Double, lat:Double, Search:String, completion:@escaping([AllCategoryRestaurantModel])->Void) {
    //    CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/restaurants/getHomePageRestaurant?cuisine=")\(cuisineName)\("&long=")\(long)\("&lat=")\(lat)\("&search=")\(Search)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [AllCategoryRestaurantModel].self) { result, code in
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
    
    func favouriteAddRemove(restroID : String, completion:@escaping (EmptyModel)-> Void) {
      //  CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/wishlists")/\(restroID)")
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
    
    func getWishlistRestaurant(completion:@escaping([RestaurantListModel])->Void) {
        CommonUtils.showHud(show: true)

        NetworkManager.shared.request(withAPI: .endpoint(.getWishlist), requestMethod: .get, requestModel: [RestaurantListModel].self) { result, code in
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
    
    func getDetaipPageRestroCart(restaurantId : String,completion:@escaping(GetCartRestaurantModel)->Void) {
       // CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/carts/")\(restaurantId)\("/view")")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: GetCartRestaurantModel.self) { result, code in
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
    
    func deleteCart(itemId : String,completion:@escaping(EmptyModel?)->Void) {
      //  CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/carts/items/")\(itemId)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .delete, requestModel: EmptyModel?.self) { result, code in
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
    
    func getAllCartList(completion:@escaping([GetAllCartListModel])->Void) {
       // CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.addToCart), requestMethod: .get, requestModel: [GetAllCartListModel].self) { result, code in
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
    
    func deleteCartByRestaurant(restaurantId : String, carttID:String, completion:@escaping(GetCartListModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/carts/")\(restaurantId)\("/restaurant/")\(carttID)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .delete, requestModel: GetCartListModel.self) { result, code in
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
    
    func getOneRestroCartList(restaurantId:String, completion:@escaping(GetAllCartListModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/carts/")\(restaurantId)\("/list")")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: GetAllCartListModel.self) { result, code in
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
    
    func getRestaurantByCategory(CategoryId:String, long:Double, lat:Double, search:String, completion:@escaping(AllCategoryRestaurantModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/restaurants/")\(CategoryId)\("/category?long=")\(long)\("&lat=")\(lat)\("&search=")\(search)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: AllCategoryRestaurantModel.self) { result, code in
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
    
    func getRestaurantByBannerOffer(offerId:String, long:Double, lat:Double, search:String, completion:@escaping([RestaurantListModel])->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/restaurants/")\(offerId)\("/offers?long=")\(long)\("&lat=")\(lat)\("&search=")\(search)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [RestaurantListModel].self) { result, code in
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
    
    func getSingleItemAddedList(itemId:String, restroID:String, completion:@escaping([Item])->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/carts/items/")\(itemId)\("/")\(restroID)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [Item].self) { result, code in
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
    
        func addAddress(dict:[String:Any], completion:@escaping(AddressDataModel)->Void) {
            CommonUtils.showHud(show: true)
            NetworkManager.shared.request(withAPI: .endpoint(.addAddress), requestMethod: .post, requestParams: dict, requestModel: AddressDataModel.self) { result, code in
    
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
    
    func getAddressList(completion:@escaping([AddressDataModel])->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.addAddress), requestMethod: .get, requestModel: [AddressDataModel].self) { result, code in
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
    
    func updateAddress(dict:[String:Any], completion:@escaping(AddressDataModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.updateAddress), requestMethod: .put, requestParams: dict, requestModel: AddressDataModel.self) { result, code in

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
    
    func deleteAddress(dict:[String:Any],completion:@escaping(EmptyModel?)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.deleteAddress), requestMethod: .delete, requestParams: dict, encoding: JSONEncoding.default, requestModel: EmptyModel?.self) { result, code in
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
    
    func getPromoCodeList(RestaurantId:String, isRestaurantPromocode:Bool = false, completion:@escaping([PromoCodeDataModel])->Void) {
        CommonUtils.showHud(show: true)
        var endpoint:NetworkURL
        if isRestaurantPromocode {
             endpoint = NetworkURL.custom("\("/user/offer/offerListInDetail?restId=")\(RestaurantId)")
        }else{
             endpoint = NetworkURL.custom("\("/user/supplement/promoCodeList?supSellerId=")\(RestaurantId)")
        }
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [PromoCodeDataModel].self) { result, code in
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
    
    func createOrder(dict:[String:Any], completion:@escaping(OrderModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.createOrder), requestMethod: .post, requestParams: dict, requestModel: OrderModel.self) { result, code in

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
    
    func deliveryAmount(dict:[String:Any], completion:@escaping(deliveryAmountModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.getDeliveryFare), requestMethod: .post, requestParams: dict, encoding: JSONEncoding.default, requestModel: deliveryAmountModel.self) { result, code in
            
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
    
    func discountAmount(dict:[String:Any], completion:@escaping(DiscountAmountModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.getDiscountAmount), requestMethod: .post, requestParams: dict, encoding: JSONEncoding.default, requestModel: DiscountAmountModel.self) { result, code in
            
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
    
   
    //http://157.241.64.194:5000/api/v1/user/order/myAllOrders/67887878/all
    func getOrderList(UserId:String,filterBy:String, completion:@escaping([GetOrderModel])->Void) {
        CommonUtils.showHud(show: true)
        let endpoint: NetworkURL?
        if Global.shared.user?.mobileNumber == nil{
            endpoint = NetworkURL.custom("/user/order/myAllOrders/all")
        } else {
            endpoint = NetworkURL.custom("\("/user/order/myAllOrders/")\(UserId)\("/")\(filterBy)")
        }
        NetworkManager.shared.request(withAPI: endpoint ?? NetworkURL.custom("\("/user/order/myAllOrders/")\(UserId)\("/")\(filterBy)"), requestMethod: .get, requestModel: [GetOrderModel].self) { result, code in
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
    
    func getOrderDetailPage(OrderId:String, completion:@escaping(GetOrderDetailModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/order/")\(OrderId)")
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
    
    func cancelOrder(orderId:String, isFoodOrder:Bool = false, dict:[String:Any], completion:@escaping(EmptyModel)->Void) {
        CommonUtils.showHud(show: true)
        var endpoint:NetworkURL
        if isFoodOrder {
            endpoint = NetworkURL.custom("\("/user/order/cancel/")\(orderId)")
        }else{
            endpoint = NetworkURL.custom("\("/user/supplement/cancel/")\(orderId)")
        }
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .post, requestParams: dict, requestModel: EmptyModel.self) { result, code in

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
    
    func getSuggestedItem(restaurantId:String, dict:[String:Any], completion:@escaping([suggestedItemsModel])->Void) {
      //  CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/dashboard/suggestedItems/")\(restaurantId)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .post, requestParams: dict, requestModel: [suggestedItemsModel].self) { result, code in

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
    
    func getMustTryItem(restaurantId : String, userId:String, completion:@escaping([suggestedItemsModel])->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/dashboard/mustTryItems/")\(restaurantId)\("/")\(userId)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [suggestedItemsModel].self) { result, code in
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
    
    func rateOrder(dict:[String:Any], completion:@escaping(RatingModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.rating), requestMethod: .post, requestParams: dict, encoding: JSONEncoding.default, requestModel: RatingModel.self) { result, code in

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
    
    func updateCustomItem(dict:[String:Any], completion:@escaping(addToCartDataModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.updateCustomItem), requestMethod: .patch, requestParams: dict, encoding: JSONEncoding.default, requestModel: addToCartDataModel.self) { result, code in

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
    
    func getDeliveryDetailData(OrderId:String, completion:@escaping(deliveryDataModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/order/deliveryDataByOrderId/")\(OrderId)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: deliveryDataModel.self) { result, code in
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
    
    func getRestaurantByPackageList( long:Double, lat:Double, search:String, calory:String, goal:String, completion:@escaping([AllCategoryRestaurantModel])->Void) {
       // CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/restaurants/foodPackage/getRestPackageList?long=")\(long)\("&lat=")\(lat)\("&search=")\(search)\("&caloricIntake=")\(calory)\("&goal=")\(goal)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [AllCategoryRestaurantModel].self) { result, code in
        //    CommonUtils.showHud(show: false)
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
    
    func getPackageRestaurantByCategory(CategoryId:String, long:Double, lat:Double, search:String, completion:@escaping(AllCategoryRestaurantModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/restaurants/foodPackage/")\(CategoryId)\("/getRestByCategory?long=")\(long)\("&lat=")\(lat)\("&search=")\(search)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: AllCategoryRestaurantModel.self) { result, code in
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
    
    func getRestaurantPackage(restroId:String, calory:String, goal:String, completion:@escaping([RestaurantPackageDataModel])->Void) {
       // CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/restaurants/foodPackage/getRestPackages?restId=")\(restroId)\("&caloricIntake=")\(calory)\("&goal=")\(goal)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [RestaurantPackageDataModel].self) { result, code in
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
    
    func addToCartRestroPackage(dict:[String:Any], completion:@escaping(AddToCartRestroPackageModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.addCartRestroPackage), requestMethod: .post, requestParams: dict, encoding: JSONEncoding.default, requestModel: AddToCartRestroPackageModel.self) { result, code in
            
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
    
    func getSingleRestCart(restroId:String, completion:@escaping(AddToCartRestroPackageModel?)->Void) {
       // CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/carts/getSingleRestCart?restId=")\(restroId)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: AddToCartRestroPackageModel?.self) { result, code in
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
    
    func getRestaurantPackageCart(completion:@escaping([RestroPackageCartListModel])->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.addCartRestroPackage), requestMethod: .get, requestModel: [RestroPackageCartListModel].self) { result, code in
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
    
    func deleteCartRestaurantPackage(restaurantId : String, carttID:String, completion:@escaping(EmptyModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/carts/foodPackage/")\(restaurantId)\("/restaurant/")\(carttID)")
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
    
    func getAdminPackage(long:Double, lat:Double, search:String, duration:Int, offerId:String, completion:@escaping([AdminPackageDataModel])->Void) {
       // CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/restaurants/adminPackage/getAdminPackageList?long=")\(long)\("&lat=")\(lat)\("&search=")\(search)\("&duration=")\(duration)\("&offerId=")\(offerId)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [AdminPackageDataModel].self) { result, code in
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
    
    func getRestaurantsByAdminPackage(long:Double, lat:Double, packageID:String, offerId:String, completion:@escaping([RestaurantListModel])->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/restaurants//adminPackage/getAdminPackageRestList?long=")\(long)\("&lat=")\(lat)\("&packageId=")\(packageID)\("&offerId=")\(offerId)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [RestaurantListModel].self) { result, code in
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
    
    func getFoodPackageServiceBanner(completion:@escaping([BannerListModel])->Void) {
      //  CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.getServiceBannerList), requestMethod: .get, requestModel: [BannerListModel].self) { result, code in
        //    CommonUtils.showHud(show: false)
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
    
    func getAdminPackageCategoryList(restroID:String, packageID:String, completion:@escaping(AdminPackageCategoryModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/restaurants/adminPackage/restCategoriesList?restId=")\(restroID)\("&packageId=")\(packageID)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: AdminPackageCategoryModel.self) { result, code in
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
    
    func getCaloriTnTake(gender:String, age:Int, height:Int, presentWeight:Int, activityLevel:String, goal:String,lat:Double,long:Double, completion:@escaping(caloryModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/restaurants/package/userSurveyCalculation?gender=")\(gender)\("&age=")\(age)\("&height=")\(height)\("&presentWeight=")\(presentWeight)\("&activityLevel=")\(activityLevel)\("&goal=")\(goal)\("&long=")\(long)\("&lat=")\(lat)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: caloryModel.self) { result, code in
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
    
    func addToCartAdminPackage(dict:[String:Any], completion:@escaping(AdminPackageAddToCartModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.addCartAdminPackage), requestMethod: .post, requestParams: dict, encoding: JSONEncoding.default, requestModel: AdminPackageAddToCartModel.self) { result, code in
            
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
    
    func getSingleCartAdminPackage(packageID:String, completion:@escaping(GetSingleCartAdminPackageModel?)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/carts/getSingleAdminPackCart?packageId=")\(packageID)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: GetSingleCartAdminPackageModel?.self) { result, code in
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
    
    func getAdminPackageCart(completion:@escaping([GetCartAdminPackageModel])->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.addCartAdminPackage), requestMethod: .get, requestModel: [GetCartAdminPackageModel].self) { result, code in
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
    
    func deleteCartAdminPackage(packageID : String, cartID:String, completion:@escaping(EmptyModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/carts/adminPackage/")\(packageID)\("/")\(cartID)")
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
    
    func getRestaurantPackageSingleCart(restroID:String, completion:@escaping(RestroPackageCartModel?)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/carts/foodPackage/")\(restroID)\("/view")")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: RestroPackageCartModel?.self) { result, code in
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
    
    func deliveryAmountRestaurantPackage(dict:[String:Any], completion:@escaping(deliveryAmountModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.getDeliveryFareRestroPackage), requestMethod: .post, requestParams: dict, encoding: JSONEncoding.default, requestModel: deliveryAmountModel.self) { result, code in
            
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
    
    func createRestroPackageOrder(dict:[String:Any], completion:@escaping(RestroPackageOrderModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.createRestroPackageOrder), requestMethod: .post, requestParams: dict, encoding: JSONEncoding.default, requestModel: RestroPackageOrderModel.self) { result, code in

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
    
    func getFoodPackageActiveOrderList(userId:String, completion:@escaping([FoodPackageOrderListModel])->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/order/myAllActivePackageOrders/")\(userId)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [FoodPackageOrderListModel].self) { result, code in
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
    
    func getAdminPackageOCartList(packageId:String, completion:@escaping(AdminPackageCartListModel?)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/carts/getSingleAdminPackCart?packageId=")\(packageId)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: AdminPackageCartListModel?.self) { result, code in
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
    
    func deliveryAmountAdminPackage(dict:[String:Any], completion:@escaping(deliveryAmountModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.getDeliveryFareAdminPackage), requestMethod: .post, requestParams: dict, encoding: JSONEncoding.default, requestModel: deliveryAmountModel.self) { result, code in
            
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
    
    func createAdminPackageOrder(dict:[String:Any], completion:@escaping(RestroPackageOrderModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.createAdminPackageOrder), requestMethod: .post, requestParams: dict, encoding: JSONEncoding.default, requestModel: RestroPackageOrderModel.self) { result, code in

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
    
    func getadminPackageOrderRestaurantsList(orderId:String, completion:@escaping(adminPackageOrderRestaurantsModel?)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/order/adminPackageOrderRestaurants/")\(orderId)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: adminPackageOrderRestaurantsModel?.self) { result, code in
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
    
    func getFoodPackagePastOrderList(userId:String, completion:@escaping([FoodPackageOrderListModel])->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/order/myAllPastPackageOrders/")\(userId)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [FoodPackageOrderListModel].self) { result, code in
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
    
    func getFoodPackageOrderDetail(orderId:String, restroID:String, completion:@escaping(FoodPackageOrderDetailsModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/order/orderDetail/")\(orderId)\("/")\(restroID)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: FoodPackageOrderDetailsModel.self) { result, code in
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
    
    func RateFoodPackage(dict:[String:Any], completion:@escaping(RateFoodPackageModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.rateFoodPackage), requestMethod: .post, requestParams: dict, encoding: JSONEncoding.default, requestModel: RateFoodPackageModel.self) { result, code in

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
    
    func RenewFoodPackage(dict:[String:Any], completion:@escaping(RenewFoodPackageModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.renewFoodPackage), requestMethod: .post, requestParams: dict, encoding: JSONEncoding.default, requestModel: RenewFoodPackageModel.self) { result, code in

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
    
    func getCalenderDates(packageOrderId:String, restId:String, completion:@escaping(CalenderDatesModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/order/calenderView/")\(packageOrderId)\("/")\(restId)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: CalenderDatesModel.self) { result, code in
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
    
    func playPausePackage(dict:[String:Any], completion:@escaping(CalenderDatesModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.playPausePackage), requestMethod: .patch, requestParams: dict, encoding: JSONEncoding.default, requestModel: CalenderDatesModel.self) { result, code in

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
    
    func getMenuDetails(orderId:String, restId:String, completion:@escaping(MenuListModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/order/menuDetails/")\(orderId)\("/")\(restId)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: MenuListModel.self) { result, code in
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
    
    func shuffleItems(orderId:String, restId:String, categoryId:String, completion:@escaping(MenuListModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/order/shuffleMenu/")\(orderId)\("/")\(restId)\("/")\(categoryId)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .patch, requestModel: MenuListModel.self) { result, code in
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
    
    func selectSubstituteItem(dict:[String:Any], completion:@escaping(MenuListModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.substituteItem), requestMethod: .patch, requestParams: dict, encoding: JSONEncoding.default, requestModel: MenuListModel.self) { result, code in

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
    
    func migratePackageOrder(dict:[String:Any], completion:@escaping(EmptyModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.migratePackage), requestMethod: .post, requestParams: dict, encoding: JSONEncoding.default, requestModel: EmptyModel.self) { result, code in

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
