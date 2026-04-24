//
//  CartTableCell.swift
//  CurveUserApp
//
//  Created by fluper on 16/05/24.
//

import UIKit

class CartTableCell: UITableViewCell {
    
    @IBOutlet weak var imgDish: UIImageView!
    @IBOutlet weak var lblDishName: UILabel!
    @IBOutlet weak var lblDishPrice: UILabel!
    @IBOutlet weak var lblQuantity: UILabel!
    @IBOutlet weak var btnCustomize: UIButton!
    @IBOutlet weak var heightBtn: NSLayoutConstraint!
    @IBOutlet weak var lblCustomizedName: UILabel!
    @IBOutlet weak var lblInstruction: UILabel!
    @IBOutlet weak var btnDecreaseImg: UIButton!
    @IBOutlet weak var btnIncreaseImg: UIButton!
    
    var CustomizeCallBack:(()->())?
    var addCallBack: (() -> ())?
    var removeCallBack: (() -> ())?
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }
    
    @IBAction func btnTapCustomize(_ sender: UIButton) {
        self.CustomizeCallBack?()
    }
    
    @IBAction func BtnTapAdd(_ sender: UIButton) {
        self.addCallBack?()
    }
    
    @IBAction func btnTapRemove(_ sender: UIButton) {
        self.removeCallBack?()
    }
}

