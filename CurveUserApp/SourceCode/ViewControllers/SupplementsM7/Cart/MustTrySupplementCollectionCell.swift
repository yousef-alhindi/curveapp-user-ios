//
//  MustTrySupplementCollectionCell.swift
//  CurveUserApp
//
//  Created by fluper on 18/12/24.
//

import UIKit

class MustTrySupplementCollectionCell: UICollectionViewCell {

    @IBOutlet weak var imgItem: UIImageView!
    @IBOutlet weak var lblItemName: UILabel!
    @IBOutlet weak var lblQuantityAndPrice: UILabel!
    @IBOutlet weak var btnAddTocart: UIButton!
    
    var addToCartCallBack:(()->())?
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }

    @IBAction func btnTapAddToCart(_ sender: UIButton) {
        self.addToCartCallBack?()
    }
    
}
