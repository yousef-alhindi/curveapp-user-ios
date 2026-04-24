//
//  AuthenticationWebService.swift
//  CurveUserApp
//
//  Created by fluper on 01/05/24.
//

import Foundation
import UIKit

extension WebService {
    func loginService(withParams dictParams: Dictionary<String, Any>,
                      completion:@escaping (_ user:LoginModel)-> Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.auth), requestMethod: .post, requestParams: dictParams, requestModel: LoginModel.self) { result, code in
            
            CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response, message,error in
                guard let user = response else {
                    if let error {
                        UIApplication.shared.topViewController()?.showAlert(msg: error)
                    }
                    return
                }
                kSharedUserDefaults.saveValue(Key: .accessToken, value: String.getString(user.accessToken))
                CommonUtils.showToast(message: message ?? "")
                print(user)
                completion(user)
            }
        }
    }
    
    func verifyOTP(withParams dictParams: Dictionary<String, Any>,
                   completion:@escaping (_ user:User)-> Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.otp), requestMethod: .post, requestParams: dictParams, requestModel: User.self) { result, code in
            
            CommonUtils.showHud(show: false)
            
            self.evaluateWebServiceResponse(response: result) { response, message,error in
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
    
    func resendOTP(completion:@escaping (_ user:ResendOtpModel)-> Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.otp), requestMethod: .get, requestParams: [:], requestModel: ResendOtpModel.self) { result, code in
            CommonUtils.showHud(show: false)
            self.evaluateWebServiceResponse(response: result) { response, message,error in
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
    
    func createAccount(withParams dictParams: Dictionary<String, Any>,
                       completion:@escaping (_ user:User)-> Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.completeProfile), requestMethod: .patch, requestParams: dictParams, requestModel: User.self) { result, code in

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
 
}
