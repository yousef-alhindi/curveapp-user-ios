//
//  AdminPackageRestroTableCell.swift
//  CurveUserApp
//
//  Created by fluper on 27/11/24.
//

import UIKit

class AdminPackageRestroTableCell: UITableViewCell {
    
    @IBOutlet weak var lblRestroName: UILabel!
    @IBOutlet weak var lblDaysLeft: UILabel!
    @IBOutlet weak var lblStartDate: UILabel!
    @IBOutlet weak var lblEndDate: UILabel!
    @IBOutlet weak var lblMigrate: UILabel!
    @IBOutlet weak var lblSuspended: UILabel!
    @IBOutlet weak var verticalSpaceDottedLine: NSLayoutConstraint!
    
    var viewDetailCallBack:(()->())?

    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
    
    @IBAction func btnTapViewDetails(_ sender: UIButton) {
        viewDetailCallBack?()
    }
}
