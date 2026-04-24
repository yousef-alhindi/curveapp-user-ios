//
//  DishTableCell.swift
//  CurveUserApp
//
//  Created by fluper on 22/05/24.
//

import UIKit

class DishTableCell: UITableViewCell {
    
    @IBOutlet weak var imgDishType: UIImageView!
    @IBOutlet weak var lblDishName: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var lblProtein: UILabel!
    @IBOutlet weak var lblCarbs: UILabel!
    @IBOutlet weak var lblFat: UILabel!
    @IBOutlet weak var imgDish: UIImageView!
    @IBOutlet weak var lblFiber: UILabel!
    @IBOutlet weak var btnAdd: UIButton!
    @IBOutlet weak var viewQuantity: CustomView!
    @IBOutlet weak var lblQuantity: UILabel!
    @IBOutlet weak var lblCustomisable: UILabel!
    
    @IBOutlet weak var btnDecreaseImg: UIButton!
    @IBOutlet weak var btnIncreaseImg: UIButton!
    
    
    var addCartCallBack: (()->())?
    var moreCallBack: (()->())?
    var decreaseQuntCallBack: (()->())?
    var increaseQuntCallBack: (()->())?
    
    override func awakeFromNib() {
        super.awakeFromNib()
      
    }
    
    @IBAction func btnTapAddToCart(_ sender: UIButton) {
        self.addCartCallBack?()
    }
    
    @IBAction func btnTapDecrease(_ sender: UIButton) {
        self.decreaseQuntCallBack?()
    }
    
    @IBAction func btnTapIncrease(_ sender: UIButton) {
        self.increaseQuntCallBack?()
    }
    
    @IBAction func btnTapMore(_ sender: UIButton) {
        self.moreCallBack?()
    }
    
}
