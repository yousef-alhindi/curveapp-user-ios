//
//  BannerCollectionCell.swift
//  CurveUserApp
//
//  Created by fluper on 23/04/24.
//

import UIKit
import SDWebImage

class BannerCollectionCell: UICollectionViewCell {
    
    var orderNowCallBack:(()->())?
    
    @IBOutlet weak var imgBanner: UIImageView!
    @IBOutlet weak var lblDiscount: UILabel!
    @IBOutlet weak var lblDescription: UILabel!
    
    @IBAction func btnTapOrderNow(_ sender: UIButton) {
        orderNowCallBack?()
    }
}
