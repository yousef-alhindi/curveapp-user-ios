//
//  OrderFoodCollectionCell.swift
//  CurveUserApp
//
//  Created by fluper on 24/04/24.
//

import UIKit
import SDWebImage

class OrderFoodCollectionCell: UICollectionViewCell {
    @IBOutlet weak var imgBanner: UIImageView!
    @IBOutlet weak var lblDiscount: UILabel!
    @IBOutlet weak var lblDescription: UILabel!
    
    var orderNowCallBack:(()->())?
    
    func setBannerImage(image:Banner)  {
        if let str = image.image, let url = URL(string: str) {
            SDImageCache.shared.removeImage(forKey: str)
            self.imgBanner.sd_imageIndicator = SDWebImageActivityIndicator.gray
            self.imgBanner.sd_setImage(with: url) { image, _, _, _ in
                if (image != nil) {
                    self.imgBanner.layer.cornerRadius = 10.0
                }
            }
        }
    }
    
    @IBAction func btnTapOrderNow(_ sender: UIButton) {
        self.orderNowCallBack?()
    }
}
