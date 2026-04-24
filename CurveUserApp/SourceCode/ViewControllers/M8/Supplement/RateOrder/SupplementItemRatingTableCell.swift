//
//  SupplementItemRatingTableCell.swift
//  CurveUserApp
//
//  Created by fluper on 16/01/25.
//

import UIKit
import Cosmos
import IQKeyboardManagerSwift

class SupplementItemRatingTableCell: UITableViewCell {
    
    @IBOutlet weak var lblItemName: UILabel!
    @IBOutlet weak var ratingView: CosmosView!
    @IBOutlet weak var txtReview: IQTextView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }

    
}
