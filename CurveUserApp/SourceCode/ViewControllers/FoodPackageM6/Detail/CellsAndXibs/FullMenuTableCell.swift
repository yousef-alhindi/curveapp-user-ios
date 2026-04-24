//
//  FullMenuTableCell.swift
//  CurveUserApp
//
//  Created by fluper on 18/11/24.
//

import UIKit

class FullMenuTableCell: UITableViewCell {
    
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var imgItem: CustomImageView!
    @IBOutlet weak var lblDesc: UILabel!
    @IBOutlet weak var lblCalories: UILabel!
    @IBOutlet weak var lblProtein: UILabel!
    @IBOutlet weak var lblCarbs: UILabel!
    @IBOutlet weak var lblFat: UILabel!
    @IBOutlet weak var btnSubstitute: CustomButton!
    @IBOutlet weak var btnShuffle: CustomButton!
    
    var moreCallBack:(()->())?
    var substituteCallBack:(()->())?
    var shuffleCallBack:(()->())?
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }

    @IBAction func btnTapMore(_ sender: UIButton) {
        self.moreCallBack?()
    }
    
    @IBAction func btnTapSubstitute(_ sender: UIButton) {
        self.substituteCallBack?()
    }
    
    @IBAction func btnTapShuffle(_ sender: UIButton) {
        self.shuffleCallBack?()
    }
}
