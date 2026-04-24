//
//  AllRestaurantTableCell.swift
//  CurveUserApp
//
//  Created by fluper on 24/04/24.
//

import UIKit

class AllRestaurantTableCell: UITableViewCell {
    @IBOutlet weak var imgRestaurant: UIImageView!{
        didSet{
            imgRestaurant.layer.cornerRadius = 12
            imgRestaurant.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        }
    }
    @IBOutlet weak var lblRestaurantName: UILabel!
    @IBOutlet weak var lblRating: UILabel!
    @IBOutlet weak var lblDistance: UILabel!
    @IBOutlet weak var lblDelivery: UILabel!
    @IBOutlet weak var CuisineCollectionView: UICollectionView!
    @IBOutlet weak var btnFavourite: UIButton!
    @IBOutlet weak var viewFav: CustomView!
    @IBOutlet weak var viewDeliveryFee: CustomView!
    
    var favouriteCallBack:(()->())?
    var restroCateList: [RestauranCategorytListModel]?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.setUpCollectionView()
    }
    
    //MARK: setUp collectionView
    func setUpCollectionView(){
        self.CuisineCollectionView.delegate = self
        self.CuisineCollectionView.dataSource = self
        self.CuisineCollectionView.register(RestroCuisineCollectionCell.nib, forCellWithReuseIdentifier: RestroCuisineCollectionCell.identifier)
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
    @IBAction func btnTapFavourite(_ sender: UIButton) {
        self.favouriteCallBack?()
    }
}

extension AllRestaurantTableCell: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return restroCateList?.count ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let obj = restroCateList?[indexPath.item]
        let cell = CuisineCollectionView.dequeueReusableCell(withReuseIdentifier: "RestroCuisineCollectionCell", for: indexPath) as! RestroCuisineCollectionCell
        cell.lblCategoryName.text = obj?.cuisineName
        if indexPath.item == (restroCateList?.count ?? 0) - 1 {
            cell.viewSeperator.isHidden = true
        } else {
            cell.viewSeperator.isHidden = false
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        //return CGSize(width: CuisineCollectionView.layer.frame.width / 2 - 25, height: 15)
        return CGSize(width: 75, height: 15)
    }
}
