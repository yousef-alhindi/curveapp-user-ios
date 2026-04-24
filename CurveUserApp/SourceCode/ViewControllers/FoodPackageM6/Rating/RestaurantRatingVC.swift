//
//  RestaurantRatingVC.swift
//  CurveUserApp
//
//  Created by fluper on 18/11/24.
//

import UIKit
import IQKeyboardManagerSwift
import Cosmos

class RestaurantRatingVC: UIViewController {
    
    @IBOutlet weak var viewRating: CosmosView!
    @IBOutlet weak var txtReview: IQTextView!
    @IBOutlet weak var btnSubmit: CustomButton!
    
    var ratingData:RateFoodPackageModel?
    var orderId:String?
    var ratingArray: [[String: Any]] = []
    var restId:String?
    var restroRatingScreenType = 0
    var ratingDataArr:[ratingFoodPackageModel] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()

    }
    override func viewWillAppear(_ animated: Bool) {
        self.setUpData()
    }
    
    func setUpData(){
        if restroRatingScreenType == 0{
            btnSubmit.isHidden = false
        }else if restroRatingScreenType == 1{
            btnSubmit.isHidden = true
            txtReview.isUserInteractionEnabled = false
            viewRating.isUserInteractionEnabled = false
            viewRating.rating = ratingDataArr.first?.star ?? 0
            self.txtReview.text = ratingDataArr.first?.review
        }
    }
    
    //MARK: Field Validation
    func validField() -> Bool{
        var errorMessage : AlertConstant = .none
        if self.viewRating.rating == 0{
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
            self.rateRestroPackageApi()
        }
       
    }
}

//MARK: API Integration
extension RestaurantRatingVC{
    private func rateRestroPackageApi() {
        let params: [String: Any] = [
            "restId": restId ?? "",
            "star": viewRating.rating,
            "review":self.txtReview.text ?? ""
        ]
        
        self.ratingArray.append(params)
        
        let param:[String:Any] = [APIKeys.userId:Global.shared.user?.Id ?? "",
                                  APIKeys.orderId:orderId ?? "",
                                  APIKeys.ratings:ratingArray
        ]
        
        WebService.sharedInstance.RateFoodPackage(dict: param) { add in
            self.ratingData  = add
            let vc = DeleteAccountPopUpVC.instantiate(fromAppStoryboard: .Home)
            vc.modalTransitionStyle = .crossDissolve
            vc.modalPresentationStyle = .overFullScreen
            vc.popUpScreenType = 5
            vc.deleteCallBack = {
                kSharedSceneDelegate.navigateToHomeVcSelecterIndex(selectedIndex: 1)
            }
            self.navigationController?.present(vc, animated: true)
        }
        
    }
}
