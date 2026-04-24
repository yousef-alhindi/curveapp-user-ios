//
//  TopRatedCollectionCell.swift
//  CurveUserApp
//
//  Created by fluper on 24/04/24.
//

import UIKit

class TopRatedCollectionCell: UICollectionViewCell {
    
    @IBOutlet weak var imgRestaurant: UIImageView!
    @IBOutlet weak var lblRestaurantName: UILabel!
    @IBOutlet weak var lblRating: UILabel!
    @IBOutlet weak var lblDistance: UILabel!
    @IBOutlet weak var lblDelivery: UILabel!
    @IBOutlet weak var cuisineTypeCollectionView: UICollectionView!
    @IBOutlet weak var btnFavourite: UIButton!
    @IBOutlet weak var viewFav: CustomView!
    @IBOutlet weak var lblDeliveryTime: UILabel!
    @IBOutlet weak var lblDeliveryFee: UILabel!
    @IBOutlet weak var iconLogo: UIImageView!
    
    var restroCateList: RestaurantListModel?
    var favRestroCallBack:(()->())?
    var colorCode: ((String?) -> Void)?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.setUpCollectionView()
    }
    
    func configure(restaurant: RestaurantListModel?){
        self.imgRestaurant.sd_setImage(with: URL(string: String.getString(restaurant?.addressDetails?.resLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
        self.lblRestaurantName.text = restaurant?.resName
        self.lblDeliveryFee.text = "KD " + String.getString(restaurant?.deliveryAmount)
       // self.lblDeliveryTime.text = restaurant?.deliveryEstimatedTime
        let distance = restaurant?.distanceInKm ?? 0.0
//        self.iconLogo.tintColor = UIColor(hexString: restaurant?.colorCode ?? "")
        if let tintedImage = UIImage(named: "delivery_charge")?.tinted(with: restaurant?.colorCode ?? "") {
            iconLogo.image = tintedImage
        }

        var formattedAmount = String(format: "%.2f", distance)
        self.lblDistance.text = String.getString(distance) + " kms"
        colorCode?(restaurant?.colorCode ?? "")
    }
    
    
    //MARK: setUp collectionView
    func setUpCollectionView(){
        self.cuisineTypeCollectionView.delegate = self
        self.cuisineTypeCollectionView.dataSource = self
        self.cuisineTypeCollectionView.register(RestroCuisineCollectionCell.nib, forCellWithReuseIdentifier: RestroCuisineCollectionCell.identifier)
    }
    
    
    @IBAction func btnTapFavourite(_ sender: UIButton) {
        self.favRestroCallBack?()
    }
}

extension TopRatedCollectionCell: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return restroCateList?.resCategory?.count ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let obj = restroCateList?.resCategory?[indexPath.item]
        let cell = cuisineTypeCollectionView.dequeueReusableCell(withReuseIdentifier: "RestroCuisineCollectionCell", for: indexPath) as! RestroCuisineCollectionCell
        cell.lblCategoryName.text = obj?.cuisineName
        if indexPath.item == (restroCateList?.resCategory?.count ?? 0) - 1 {
            cell.viewSeperator.isHidden = true
        } else {
            cell.viewSeperator.isHidden = false
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        // return CGSize(width: cuisineTypeCollectionView.layer.frame.width / 2 - 0, height: 15)
        return CGSize(width: 80, height: 15)
    }
}
