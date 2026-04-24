import Foundation
import UIKit

class WebService {
    static let sharedInstance = WebService()
    
    typealias ResultHandler<T:Decodable> = (Result<T, NetworkError>) -> Void
    
    func evaluateWebServiceResponse<T: Decodable>(response: Result<BaseResponse<T>, NetworkError>,
                                                  completion:((_ response:T?, _ message:String?, _ error:String?)->())?) {
        
        switch response {
        case .success(let model):
            completion?(model.data, model.message, nil)
        case .failure(let err):
            switch err {
            case .invalidResponse(let errorResponse):
                if let errorResponse {
                    completion?(nil, nil, getPrintableError(err: errorResponse))
                } else {
                    completion?(nil, nil, err.localizedDescription)
                }
            case .sessionExpired:
                UIApplication.shared.topViewController()?.showSimpleAlert(msg: AlertConstant.sessionExpired.value().localiz(), completion: {
                    kSharedSceneDelegate.logoutUser()
                })
                break
            default:
                completion?(nil, nil, err.localizedDescription)
            }
        }
    }
    
    private func getPrintableError(err:ErrorResponse) -> String? {
        var msg = ""
        if let title = err.message {
            msg = title
        }
        if let details = err.detail {
            let detail = details.map({$0.message})
            detail.forEach { error in
                if let error {
                    msg += "\n"
                    msg += error
                }
            }
        }
        return msg
    }
    
    
    func getFaqList(completion:@escaping([FaqDataModel])->Void) {
        CommonUtils.showHud(show: true)
        NetworkManager.shared.request(withAPI: .endpoint(.getFaq), requestMethod: .get, requestModel: [FaqDataModel].self) { result, code in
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
    
    
    func getCMSData(type:Int, completion:@escaping(CMSDataModel)->Void) {
        CommonUtils.showHud(show: true)
        let endpoint = NetworkURL.custom("\("/user/cms/getcms?type=")\(type)\("&service=1")")
        NetworkManager.shared.request(withAPI: endpoint, requestMethod: .get, requestModel: CMSDataModel.self) { result, code in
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
