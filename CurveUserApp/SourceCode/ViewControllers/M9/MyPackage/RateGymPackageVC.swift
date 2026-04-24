//
//  RateGymPackageVC.swift
//  CurveUserApp
//
//  Created by shweta singh on 06/02/25.
//

import UIKit
import Cosmos
import IQKeyboardManagerSwift

class RateGymPackageVC: UIViewController {

    @IBOutlet weak var viewRating: CosmosView!
    @IBOutlet weak var txtReview: IQTextView!
    
    var ratingData:ratingGymModel?
    var subscriptionId:String?
    
    override func viewDidLoad() {
        super.viewDidLoad()

    }
    func validField() -> Bool{
        var errorMessage : AlertConstant = .none
        if self.viewRating.rating == 0{
            errorMessage = .gymRating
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
            self.rateGymPackageApi(subscriptionId: subscriptionId ?? "")
        }
    }
    
}
//MARK: Api Integration
extension RateGymPackageVC{
    private func rateGymPackageApi(subscriptionId:String) {
        let param:[String:Any] = ["subscriptionId": subscriptionId,
                                  "rating": viewRating.rating,
                                  APIKeys.review:self.txtReview.text ?? ""]
        WebService.sharedInstance.rateGymPackage(dict: param) { add in
            self.ratingData  = add
            let vc = DeleteAccountPopUpVC.instantiate(fromAppStoryboard: .Home)
            vc.popUpScreenType = 3
            vc.modalTransitionStyle = .crossDissolve
            vc.modalPresentationStyle = .overFullScreen
            vc.deleteCallBack = {
                self.dismiss(animated: true,completion: {
                    kSharedAppDelegate.myPackageType = 1
                    kSharedSceneDelegate.navigateToHomeVcSelecterIndex(selectedIndex: 1)
                })
            }
            self.navigationController?.present(vc, animated: true)

        }
    }
}
