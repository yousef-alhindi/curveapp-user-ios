//
//  FoodItemRatingTableViewCell.swift
//  CurveUserApp
//
//  Created by fluper on 16/01/25.
//

import UIKit

class FoodItemRatingTableViewCell: UITableViewCell {
    @IBOutlet weak var lblDishName: UILabel!
    @IBOutlet weak var btnLikeRating: UIButton!
    @IBOutlet weak var btnDislikeRating: UIButton!
    
    var likeCallBack:(()->())?
    var dislikeCallBack:(()->())?
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }

    @IBAction func btnTapLike(_ sender: UIButton) {
        self.likeCallBack?()
    }
    
    @IBAction func btnTapDislike(_ sender: UIButton) {
        self.dislikeCallBack?()
    }
}
