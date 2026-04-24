//
//  MyGymPackageTableCell.swift
//  CurveUserApp
//
//  Created by Shweta Singh on 17/05/25.
//

import UIKit
import Cosmos

class MyGymPackageTableCell: UITableViewCell {

    @IBOutlet weak var lblExpired: UILabel!
    @IBOutlet weak var lblGymName: UILabel!
    @IBOutlet weak var lblPackageName: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var lblDateTime: UILabel!
    @IBOutlet weak var lblDescription: UILabel!
    @IBOutlet weak var lblStartDate: UILabel!
    @IBOutlet weak var lblEndDate: UILabel!
    @IBOutlet weak var lblTermsCondition: UILabel!
    @IBOutlet weak var viewRating: CosmosView!
    @IBOutlet weak var btnRate: CustomButton!
    @IBOutlet weak var btnUpgrade: CustomButton!
    @IBOutlet weak var viewBottom: UIView!
    @IBOutlet weak var lblDuration: UILabel!
    @IBOutlet weak var verticalSpaceName: NSLayoutConstraint!
    @IBOutlet weak var bottomSpaceTC: NSLayoutConstraint!
    
    var rateCallBack:(()->())?
    var upgradeCallBack:(()->())?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }

    @IBAction func btnTapRate(_ sender: UIButton) {
        self.rateCallBack?()
    }
    
    @IBAction func btnTapUpgrade(_ sender: UIButton) {
        self.upgradeCallBack?()
    }
}
