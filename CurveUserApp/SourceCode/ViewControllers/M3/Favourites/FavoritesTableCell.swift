//
//  FavoritesTableCell.swift
//  CurveUserApp
//
//  Created by fluper on 09/08/24.
//

import UIKit

class FavoritesTableCell: UITableViewCell {
    @IBOutlet weak var viewMain: CustomView!
    @IBOutlet weak var imgRestaurant: UIImageView!{
        didSet{
            imgRestaurant.layer.cornerRadius = 15
            self.imgRestaurant.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        }
    }
    @IBOutlet weak var lblRestroName: UILabel!
    @IBOutlet weak var lblRating: UILabel!
    @IBOutlet weak var lblDistance: UILabel!
    @IBOutlet weak var btnFavourite: UIButton!
    @IBOutlet weak var btnViewMenu: UIButton!
    @IBOutlet weak var viewFav: CustomView!
    
    var addFavCallBack:(()->())?
    var viewMenuCallBack:(()->())?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }

    @IBAction func btnTapFavorites(_ sender: UIButton) {
        self.addFavCallBack?()
    }
    
    @IBAction func btnTapViewMenu(_ sender: UIButton) {
        self.viewMenuCallBack?()
    }
    
}
