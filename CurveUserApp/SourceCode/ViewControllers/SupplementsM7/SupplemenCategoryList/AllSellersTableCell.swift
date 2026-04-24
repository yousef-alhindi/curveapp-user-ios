//
//  AllSellersTableCell.swift
//  CurveUserApp
//
//  Created by fluper on 26/12/24.
//

import UIKit

class AllSellersTableCell: UITableViewCell {

    @IBOutlet weak var imgSupplement: CustomImageView!
    @IBOutlet weak var viewFav: CustomView!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var lblRating: UILabel!
    @IBOutlet weak var lblDistance: UILabel!
    @IBOutlet weak var lblDeliveryFee: UILabel!
    @IBOutlet weak var btnFavourite: UIButton!
    @IBOutlet weak var viewDeliveryFee: CustomView!
    var favCallBack:(()->())?
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    @IBAction func btnTapFavourite(_ sender: UIButton) {
        self.favCallBack?()
    }
}
