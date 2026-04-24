//
//  SupplementBundleCollectionCell.swift
//  CurveUserApp
//
//  Created by fluper on 24/12/24.
//

import UIKit

class SupplementBundleCollectionCell: UICollectionViewCell {
    
    @IBOutlet weak var lblBundleName: UILabel!
    @IBOutlet weak var lblDescription: UILabel!
    @IBOutlet weak var imgProduct: UIImageView!
    @IBOutlet weak var lblProductQuantity: UILabel!
    @IBOutlet weak var btnAddTocart: UIButton!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var viewQuantity: CustomView!
    @IBOutlet weak var lblQuantity: UILabel!
    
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
