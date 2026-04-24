//
//  RateAdminRestroVC.swift
//  CurveUserApp
//
//  Created by fluper on 27/11/24.
//

import UIKit
import Cosmos
import IQKeyboardManagerSwift

class RateAdminRestroVC: UIViewController {

    @IBOutlet weak var tblRating: UITableView!
    @IBOutlet weak var btnSubmit: CustomButton!
    
    var ratingData:RateFoodPackageModel?
    var orderId:String?
    var ratingArray: [[String: Any]] = []
    var restId:String?
    var restaurant:[RestaurentAdminModel] = []
    var adminRestroRatingScreenType = 0
    var ratingDataArr:[ratingFoodPackageModel] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tblRating.showsVerticalScrollIndicator = false
    }
    
    override func viewWillAppear(_ animated: Bool) {
        setUpData()
    }
    
    func setUpData(){
        if adminRestroRatingScreenType == 0{
            self.btnSubmit.isHidden = false
        }else if adminRestroRatingScreenType == 1{
            self.btnSubmit.isHidden = true
        }
    }

    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapSubmit(_ sender: UIButton) {
        ratingArray.removeAll()
           for i in 0..<tblRating.numberOfRows(inSection: 0) {
               let indexPath = IndexPath(row: i, section: 0)
               if let cell = tblRating.cellForRow(at: indexPath) as? RateAdminRestroTableCell {
                   let params: [String: Any] = [
                       "restId": restaurant[indexPath.row]._id ?? "",
                       "star": cell.viewRating.rating,
                       "review": cell.txtViewReview.text ?? ""
                   ]
                   ratingArray.append(params)
               }
           }
           // Validate and submit the ratings
           if validateAllCells() {
               rateRestroAdminPackageApi()
           } else {
               showAlert(msg: "Please give rating to the Restaurants.".localiz())
           }
    }
    
    func validateAllCells() -> Bool {
        for i in 0..<tblRating.numberOfRows(inSection: 0) {
            let indexPath = IndexPath(row: i, section: 0)
            if let cell = tblRating.cellForRow(at: indexPath) as? RateAdminRestroTableCell {
                
                if cell.viewRating.rating == 0 {
                    return false
                }
            }
        }
        return true
    }
}

extension RateAdminRestroVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return restaurant.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let obj = restaurant[indexPath.row]
       
        let cell = tblRating.dequeueReusableCell(withIdentifier: "RateAdminRestroTableCell", for: indexPath) as! RateAdminRestroTableCell
        cell.lblRestroName.text = obj.resName
        if adminRestroRatingScreenType == 1{
            let rating = ratingDataArr[indexPath.row]
            cell.txtViewReview.text = rating.review
            cell.txtViewReview.isUserInteractionEnabled = false
            cell.viewRating.rating = rating.star ?? 0
            cell.viewRating.isUserInteractionEnabled = false
        }
        return cell
    }
}

//MARK: API Integration
extension RateAdminRestroVC{
    private func rateRestroAdminPackageApi() {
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

class RateAdminRestroTableCell: UITableViewCell{
    
    @IBOutlet weak var lblRestroName: UILabel!
    @IBOutlet weak var viewRating: CosmosView!
    @IBOutlet weak var txtViewReview: IQTextView!
    
}
