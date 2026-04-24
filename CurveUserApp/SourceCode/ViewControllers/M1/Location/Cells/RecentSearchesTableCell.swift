//
//  RecentSearchesTableCell.swift
//  CurveUserApp
//
//  Created by fluper on 23/04/24.
//

import UIKit

class RecentSearchesTableCell: UITableViewCell {

    @IBOutlet weak var lblAddress: UILabel!
    
    var crossCallBack:(()->())?
    
    override func awakeFromNib() {
        super.awakeFromNib()
       
    }

    @IBAction func btnTapCross(_ sender: UIButton) {
        self.crossCallBack?()
    }
}
