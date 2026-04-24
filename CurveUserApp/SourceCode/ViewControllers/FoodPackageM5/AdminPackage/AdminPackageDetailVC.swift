//
//  AdminPackageDetailVC.swift
//  CurveUserApp
//
//  Created by fluper on 15/10/24.
//

import UIKit

class AdminPackageDetailVC: UIViewController {

    @IBOutlet weak var tblPackageMenu: TableViewDynamicHeight!
    @IBOutlet weak var imgPackage: UIImageView!
    @IBOutlet weak var lblRestName: UILabel!
    @IBOutlet weak var lblAddress: UILabel!
    @IBOutlet weak var lblAvgRating: UILabel!
    @IBOutlet weak var lblRatingCount: UILabel!
    @IBOutlet weak var btnFavourite: UIButton!
    @IBOutlet weak var viewFav: CustomView!
    
    var restroName = ""
    var restroImage = ""
    var restroDistance:Double?
    var restroAddress = ""
    var restroID = ""
    var packageId = ""
    var isWishlist:Bool?
    var categoryList: AdminPackageCategoryModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tblPackageMenu.register(UINib(nibName: "CustomHeaderView", bundle: nil), forHeaderFooterViewReuseIdentifier: "CustomHeaderView")
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.setUPData()
        self.getAdminPackageCategoryApi(restroID: restroID, packageID: packageId)
    }
     
    func setUPData(){
        self.lblRestName.text = restroName
        self.lblAddress.text = restroAddress + " | " + String.getString(restroDistance) + "kms"
        self.imgPackage.sd_setImage(with: URL(string: String.getString(restroImage)), placeholderImage: nil, options: .highPriority, completed: nil)
        if Global.shared.user?.mobileNumber != nil{
            if self.isWishlist == true{
                self.btnFavourite.setImage(UIImage(named: "faavourite_active"), for: .normal)
            }else{
                self.btnFavourite.setImage(UIImage(named: "faavourite_inactive"), for: .normal)
            }
        }else{
         self.viewFav.isHidden = true
        }
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapFavourite(_ sender: UIButton) {
        self.addRemoveFavouriteRestaurants(restaurantID: restroID)
    }
}

extension AdminPackageDetailVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return categoryList?.restaurants?.categories[section].totalItems?.count ?? 0
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return categoryList?.restaurants?.categories.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 43
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tblPackageMenu.dequeueReusableCell(withIdentifier: "AdminPackageMenuTableCell", for: indexPath) as! AdminPackageMenuTableCell
        if let menuItems = categoryList?.restaurants?.categories[indexPath.section].totalItems {
            let menuItem = menuItems[indexPath.row]
            cell.lblDishName.text = menuItem.itemName
            cell.lblDescription.text = menuItem.description
            cell.imgDish.sd_setImage(with: URL(string: String.getString(menuItem.image)), placeholderImage: nil, options: .highPriority, completed: nil)
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
            let headerView = tableView.dequeueReusableHeaderFooterView(withIdentifier: "CustomHeaderView") as! CustomHeaderView
        headerView.sectionHeaderLabel.text = categoryList?.restaurants?.categories[section].category
        headerView.viewHeader.backgroundColor = UIColor(hexString: "#F6F6F6")
            return headerView
    }
}

extension AdminPackageDetailVC{
    private func addRemoveFavouriteRestaurants(restaurantID:String) {
        WebService.sharedInstance.favouriteAddRemove(restroID: restaurantID) { list in
        }
    }
    
    private func getAdminPackageCategoryApi(restroID:String, packageID:String) {
        WebService.sharedInstance.getAdminPackageCategoryList(restroID: restroID, packageID: packageID){ list in
            self.categoryList = list
            self.tblPackageMenu.reloadData()
        }
    }
}

class AdminPackageMenuTableCell: UITableViewCell{
    
    @IBOutlet weak var lblDishName: UILabel!
    @IBOutlet weak var lblDescription: UILabel!
    @IBOutlet weak var imgDish: CustomImageView!
    
}
