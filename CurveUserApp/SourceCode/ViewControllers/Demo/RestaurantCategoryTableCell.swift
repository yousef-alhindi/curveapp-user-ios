//
//  RestaurantCategoryTableCell.swift
//  CurveUserApp
//
//  Created by fluper on 18/07/24.
//

import UIKit
protocol RestaurantCategoryTableCellDelegate: AnyObject {
    func didSelectRestaurant(withID id: String, distance:Double?, colorCode: String)
}
class RestaurantCategoryTableCell: UITableViewCell {
    @IBOutlet weak var lblRestroCatName: UILabel!
    @IBOutlet weak var restaurantCollectionView: UICollectionView!
    
    @IBOutlet weak var btnGymNaerBy: UIButton!
    
    var restaurantList: [RestaurantListModel]?
    var supplementSellerList:[supplementSellersModel]?
    var gymList:[gymDataModel]?
    var favCallback:((String)->())?
    var categotyName = ""
    var forwordCallBack:(()->())?
    var categotyCellType = 0
    var nearByGymCallBack:(()->())?
    var colorCode: ((String)->Void)?
    weak var delegate: RestaurantCategoryTableCellDelegate?
    override func awakeFromNib() {
        super.awakeFromNib()
        self.setUpCV()
    }
    
    func setUpCV(){
        self.restaurantCollectionView.delegate = self
        self.restaurantCollectionView.dataSource = self
        self.restaurantCollectionView.register(TopRatedCollectionCell.nib, forCellWithReuseIdentifier: TopRatedCollectionCell.identifier)
        self.restaurantCollectionView.register(PackageRestaurantCollectionCell.nib, forCellWithReuseIdentifier: PackageRestaurantCollectionCell.identifier)
        self.restaurantCollectionView.register(SupplementCategoryCollectionCell.nib, forCellWithReuseIdentifier: SupplementCategoryCollectionCell.identifier)
        self.restaurantCollectionView.register(GymCategoryCollectionCell.nib, forCellWithReuseIdentifier: GymCategoryCollectionCell.identifier)
    }
    
    func configure(restaurant: [RestaurantListModel]?){
        restaurantList = restaurant
        restaurantCollectionView.reloadData()
    }
    
    func configure(supplement: [supplementSellersModel]?){
        supplementSellerList = supplement
        restaurantCollectionView.reloadData()
    }
    
    func configure(gym: [gymDataModel]?){
        gymList = gym
        restaurantCollectionView.reloadData()
    }
    
    @IBAction func btnTapForword(_ sender: UIButton) {
        self.forwordCallBack?()
    }
    
    @IBAction func btnTapGymNaerBy(_ sender: UIButton) {
        self.nearByGymCallBack?()
    }
    
}

extension RestaurantCategoryTableCell: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if categotyCellType == 2{
            return supplementSellerList?.count ?? 0
        }else if categotyCellType == 3{
            return gymList?.count ?? 0
        }else{
            return restaurantList?.count ?? 0
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if categotyCellType == 0{
            let obj = restaurantList?[indexPath.row]
            let cell = restaurantCollectionView.dequeueReusableCell(withReuseIdentifier: "TopRatedCollectionCell", for: indexPath) as! TopRatedCollectionCell
            cell.configure(restaurant: restaurantList?[indexPath.item])
            cell.restroCateList = obj
            
            if Global.shared.user?.mobileNumber != nil{
                if obj?.isWishlist == true{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_active"), for: .normal)
                }else{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_inactive"), for: .normal)
                }
            }else{
                cell.viewFav.isHidden = true
            }
            cell.favRestroCallBack = {
                self.favCallback?(obj?._id ?? "")
            }
            cell.cuisineTypeCollectionView.reloadData()
            return cell
        }else if categotyCellType == 1{
            let obj = restaurantList?[indexPath.row]
            let cell = restaurantCollectionView.dequeueReusableCell(withReuseIdentifier: "PackageRestaurantCollectionCell", for: indexPath) as! PackageRestaurantCollectionCell
            cell.configure(restaurant: restaurantList?[indexPath.item])
            cell.restroCateList = obj
            
            if Global.shared.user?.mobileNumber != nil{
                if obj?.isWishlist == true{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_active"), for: .normal)
                }else{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_inactive"), for: .normal)
                }
            }else{
                cell.viewFav.isHidden = true
            }
            cell.favRestroCallBack = {
                self.favCallback?(obj?._id ?? "")
            }
            cell.cuisineTypeCollectionView.reloadData()
            return cell
        }else if categotyCellType == 2 {
            let obj = supplementSellerList?[indexPath.row]
            let cell = restaurantCollectionView.dequeueReusableCell(withReuseIdentifier: "SupplementCategoryCollectionCell", for: indexPath) as! SupplementCategoryCollectionCell
                cell.configureSupplement(supplement: supplementSellerList?[indexPath.item])
                cell.supplementSeller = obj
            
            if Global.shared.user?.mobileNumber != nil{
                if obj?.isWishlist == true{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_active"), for: .normal)
                }else{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_inactive"), for: .normal)
                }
            }else{
                cell.viewFavourite.isHidden = true
            }
            cell.favCallBack = {
                self.favCallback?(obj?._id ?? "")
            }
            return cell
        }else if categotyCellType == 3 {
            let obj = gymList?[indexPath.row]
            let cell = restaurantCollectionView.dequeueReusableCell(withReuseIdentifier: "GymCategoryCollectionCell", for: indexPath) as! GymCategoryCollectionCell
            cell.configureGym(gym: gymList?[indexPath.item])
            cell.gymData = obj
            if Global.shared.user?.mobileNumber != nil{
                if obj?.isWishlist == true{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_active"), for: .normal)
                }else{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_inactive"), for: .normal)
                }
            }else{
                cell.viewFav.isHidden = true
            }
            cell.favCallBack = {
                self.favCallback?(obj?._id ?? "")
            }
            return cell
        }
        return UICollectionViewCell()
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        if collectionView == restaurantCollectionView {
            let isLastItem = indexPath.row == (restaurantList?.count ?? 0) - 1
            let width = restaurantCollectionView.layer.frame.width / 1.3
            return CGSize(width: width - (isLastItem ? 20 : 0), height: 220)
        }
        return CGSize(width: restaurantCollectionView.layer.frame.width / 1.3, height: 220)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        if collectionView == restaurantCollectionView {
            return UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 20)
        }
        return UIEdgeInsets.zero
    }
  
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if categotyCellType == 2{
            let obj = supplementSellerList?[indexPath.row]
            if let SupplemtentID = obj?._id {
                let distance = obj?.distanceInKm
                delegate?.didSelectRestaurant(withID: SupplemtentID, distance: distance, colorCode: "9D9D9D")
            }
        }else if categotyCellType == 3{
            let obj = gymList?[indexPath.row]
            if let gymID = obj?._id {
                let distance = obj?.distanceInKm
                delegate?.didSelectRestaurant(withID: gymID, distance: distance, colorCode: obj?.colorCode ?? "9D9D9D")
            }
        }else{
            let obj = restaurantList?[indexPath.row]
            if let restaurantID = obj?._id {
                // Notify the delegate instead of pushing the view controller directly
                let distance = obj?.distanceInKm
                
                delegate?.didSelectRestaurant(withID: restaurantID, distance: distance, colorCode: obj?.colorCode ?? "9D9D9D")
            }
        }
    }
}
