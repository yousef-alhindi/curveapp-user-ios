//
//  FoodBannerTableCell.swift
//  CurveUserApp
//
//  Created by fluper on 18/07/24.
//

import UIKit
import Device

class FoodBannerTableCell: UITableViewCell {
    
    @IBOutlet weak var bannerCollectionView: UICollectionView! {
        didSet {
            let layout = bannerCollectionView.collectionViewLayout as! UPCarouselFlowLayout
            layout.scrollDirection = .horizontal
            if Device.size() == .screen6_7Inch_2 || Device.size() == .screen6_7Inch {
                layout.itemSize = CGSizeMake(bannerCollectionView.bounds.size.width + 15, bannerCollectionView.frame.size.height)
            } else if Device.size() == .screen6_1Inch_2 || Device.size() == .screen6_1Inch {
                layout.itemSize = CGSizeMake(bannerCollectionView.frame.size.width - 20, bannerCollectionView.frame.size.height)
                layout.spacingMode = .fixed(spacing: 12)
            } else if Device.size() == .screen5_4Inch || Device.size() == .screen5_8Inch {
                layout.itemSize = CGSizeMake(bannerCollectionView.frame.size.width - 40, bannerCollectionView.frame.size.height)
                layout.spacingMode = .fixed(spacing: 12)
            } else {
                layout.itemSize = CGSizeMake(bannerCollectionView.frame.size.width - 20, bannerCollectionView.frame.size.height)
                layout.spacingMode = .fixed(spacing: 12)
            }
            bannerCollectionView.collectionViewLayout = layout
        }
    }
    
    @IBOutlet weak var pageControlBanner: UIPageControl!
    
    var arrBannerData: [BannerListModel] = []
    var bannerOfferCallBack1:((String)->())?
   
    override func awakeFromNib() {
        super.awakeFromNib()
        self.setUpCollectionView()
    }
    
    func setUpCollectionView(){
        self.bannerCollectionView.delegate = self
        self.bannerCollectionView.dataSource = self
        self.bannerCollectionView.register(FoodBannerCollectionCell.nib, forCellWithReuseIdentifier: FoodBannerCollectionCell.identifier)
        
    }
    
    func configure(banner: [BannerListModel]?) {
        guard let banners = banner, !banners.isEmpty else {
            return
        }
        self.arrBannerData = banner ?? []
        bannerCollectionView.reloadData()
    }
}

extension FoodBannerTableCell: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return arrBannerData.count * 1000
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = bannerCollectionView.dequeueReusableCell(withReuseIdentifier: "FoodBannerCollectionCell", for: indexPath) as! FoodBannerCollectionCell
        cell.configure(banner: arrBannerData[indexPath.row % arrBannerData.count])
        cell.bannerOfferCallBack = { bannerOfferId in
            self.bannerOfferCallBack1?(bannerOfferId)
        }
        return cell
    }
}
