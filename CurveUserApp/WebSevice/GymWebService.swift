//
//  GymWebService.swift
//  CurveUserApp
//
//  Created by fluper on 27/01/25.
//

import Foundation
import UIKit
import Alamofire

extension WebService{
    func allGymCategoryList(long:Double, lat:Double, Search:String, completion:@escaping([AllGymCategoryDataModel])->Void) {
        let endpoint = NetworkURL.custom("\("/user/gym/getHomePageGym?long=")\(long)\("&lat=")\(lat)\("&search=")\(Search)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [AllGymCategoryDataModel].self) { result, code in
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
    
    func gymFavouriteAddRemove(gymId:String, completion:@escaping (EmptyModel)-> Void) {
        let endpoint = NetworkURL.custom("\("/user/gym/toggleWishlist/")\(gymId)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: EmptyModel.self) { result, code in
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
    
    func getGymListByCategory(categoryId:String, long:Double, lat:Double, Search:String, completion:@escaping(AllGymCategoryDataModel)->Void) {
        let endpoint = NetworkURL.custom("\("/user/gym/getByCategory/")\(categoryId)\("?long=")\(long)\("&lat=")\(lat)\("&search=")\(Search)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: AllGymCategoryDataModel.self) { result, code in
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
    
    
    func getAllGymListByOffer(offerId:String, long:Double, lat:Double, Search:String, completion:@escaping([gymDataModel])->Void) {
        let endpoint = NetworkURL.custom("\("/user/gym/")\(offerId)\("/offers?lat=")\(lat)\("&long=")\(long)\("&search=")\(Search)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [gymDataModel].self) { result, code in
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
    
    func getGymFavouriteList(lat:Double, long:Double, completion:@escaping([wishlistGymModel])->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/gym/listWishlistedGyms?long=")\(long)\("&lat=")\(lat)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [wishlistGymModel].self) { result, code in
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
    
    func getGymDetail(gymId:String, lat:Double, long:Double, completion:@escaping(gymDataModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/gym/getById/")\(gymId)\("?long=")\(long)\("&lat=")\(lat)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: gymDataModel.self) { result, code in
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
    
    func addToCartGymPackage(dict:[String:Any], completion:@escaping(GymPackageAddToCartModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.addToCartGymPackage), requestMethod: .post, requestParams: dict, requestModel: GymPackageAddToCartModel.self) { result, code in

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
    
    func getSingleCartGymPackage(cartId:String, lat:Double, long:Double, completion:@escaping(GymPackageSingleCartModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/gym/getCartItem/")\(cartId)\("?long=")\(long)\("&lat=")\(lat)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: GymPackageSingleCartModel.self) { result, code in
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
    
    func getViewCartGymPackage(gymId:String, completion:@escaping(GymPackageAddToCartModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/gym/getCartItemByGymId/")\(gymId)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: GymPackageAddToCartModel.self) { result, code in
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
    
    func getCartGymPackage(completion:@escaping([GymPackageSingleCartModel])->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.getCartGymPackage), requestMethod: .get, requestModel: [GymPackageSingleCartModel].self) { result, code in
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
    
    func deleteGymPackageCart(cartID:String, completion:@escaping(EmptyModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/gym/")\(cartID)")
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
    
    func getGymPackagePromoCode(gymID:String, search:String, completion:@escaping([GymPackagePromoCodeModel])->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/gym/getGymOffers/")\(gymID)\("?search=")\(search)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: [GymPackagePromoCodeModel].self) { result, code in
            CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showSimpleAlert(msg: error)
                    }
                    return
                }
              //  CommonUtils.showToast(message: message ?? "")
                completion(response)
            }
        }
    }
    
    func applyGymPromocode(dict:[String:Any], completion:@escaping(ApplyGymPromocodeModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.applyGymPromocode), requestMethod: .post, requestParams: dict, requestModel: ApplyGymPromocodeModel.self) { result, code in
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
    
    func createGymPackageOrder(dict:[String:Any], completion:@escaping(checkoutGymModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.checkoutGymPackageOrder), requestMethod: .post, requestParams: dict, encoding: JSONEncoding.default, requestModel: checkoutGymModel.self) { result, code in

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
    
    func rateGymPackage(dict:[String:Any], completion:@escaping(ratingGymModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.rateGymPackage), requestMethod: .post, requestParams: dict, requestModel: ratingGymModel.self) { result, code in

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
    
    func getGymSubscriptions(completion:@escaping([getSubscriptionsModel])->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.getSubscriptions), requestMethod: .get, requestModel: [getSubscriptionsModel].self) { result, code in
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
    
    func upgradeGymPackage(subscriptionId:String, completion:@escaping(upgradeGymModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/gym/renewSubscription/")\(subscriptionId)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: upgradeGymModel.self) { result, code in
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
    
    //http://157.241.64.194:5000/api/v1/user/loyaltypoints/6911ba2f0a518e81aaf17319
    func getLoyaltyReward(userId: String, completion: @escaping(LoyaltyModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("/user/loyaltypoints/\(userId)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: LoyaltyModel.self) { result, code in
            CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response,message ,error in
                guard let response = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showSimpleAlert(msg: error)
                    }
                    return
                }
                //CommonUtils.showToast(message: message ?? "")
                completion(response)
            }
        }
    }
    
    func addRaiseComplaintService(params:[String:Any], completion:@escaping(EmptyModel)->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.support), requestMethod: .post, requestParams: params, encoding: JSONEncoding.default, requestModel: EmptyModel.self) { result, code in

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
    
    func getCustomerSupportList(service:Int,completion:@escaping(CustomerSupportModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("/user/support/getSupport?service=\(service)")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: CustomerSupportModel.self) { result, code in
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
}
