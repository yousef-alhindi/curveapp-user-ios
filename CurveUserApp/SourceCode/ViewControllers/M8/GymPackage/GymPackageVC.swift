//
//  GymPackageVC.swift
//  CurveUserApp
//
//  Created by Shweta Singh on 13/05/25.
//

import UIKit

class GymPackageVC: UIViewController, RestaurantCategoryTableCellDelegate {

    @IBOutlet weak var tblAllCategory: TableViewDynamicHeight!
    
    var gymCateList:[AllGymCategoryDataModel] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUpTableView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.getAllGymCategoryApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "")
    }
    
    //MARK: setUp tableView
    func setUpTableView(){
        self.tblAllCategory.showsVerticalScrollIndicator = false
        tblAllCategory.register(UINib(nibName: RestaurantCategoryTableCell.identifier, bundle: nil), forCellReuseIdentifier: RestaurantCategoryTableCell.identifier)
        tblAllCategory.register(UINib(nibName: FoodBannerTableCell.identifier, bundle: nil), forCellReuseIdentifier: FoodBannerTableCell.identifier)
    }

    @IBAction func btnTapSearch(_ sender: UIButton) {
        let vc = SearchRestroAndFoodVC.instantiate(fromAppStoryboard: .Home)
        vc.searchScreenType = 4
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapRatingFilter(_ sender: UIButton) {
        let vc = FilterVC.instantiate(fromAppStoryboard: .Home)
        vc.filterScreenType = 4
        self.navigationController?.present(vc, animated: true)
    }
    
    @IBAction func btnTapPriceFilter(_ sender: UIButton) {
        let vc = FilterVC.instantiate(fromAppStoryboard: .Home)
        vc.filterScreenType = 1
        self.navigationController?.present(vc, animated: true)
    }
    
    @IBAction func btnTapGenderFilter(_ sender: UIButton) {
        
    }
}

//MARK: Table View Extension
extension GymPackageVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return  gymCateList[section].gyms?.count == 0 || gymCateList[section].banners?.count == 0 ? 0 : 1
    }
    func numberOfSections(in tableView: UITableView) -> Int {
        return gymCateList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let category = gymCateList[indexPath.section]
        let identifier: String
        if category.categoryName == "categoryBanners" {
            identifier = "FoodBannerTableCell"
            let cell = tblAllCategory.dequeueReusableCell(withIdentifier: identifier, for: indexPath) as! FoodBannerTableCell
            cell.configure(banner: category.banners)
            cell.bannerOfferCallBack1 = { offerId in
                let vc = AllRestaurantsVC.instantiate(fromAppStoryboard: .Home)
                vc.offerId = offerId
                vc.screenType = 10
                self.navigationController?.pushViewController(vc, animated: true)
            }
            return cell
        } else {
            identifier = "RestaurantCategoryTableCell"
            let cell = tblAllCategory.dequeueReusableCell(withIdentifier: identifier, for: indexPath) as! RestaurantCategoryTableCell
            cell.btnGymNaerBy.isHidden = false
            cell.categotyCellType = 3
            cell.configure(gym: category.gyms)
            cell.lblRestroCatName.text = category.categoryName
            cell.delegate = self
            cell.forwordCallBack = {
                let vc = AllRestaurantsVC.instantiate(fromAppStoryboard: .Home)
                vc.categoryId = category._id
                vc.screenType = 9
                self.navigationController?.pushViewController(vc, animated: true)
            }
            cell.nearByGymCallBack = {
                let vc = GymNearYouVC.instantiate(fromAppStoryboard: .GymPackage)
                vc.categoryId = category._id
                self.navigationController?.pushViewController(vc, animated: true)
            }
            
            cell.favCallback = {gymId in
                self.addRemoveFavouriteGym(gymId: gymId)
            }
            cell.restaurantCollectionView.reloadData()
            return cell
        }
    }
    
    func didSelectRestaurant(withID id: String, distance: Double?, colorCode: String) {
            let vc = GymDetailVC.instantiate(fromAppStoryboard: .GymPackage)
            vc.gymId = id
            self.navigationController?.pushViewController(vc, animated: true)
        }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}

extension GymPackageVC{
    private func getAllGymCategoryApi(longitude:Double, latitude:Double, Search:String) {
        WebService.sharedInstance.allGymCategoryList(long:longitude, lat: latitude, Search: Search) { list in
            self.gymCateList = list
            self.tblAllCategory.reloadData()
        }
    }
    
    private func addRemoveFavouriteGym(gymId:String) {
        WebService.sharedInstance.gymFavouriteAddRemove(gymId: gymId){ list in
            self.getAllGymCategoryApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "")
        }
    }
}
