//
//  RestaurantImageCollectionCell.swift
//  CurveUserApp
//
//  Created by fluper on 15/05/24.
//

import UIKit

class RestaurantImageCollectionCell: UICollectionViewCell {
    
    @IBOutlet weak var imgRestaurant: UIImageView!
    @IBOutlet weak var btnFavourite: UIButton!
    @IBOutlet weak var viewFav: CustomView!
    
    var addFavCallBack:(()->())?
    

    @IBAction func btnTapFavourite(_ sender: UIButton) {
        //sender.isSelected = !sender.isSelected
        self.addFavCallBack?()
    }
    
}
