//
//  OfferRestaurantTableCell.swift
//  CurveUserApp
//
//  Created by fluper on 10/06/24.
//

import UIKit

class OfferRestaurantTableCell: UITableViewCell {

    @IBOutlet weak var cuisineCollectionView: UICollectionView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.setUpCollectionView()
    }
    
    //MARK: setUp collectionView
    func setUpCollectionView(){
        self.cuisineCollectionView.delegate = self
        self.cuisineCollectionView.dataSource = self
        self.cuisineCollectionView.register(RestroCuisineCollectionCell.nib, forCellWithReuseIdentifier: RestroCuisineCollectionCell.identifier)
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    @IBAction func btnTapFavourite(_ sender: UIButton) {
        sender.isSelected = !sender.isSelected
    }
    
}
extension OfferRestaurantTableCell: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 4
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = cuisineCollectionView.dequeueReusableCell(withReuseIdentifier: "RestroCuisineCollectionCell", for: indexPath) as! RestroCuisineCollectionCell
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
      //  return CGSize(width: cuisineCollectionView.layer.frame.width / 2 - 15, height: 15)
        return CGSize(width: 75, height: 15)
    }
}
