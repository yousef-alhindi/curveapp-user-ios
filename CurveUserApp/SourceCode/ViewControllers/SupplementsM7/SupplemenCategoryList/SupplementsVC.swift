//
//  SupplementsVC.swift
//  CurveUserApp
//
//  Created by fluper on 16/12/24.
//

import UIKit
import SkeletonView

class SupplementsVC: UIViewController, RestaurantCategoryTableCellDelegate {

    @IBOutlet weak var supplementsTableView: TableViewDynamicHeight!
    @IBOutlet weak var allSellersTableView: TableViewDynamicHeight!
    @IBOutlet weak var lblSellerCount: UILabel!
    @IBOutlet weak var viewSearch: CustomView!
    
    @IBOutlet weak var stackViewFilterType: UIStackView!
    
    var supplementCateList:[AllSupplementCategoryDataModel] = []
    var supplementSellerList:[supplementSellersModel] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.skeletonStartView()
        self.setUpTableView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.getAllSupplementCategoryApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "")
    }
    
    //MARK: setUp tableView
    func setUpTableView(){
        supplementsTableView.delegate = self
        supplementsTableView.dataSource = self
        allSellersTableView.delegate = self
        allSellersTableView.dataSource = self
        self.supplementsTableView.showsVerticalScrollIndicator = false
        self.allSellersTableView.showsVerticalScrollIndicator = false
        supplementsTableView.register(UINib(nibName: RestaurantCategoryTableCell.identifier, bundle: nil), forCellReuseIdentifier: RestaurantCategoryTableCell.identifier)
        supplementsTableView.register(UINib(nibName: FoodBannerTableCell.identifier, bundle: nil), forCellReuseIdentifier: FoodBannerTableCell.identifier)
        allSellersTableView.register(UINib(nibName: AllSellersTableCell.identifier, bundle: nil), forCellReuseIdentifier: AllSellersTableCell.identifier)
    }
    
    @IBAction func btnTapSearch(_ sender: UIButton) {
        let vc = SearchRestroAndFoodVC.instantiate(fromAppStoryboard: .Home)
        vc.searchScreenType = 3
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
    
    @IBAction func btnTapAllSellers(_ sender: UIButton) {
        let vc = AllRestaurantsVC.instantiate(fromAppStoryboard: .Home)
        vc.screenType = 7
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

//MARK: Table View Exension
extension SupplementsVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch tableView {
        case supplementsTableView:
         return  supplementCateList[section].supplementSellers?.count == 0 || supplementCateList[section].banners?.count == 0 ? 0 : 1
        case allSellersTableView:
            return supplementSellerList.count
        default:
            break
        }
        return 0
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        switch tableView {
        case supplementsTableView:
            return supplementCateList.count
        case allSellersTableView:
            return 1
        default:
            break
        }
        return 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch tableView {
        case supplementsTableView:
            let category = supplementCateList[indexPath.section]
            let identifier: String
            if category.categoryName == "categoryBanners" {
                identifier = "FoodBannerTableCell"
                let cell = supplementsTableView.dequeueReusableCell(withIdentifier: identifier, for: indexPath) as! FoodBannerTableCell
                cell.configure(banner: category.banners)
                cell.bannerOfferCallBack1 = { offerId in
                    let vc = AllRestaurantsVC.instantiate(fromAppStoryboard: .Home)
                    vc.offerId = offerId
                    vc.screenType = 8
                    self.navigationController?.pushViewController(vc, animated: true)
                }
                return cell
            } else {
                identifier = "RestaurantCategoryTableCell"
                let cell = supplementsTableView.dequeueReusableCell(withIdentifier: identifier, for: indexPath) as! RestaurantCategoryTableCell
                cell.categotyCellType = 2
                cell.configure(supplement: category.supplementSellers)
                cell.lblRestroCatName.text = category.categoryName
                cell.delegate = self
                cell.btnGymNaerBy.isHidden = true
                cell.forwordCallBack = {
                    let vc = AllRestaurantsVC.instantiate(fromAppStoryboard: .Home)
                    vc.categoryId = category._id
                    vc.screenType = 6
                    self.navigationController?.pushViewController(vc, animated: true)
                }
                cell.favCallback = { sellerId in
                    self.addRemoveFavouriteSupplement(supSellerId: sellerId, userId: Global.shared.user?.Id ?? "")
                }
                cell.restaurantCollectionView.reloadData()
                return cell
            }
        case allSellersTableView:
            let obj = supplementSellerList[indexPath.row]
            let cell = allSellersTableView.dequeueReusableCell(withIdentifier: "AllSellersTableCell", for: indexPath) as! AllSellersTableCell
            cell.lblName.text = obj.name
            cell.imgSupplement.sd_setImage(with: URL(string: String.getString(obj.addressDetails?.supLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
            cell.lblDeliveryFee.text = "KD " + String.getString(obj.deliveryAmount)
            let distance = obj.distanceInKm ?? 0.0
            _ = String(format: "%.2f", distance)
            cell.lblDistance.text = String.getString(distance) + " kms"
            
            if Global.shared.user?.mobileNumber != nil{
                if obj.isWishlist == true{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_active"), for: .normal)
                }else{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_inactive"), for: .normal)
                }
            }else{
                cell.btnFavourite.isHidden = true
            }
            cell.favCallBack = {
                self.addRemoveFavouriteSupplement(supSellerId: obj._id ?? "", userId: Global.shared.user?.Id ?? "")
            }
            return cell
        default:
            break
        }
        return UITableViewCell()
    }
    
    func didSelectRestaurant(withID id: String, distance: Double?, colorCode: String) {
            let vc = SupplementDetailVC.instantiate(fromAppStoryboard: .Supplement)
            vc.supplementSellerId = id
            self.navigationController?.pushViewController(vc, animated: true)
        }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        switch tableView {
        case allSellersTableView:
            let obj = supplementSellerList[indexPath.row]
            let vc = SupplementDetailVC.instantiate(fromAppStoryboard: .Supplement)
            vc.supplementSellerId = obj._id ?? ""
            self.navigationController?.pushViewController(vc, animated: true)
        default:
            break
        }
    }
}

//MARK: API Integration
extension SupplementsVC{
    private func getAllSupplementCategoryApi(longitude:Double, latitude:Double, Search:String) {
        WebService.sharedInstance.allSupplementCategoryList(long:longitude, lat: latitude, Search: Search) { list in
            self.supplementCateList = list
            self.supplementsTableView.reloadData()
            self.getAllSupplementSellersApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "")
            self.skeletonStopView()
        }
    }
    
    private func getAllSupplementSellersApi(longitude:Double, latitude:Double, Search:String) {
        WebService.sharedInstance.getAllSupplementSellersList(long:longitude, lat: latitude, Search: Search) { list in
            self.supplementSellerList = list
//            self.lblSellerCount.text = "All Sellers to Explore (" + String.getString(list.count) + ")"
            let count = list.count
            self.lblSellerCount.text = String(format: NSLocalizedString("All Sellers to Explore (%d)".localiz(), comment: ""), count)
            if self.supplementSellerList.count > 5 {
                self.supplementSellerList.removeLast(self.supplementSellerList.count - 5)
            }
            self.allSellersTableView.reloadData()
        }
    }
    
    private func addRemoveFavouriteSupplement(supSellerId:String, userId:String) {
        WebService.sharedInstance.supplementFavouriteAddRemove(supSellerId: supSellerId, userId: userId){ list in
            self.getAllSupplementCategoryApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "")
        }
    }
}

