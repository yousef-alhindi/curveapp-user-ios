//
//  RecommendedCollectionCell.swift
//  CurveUserApp
//
//  Created by fluper on 15/05/24.
//

import UIKit

class RecommendedCollectionCell: UICollectionViewCell {
    
    @IBOutlet weak var imgFood: UIImageView!
    @IBOutlet weak var lblDishName: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var imgDishType: UIImageView!
    @IBOutlet weak var lblDescription: UILabel!
    @IBOutlet weak var lblQuantity: UILabel!
    @IBOutlet weak var viewQuantity: UIView!
    @IBOutlet weak var btnAdd: UIButton!
    @IBOutlet weak var btnSubtractImg: UIButton!
    @IBOutlet weak var btnAddImg: UIButton!
    
    var addCustomizationCallBack: (() -> ())?
    var increaseCallBack:(()->())?
    var decreaseCallBack:(()->())?
    var moreCallBack: (() -> ())?

    override func awakeFromNib() {
        super.awakeFromNib()
    }

    @IBAction func btnTapAdd(_ sender: UIButton) {
        self.addCustomizationCallBack?()
    }
    
    @IBAction func btnTapMore(_ sender: UIButton) {
        self.moreCallBack?()
    }
    
    @IBAction func btnTapIncrease(_ sender: UIButton) {
        self.increaseCallBack?()
    }
    
    @IBAction func btnTapDecrease(_ sender: UIButton) {
        self.decreaseCallBack?()
    }
    
    
}
