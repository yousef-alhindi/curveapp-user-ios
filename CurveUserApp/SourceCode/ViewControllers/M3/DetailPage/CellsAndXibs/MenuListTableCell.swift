//
//  MenuListTableCell.swift
//  CurveUserApp
//
//  Created by fluper on 22/05/24.
//

import UIKit

class MenuListTableCell: UITableViewCell {

    @IBOutlet weak var lblDishName: UILabel!
    @IBOutlet weak var lblNoumberOfDish: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
