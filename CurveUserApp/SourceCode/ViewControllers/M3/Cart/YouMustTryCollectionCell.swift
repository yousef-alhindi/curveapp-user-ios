//
//  YouMustTryCollectionCell.swift
//  CurveUserApp
//
//  Created by fluper on 16/05/24.
//

import UIKit

class YouMustTryCollectionCell: UICollectionViewCell {

    @IBOutlet weak var imgDish: UIImageView!
    @IBOutlet weak var imgDishType: UIImageView!
    @IBOutlet weak var lblDishName: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var viewQuantity: UIView!
    @IBOutlet weak var lblQuantity: UILabel!
    @IBOutlet weak var btnAddImg: UIButton!
    @IBOutlet weak var btnDecreaseImg: UIButton!
    @IBOutlet weak var btnIncreaseImg: UIButton!
    
    var addToCartCallBack:(()->())?
    var decreaseCallBack:(()->())?
    var increaseCallBack:(()->())?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    @IBAction func btnTapAdd(_ sender: UIButton) {
        self.addToCartCallBack?()
    }
    
    @IBAction func btnTapDecrease(_ sender: UIButton) {
        self.decreaseCallBack?()
    }
    
    @IBAction func btnTapIncrease(_ sender: UIButton) {
        self.increaseCallBack?()
    }
    
    
}