extension SupplementsVC: SkeletonTableViewDelegate, SkeletonTableViewDataSource {
    func collectionSkeletonView(_ skeletonView: UITableView, cellIdentifierForRowAt indexPath: IndexPath) -> String {
        return "AllSellersTableCell"
    }
}

// MARK: Skeleton View Functionality
extension SupplementsVC {
    private var skeletonableViews: [UIView] {
        return [
            supplementsTableView, allSellersTableView, stackViewFilterType,lblSellerCount,viewSearch,
        ]
    }
    private var skeletonableViewsWithCornerRadius: [(view: UIView, cornerRadius: CGFloat)] {
        return [
            (supplementsTableView, 8),
            (allSellersTableView, 8),
            (stackViewFilterType, 10),
            (lblSellerCount, 4),
            (viewSearch, 8)
        ]
    }
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        supplementsTableView.layoutIfNeeded()
        allSellersTableView.layoutIfNeeded()
    }

    func skeletonStartView() {
        skeletonableViewsWithCornerRadius.forEach { entry in
            applySkeleton(to: entry.view, cornerRadius: entry.cornerRadius)
        }
    }
    func skeletonStopView() {
            self.stopAndHideSkeleton(for: self.skeletonableViews)
            self.supplementsTableView.reloadData()
            self.allSellersTableView.reloadData()
    }
    
    private func applySkeleton(to view: UIView, cornerRadius: CGFloat) {
        view.isSkeletonable = true
        view.layer.cornerRadius = cornerRadius
        view.layer.masksToBounds = true
        
        let gradientColor = UIColor(hexString: "#F7F7F7") // Base skeleton color
        view.showAnimatedGradientSkeleton(
            usingGradient: SkeletonGradient(baseColor: gradientColor),
            animation: nil,
            transition: .crossDissolve(0.25)
        )
    }

    private func stopAndHideSkeleton(for views: [UIView]) {
        views.forEach { view in
            view.stopSkeletonAnimation()
            view.hideSkeleton(reloadDataAfter: true, transition: .crossDissolve(0.25))
        }
    }
}
