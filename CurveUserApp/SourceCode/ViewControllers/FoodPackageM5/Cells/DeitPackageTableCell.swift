//
//  DeitPackageTableCell.swift
//  CurveUserApp
//
//  Created by fluper on 11/10/24.
//

import UIKit

class DeitPackageTableCell: UITableViewCell {

    @IBOutlet weak var imgPackage: UIImageView!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var lblDescription: UILabel!
    @IBOutlet weak var lblTermAndCondition: UILabel!
    @IBOutlet weak var btnWeekly: UIButton!{
        didSet{
            self.btnWeekly.layer.cornerRadius = 14
            self.btnWeekly.layer.maskedCorners = [.layerMinXMaxYCorner]
        }
    }
    @IBOutlet weak var btnMonthly: UIButton!{
        didSet{
            self.btnMonthly.layer.cornerRadius = 14
            self.btnMonthly.layer.maskedCorners = [.layerMaxXMaxYCorner]
        }
    }
    
    var viewMoreCallBack:(()->())?
    var weeklyCallBack:(()->())?
    var monthlyCallBack:(()->())?
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }

    @IBAction func btnTapViewMore(_ sender: UIButton) {
        self.viewMoreCallBack?()
    }
    
    @IBAction func btnTapWeekly(_ sender: UIButton) {
        self.weeklyCallBack?()
    }
    
    @IBAction func btnTapMonthly(_ sender: UIButton) {
        self.monthlyCallBack?()
    }
    
}
