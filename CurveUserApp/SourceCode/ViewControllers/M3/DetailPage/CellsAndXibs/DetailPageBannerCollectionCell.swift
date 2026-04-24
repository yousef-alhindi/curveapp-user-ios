//
//  DetailPageBannerCollectionCell.swift
//  CurveUserApp
//
//  Created by fluper on 15/05/24.
//

import UIKit

class DetailPageBannerCollectionCell: UICollectionViewCell {
    
    @IBOutlet weak var viewBanner: UIView!
    
    @IBOutlet weak var imgDiscount: UIImageView!{
        didSet{
            imgDiscount.layer.cornerRadius = 24
        }
    }
    @IBOutlet weak var lblDiscountPercentage: UILabel!
    @IBOutlet weak var lblDescription: UILabel!
    
}
