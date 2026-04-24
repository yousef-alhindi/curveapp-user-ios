//
//  FoodPackageActiveTableCell.swift
//  CurveUserApp
//
//  Created by fluper on 15/11/24.
//

import UIKit

class FoodPackageActiveTableCell: UITableViewCell {

    @IBOutlet weak var btnViewOrder: CustomButton!
    @IBOutlet weak var btnRateOrder: CustomButton!
    @IBOutlet weak var btnRenew: CustomButton!
    @IBOutlet weak var viewStatus: CustomView!
    @IBOutlet weak var lblRestroName: UILabel!
    @IBOutlet weak var lblPlan: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var lblPackageType: UILabel!
    @IBOutlet weak var lblStatus: UILabel!
    @IBOutlet weak var lblDate: UILabel!
    @IBOutlet weak var dateStackView: UIStackView!
    @IBOutlet weak var lblStartDate: UILabel!
    @IBOutlet weak var widthViewDetailBtn: NSLayoutConstraint!
    @IBOutlet weak var lblMigrate: UILabel!
    @IBOutlet weak var lblPackageSuspend: UILabel!
    @IBOutlet weak var verticalSpaceDottedLine: NSLayoutConstraint!
    
    var rateCallBack:(()->())?
    var viewOrderCallBack:(()->())?
    var renewCallBack:(()->())?
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    @IBAction func btnTapRateOrder(_ sender: UIButton) {
        self.rateCallBack?()
    }
    
    @IBAction func btnTapViewOrder(_ sender: UIButton) {
        self.viewOrderCallBack?()
    }
    
    @IBAction func btnTapRenew(_ sender: UIButton) {
        self.renewCallBack?()
    }
}
