//
//  SupplementProductsCollectionCell.swift
//  CurveUserApp
//
//  Created by fluper on 24/12/24.
//

import UIKit

class SupplementProductsCollectionCell: UICollectionViewCell {
    
    @IBOutlet weak var btnAddToCart: UIButton!
    @IBOutlet weak var imgProduct: CustomImageView!
    @IBOutlet weak var lblProductName: UILabel!
    @IBOutlet weak var lblSize: UILabel!
    @IBOutlet weak var lblRating: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var viewQuantity: CustomView!
    @IBOutlet weak var lblQuantity: UILabel!
    @IBOutlet weak var lblOriginalPrice: UILabel!
    
    var addToCartCallBack:(()->())?
    var decreaseCallBack:(()->())?
    var increaseCallBack:(()->())?
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    @IBAction func btnTapAddToCart(_ sender: UIButton) {
        self.addToCartCallBack?()
    }
    
    @IBAction func btnTapDecrease(_ sender: UIButton) {
        self.decreaseCallBack?()
    }
    
    @IBAction func btnTapIncrease(_ sender: UIButton) {
        self.increaseCallBack?()
    }
}
