//
//  ApplyPromocodeVC.swift
//  CurveUserApp
//
//  Created by fluper on 17/09/24.
//

import UIKit
enum HasPromocodePageCame{
    case foodPackage, gymPackage
}
class ApplyPromocodeVC: UIViewController {

    @IBOutlet weak var tblPromocode: UITableView!
    @IBOutlet weak var lblNoDataFound: UILabel!
    
    var promocodeList: [PromoCodeDataModel]?
    var id = ""
    var promocodeCallBack:((String, String)->())?
    var isPromoCode = false
    var gymPackagePromocodeList: [GymPackagePromoCodeModel]?
    var promoCode:HasPromocodePageCame?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.tblPromocode.showsVerticalScrollIndicator = false
    }
    
    override func viewWillAppear(_ animated: Bool) {
        switch promoCode {
        case .foodPackage:
            self.getPromocodeListApi(restID: id, isRestaurantPromocode: isPromoCode)
        case .gymPackage:
            self.getGymPackageOfferListApi(gymID: id, search: "")
        default:
            break
        }
    }

    @IBAction func btnTapback(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapApply(_ sender: UIButton) {
       // self.promocodeCallBack?(obj?._id ?? "", obj?.name ?? "")
    }
}

extension ApplyPromocodeVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch promoCode {
        case .foodPackage:
            return promocodeList?.count ?? 0
        case .gymPackage:
            return gymPackagePromocodeList?.count ?? 0
        default:
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch promoCode {
        case .foodPackage:
            let obj = promocodeList?[indexPath.row]
            let cell = tblPromocode.dequeueReusableCell(withIdentifier: "PromocodeTableCell", for: indexPath) as! PromocodeTableCell
            cell.lblTitle.text = obj?.offerDetails?.promoCode
            if let timestampString = obj?.offerDetails?.endDate,
               let timestamp = Double(timestampString) {
                let date = Date(timeIntervalSince1970: timestamp / 1000)
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "dd MMM, yyyy"
                let formattedDate = dateFormatter.string(from: date)
                cell.lblValidityDate.text = "Valid till: " + formattedDate
            } else {
                cell.lblValidityDate.text = "N/A"
            }
            cell.lblDescription.text = obj?.offerDetails?.termAndCondition
            if obj?.offerDetails?.percentDiscountValue != 0{
                if let discountValue = obj?.offerDetails?.percentDiscountValue {
                    cell.lblPercentageOff.text = "GET \(discountValue)% OFF"
                }
            }else if obj?.offerDetails?.flatDiscountValue != 0{
                if let discountValue = obj?.offerDetails?.flatDiscountValue {
                    cell.lblPercentageOff.text = "GET \(discountValue) FLAT OFF"
                }
            }else if obj?.offerDetails?.bogoValues?.buy != 0 && obj?.offerDetails?.bogoValues?.get != 0{
                cell.lblPercentageOff.text = "BUY \(String.getString(obj?.offerDetails?.bogoValues?.buy)) GET \(String.getString(obj?.offerDetails?.bogoValues?.get)) OFF"
            }
            
            cell.promocodeApplyCallBack = {
                self.promocodeCallBack?(obj?.offerDetails?._id ?? "", obj?.offerDetails?.promoCode ?? "")
                self.navigationController?.popViewController(animated: true)
            }
            return cell
        case .gymPackage:
            let obj = gymPackagePromocodeList?[indexPath.row]
            let cell = tblPromocode.dequeueReusableCell(withIdentifier: "PromocodeTableCell", for: indexPath) as! PromocodeTableCell
            cell.lblTitle.text = obj?.promoCode
            cell.lblDescription.text = obj?.termAndCondition
            if let timestampString = obj?.endDate,
               let timestamp = Double(timestampString) {
                let date = Date(timeIntervalSince1970: timestamp / 1000)
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "dd MMM, yyyy"
                let formattedDate = dateFormatter.string(from: date)
                cell.lblValidityDate.text = "Valid till: " + formattedDate
            } else {
                cell.lblValidityDate.text = "N/A"
            }
            if obj?.percentDiscountValue != 0{
                if let discountValue = obj?.percentDiscountValue {
                    cell.lblPercentageOff.text = "GET \(discountValue)% OFF"
                }
            }else if obj?.flatDiscountValue != 0{
                if let discountValue = obj?.flatDiscountValue {
                    cell.lblPercentageOff.text = "GET \(discountValue) FLAT OFF"
                }
            }else if obj?.bogoValues?.buy != 0 && obj?.bogoValues?.get != 0{
                cell.lblPercentageOff.text = "BUY \(String.getString(obj?.bogoValues?.buy)) GET \(String.getString(obj?.bogoValues?.get)) OFF"
            }
            
            cell.promocodeApplyCallBack = {
                self.promocodeCallBack?(obj?._id ?? "", obj?.promoCode ?? "")
                self.navigationController?.popViewController(animated: true)
            }
            return cell
        default:
            break
        }
      return UITableViewCell()
    }
}

extension ApplyPromocodeVC{
    //MARK: food promoCode
    private func getPromocodeListApi(restID:String, isRestaurantPromocode:Bool) {
        WebService.sharedInstance.getPromoCodeList(RestaurantId: restID, isRestaurantPromocode: isRestaurantPromocode) { list in
            self.promocodeList = list
            self.lblNoDataFound.isHidden = self.promocodeList?.count ?? 0 > 0
            self.tblPromocode.reloadData()
        }
    }
    //MARK: Gym pacakge
    private func getGymPackageOfferListApi(gymID:String, search:String) {
        WebService.sharedInstance.getGymPackagePromoCode(gymID: gymID, search: search) { list in
            self.gymPackagePromocodeList = list
            self.lblNoDataFound.isHidden = self.gymPackagePromocodeList?.count ?? 0 > 0
            self.tblPromocode.reloadData()
        }
    }
}

class PromocodeTableCell: UITableViewCell{
    
    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var viewSide: UIView!{
        didSet{
            self.viewSide.layer.cornerRadius = 8
            self.viewSide.layer.maskedCorners = [.layerMinXMinYCorner, .layerMinXMaxYCorner]
        }
    }
    @IBOutlet weak var lblValidityDate: UILabel!
    @IBOutlet weak var lblDescription: UILabel!
    @IBOutlet weak var lblPercentageOff: UILabel!{
        didSet{
            lblPercentageOff.transform = CGAffineTransform(rotationAngle: -CGFloat.pi / 2)
        }
    }
    
    var promocodeApplyCallBack:(()->())?
    
    
    @IBAction func btnTapApply(_ sender: UIButton) {
        self.promocodeApplyCallBack?()
    }
}
