//
//  GymCategoryCollectionCell.swift
//  CurveUserApp
//
//  Created by fluper on 15/01/25.
//

import UIKit

class GymCategoryCollectionCell: UICollectionViewCell {

    @IBOutlet weak var imgGym: CustomImageView!
    @IBOutlet weak var lblGymName: UILabel!
    @IBOutlet weak var lblDeliveryFee: UILabel!
    @IBOutlet weak var lblDistance: UILabel!
    @IBOutlet weak var viewFav: CustomView!
    @IBOutlet weak var btnFavourite: UIButton!
    
    var favCallBack:(()->())?
    var gymData: gymDataModel?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
    
    func configureGym(gym: gymDataModel?){
       self.imgGym.sd_setImage(with: URL(string: String.getString(gym?.addressDetails?.gymLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
        self.lblGymName.text = gym?.name
       self.lblDeliveryFee.text = "KD " + String.getString(gym?.deliveryAmount)
        let distance = gym?.distanceInKm ?? 0.0
        var formattedAmount = String(format: "%.2f", distance)
        self.lblDistance.text = String.getString(distance) + " kms"
    }

    @IBAction func btnTapFav(_ sender: UIButton) {
        favCallBack?()
    }
}
