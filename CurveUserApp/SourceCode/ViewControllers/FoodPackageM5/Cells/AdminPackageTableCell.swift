//
//  AdminPackageTableCell.swift
//  CurveUserApp
//
//  Created by fluper on 11/10/24.
//

import UIKit

class AdminPackageTableCell: UITableViewCell {
    
    @IBOutlet weak var imgPackage: UIImageView!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var lblDescription: UILabel!
    @IBOutlet weak var lblTermAndCondition: UILabel!
    @IBOutlet weak var lblRestCount: UILabel!
    @IBOutlet weak var lblPackageType: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
}
