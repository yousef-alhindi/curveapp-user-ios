//
//  FoodBannerCollectionCell.swift
//  CurveUserApp
//
//  Created by fluper on 18/07/24.
//

import UIKit

class FoodBannerCollectionCell: UICollectionViewCell {
    
    @IBOutlet weak var lblOffer: UILabel!
    @IBOutlet weak var imgBanner: UIImageView!
    @IBOutlet weak var lblOfferDescription: UILabel!
    
    var bannerOfferCallBack:((String)->())?
    var bannerOfferId:String?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    func configure(banner: BannerListModel?){
        self.imgBanner.sd_setImage(with: URL(string: String.getString(banner?.image)), placeholderImage: nil, options: .highPriority, completed: nil)
        self.lblOfferDescription.text = banner?.name
        self.bannerOfferId = banner?.offerRef?._id
        if banner?.offerRef?.percentDiscountValue != 0{
            if let discountValue = banner?.offerRef?.percentDiscountValue {
                self.lblOffer.text = "GET \(discountValue)% OFF"
            }
        }else if banner?.offerRef?.flatDiscountValue != 0{
            if let discountValue = banner?.offerRef?.flatDiscountValue {
                self.lblOffer.text = "GET \(discountValue) FLAT OFF"
            }
        }else if banner?.offerRef?.bogoValues?.buy != 0 && banner?.offerRef?.bogoValues?.get != 0{
            self.lblOffer.text = "BUY \(String.getString(banner?.offerRef?.bogoValues?.buy)) GET \(String.getString(banner?.offerRef?.bogoValues?.get)) OFF"
            
        }
    }
    
    @IBAction func btnTapOrderNow(_ sender: UIButton) {
        self.bannerOfferCallBack?(bannerOfferId ?? "")
    }
}
