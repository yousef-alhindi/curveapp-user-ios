//
//  SupplementCategoryCollectionCell.swift
//  CurveUserApp
//
//  Created by fluper on 26/12/24.
//

import UIKit

class SupplementCategoryCollectionCell: UICollectionViewCell {

    @IBOutlet weak var viewFavourite: CustomView!
    @IBOutlet weak var btnFavourite: UIButton!
    @IBOutlet weak var imgRestro: CustomImageView!
    @IBOutlet weak var lblRestroName: UILabel!
    @IBOutlet weak var lblRating: UILabel!
    @IBOutlet weak var lblDistance: UILabel!
    @IBOutlet weak var lblDeliveryTime: UILabel!
    @IBOutlet weak var lblRestroType: UILabel!
    @IBOutlet weak var lblDeliveryFee: UILabel!
    
    var favCallBack:(()->())?
    var supplementSeller: supplementSellersModel?
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    func configureSupplement(supplement: supplementSellersModel?){
        self.imgRestro.sd_setImage(with: URL(string: String.getString(supplement?.addressDetails?.supLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
        self.lblRestroName.text = supplement?.name
        self.lblDeliveryFee.text = "KD " + String.getString(supplement?.deliveryAmount)
        let distance = supplement?.distanceInKm ?? 0.0
        var formattedAmount = String(format: "%.2f", distance)
        self.lblDistance.text = String.getString(distance) + " kms"
    }

    @IBAction func btnTapFavourite(_ sender: UIButton) {
        self.favCallBack?()
    }
}
