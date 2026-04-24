//
//  SupplementsCartTableCell.swift
//  CurveUserApp
//
//  Created by fluper on 18/12/24.
//

import UIKit

class SupplementsCartTableCell: UITableViewCell {
    
    @IBOutlet weak var lblQuan: UILabel!
    @IBOutlet weak var imgItem: CustomImageView!
    @IBOutlet weak var lblItemName: UILabel!
    @IBOutlet weak var lblWeight: UILabel!
    @IBOutlet weak var lblOriginalPrice: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var lblQuantity: UILabel!
    @IBOutlet weak var lblCut: UILabel!
    @IBOutlet weak var viewQuantity: CustomView!
    @IBOutlet weak var constraintWidthViewQuan: NSLayoutConstraint!
    
    var increaseCallBack:(()->())?
    var decreaseCallBack:(()->())?
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    @IBAction func btnTapDecrease(_ sender: UIButton) {
        self.decreaseCallBack?()
    }
    
    @IBAction func btnTapIncrease(_ sender: UIButton) {
        self.increaseCallBack?()
    }
}
