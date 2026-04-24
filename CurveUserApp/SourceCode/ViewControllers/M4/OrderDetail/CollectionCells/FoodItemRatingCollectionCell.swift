//
//  FoodItemRatingCollectionCell.swift
//  CurveUserApp
//
//  Created by fluper on 24/09/24.
//

import UIKit
import Cosmos

class FoodItemRatingCollectionCell: UICollectionViewCell {
    @IBOutlet weak var lblItemName: UILabel!
    @IBOutlet weak var imgLikeDislike: UIImageView!
    @IBOutlet weak var viewItemRating: CosmosView!
    
    @IBOutlet weak var view1: UIView!
    @IBOutlet weak var view2: UIView!
    
    @IBOutlet weak var lblSupplementItemName: UILabel!
}
