//
//  OrderFoodVC.swift
//  CurveUserApp
//
//  Created by fluper on 24/04/24.
//

import UIKit
import SkeletonView

class OrderFoodVC: UIViewController, RestaurantCategoryTableCellDelegate {
    
    //MARK: outlets
    @IBOutlet weak var quickPicksCollectionView: UICollectionView!
    @IBOutlet var btnDeliveryTakeway: [CustomButton]!
    @IBOutlet weak var quickStackView: UIStackView!
    @IBOutlet weak var restaurantTableView: TableViewDynamicHeight!
    @IBOutlet weak var allRestaurantCollectionView: UICollectionView!
    @IBOutlet weak var viewCuisineFilterSelection: CustomView!
    @IBOutlet weak var txtSearch: UITextField!
    @IBOutlet weak var viewNoRestro: UIView!
    @IBOutlet weak var heightQuickPic: NSLayoutConstraint!
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var lblQickPicks: UILabel!
    @IBOutlet weak var lblAllRestaurant: UILabel!
    @IBOutlet weak var stackViewFilterType: UIStackView!
    @IBOutlet weak var viewSearch: CustomView!
    
    //MARK: variables
    var arrAllCateRestro: [AllCategoryRestaurantModel] = []
    var allRestrorant: [RestaurantListModel] = []
    var quickPicksRestrorant: [RestaurantListModel] = []
    var cuisineNameee:String?
    private let refreshControl = UIRefreshControl()
    var colorCode: String?
    var colorCodeCallback: ((String?) -> Void)?
    
    //MARK: lifeCycle
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUpUI()
        self.setUpTableView()
        self.viewNoRestro.isHidden = true
        self.setupRefreshControl()
        DispatchQueue.main.async{
            self.skeletonStartView()
        }
    }
    
    private func setupRefreshControl() {
        refreshControl.addTarget(self, action: #selector(refreshData), for: .valueChanged)
        // Add the refresh control to your scroll view
        scrollView.refreshControl = refreshControl
    }
    @objc private func refreshData() {
        self.getAllCategoryRestoApi(cuisineName: "", longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "")
        getDeliveryTakeawayRes(deliveryType: 1, longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, search: "")
    }
    
    override func viewWillAppear(_ animated: Bool) {
       
        self.getAllCategoryRestoApi(cuisineName: "", longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "")
        getDeliveryTakeawayRes(deliveryType: 1, longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, search: "")
        UserDefaults.standard.set(nil, forKey: "selectedCategoryIndices")
    }
    
    func setUpUI(){
        self.setUpCollectionView()
        self.quickStackView.layer.cornerRadius = 14
        self.viewCuisineFilterSelection.isHidden = true
    }
    
    //MARK: setUp tableView
    func setUpTableView(){
        restaurantTableView.delegate = self
        restaurantTableView.dataSource = self
        self.restaurantTableView.showsVerticalScrollIndicator = false
        restaurantTableView.register(UINib(nibName: RestaurantCategoryTableCell.identifier, bundle: nil), forCellReuseIdentifier: RestaurantCategoryTableCell.identifier)
        restaurantTableView.register(UINib(nibName: FoodBannerTableCell.identifier, bundle: nil), forCellReuseIdentifier: FoodBannerTableCell.identifier)
    }
    
    //MARK: setUp collectionView
    func setUpCollectionView(){
        self.quickPicksCollectionView.delegate = self
        self.quickPicksCollectionView.dataSource = self
        self.quickPicksCollectionView.register(TopRatedCollectionCell.nib, forCellWithReuseIdentifier: TopRatedCollectionCell.identifier)
        
        self.allRestaurantCollectionView.delegate = self
        self.allRestaurantCollectionView.dataSource = self
        self.allRestaurantCollectionView.register(TopRatedCollectionCell.nib, forCellWithReuseIdentifier: TopRatedCollectionCell.identifier)
    }
    
    func setUpPicksType(index:Int){
        self.btnDeliveryTakeway.forEach{
            $0.backgroundColor = UIColor(hexString: "#DAF4EB")
            $0.setTitleColor(UIColor(hexString: "#333333"), for: .normal)
        }
        self.btnDeliveryTakeway[index].backgroundColor = UIColor(hexString: "#33BD8C")
        self.btnDeliveryTakeway[index].setTitleColor(UIColor(hexString: "#FFFFFF"), for: .normal)
    }
    func didTapAllRestaurants() {
            let vc = AllRestaurantsVC.instantiate(fromAppStoryboard: .Home)
        vc.screenType = 1
            self.navigationController?.pushViewController(vc, animated: true)
        }
    
    //MARK: Button Actions
    @IBAction func btnTapback(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapLocation(_ sender: UIButton) {
        let vc = SearchLocationVC.instantiate(fromAppStoryboard: .Home)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapSearch(_ sender: UIButton) {
        let vc = SearchRestroAndFoodVC.instantiate(fromAppStoryboard: .Home)
        vc.searchScreenType = 0
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapRatingFilter(_ sender: UIButton) {
        let vc = FilterVC.instantiate(fromAppStoryboard: .Home)
        vc.filterScreenType = 0
        self.navigationController?.present(vc, animated: true)
    }
    
    @IBAction func btnTapPriceFilter(_ sender: UIButton) {
        let vc = FilterVC.instantiate(fromAppStoryboard: .Home)
        vc.filterScreenType = 1
        self.navigationController?.present(vc, animated: true)
    }
    
    @IBAction func btnTapCuisineFilter(_ sender: UIButton) {
        let vc = CuisineFilterVC.instantiate(fromAppStoryboard: .Home)
        vc.applyCallBack = { cuisineName in
            self.cuisineNameee = cuisineName
            self.getAllCategoryRestoApi(cuisineName: cuisineName, longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "")
            self.viewCuisineFilterSelection.isHidden = false
        }
        
        vc.resetCallBack = {
            UserDefaults.standard.set(nil, forKey: "selectedCategoryIndices")
            self.getAllCategoryRestoApi(cuisineName: "", longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "")
            self.viewCuisineFilterSelection.isHidden = true
        }
        self.navigationController?.present(vc, animated: true)
    }
    
    @IBAction func btnTapDeliveryFilter(_ sender: UIButton) {
        let vc = FilterVC.instantiate(fromAppStoryboard: .Home)
        vc.filterScreenType = 2
        self.navigationController?.present(vc, animated: true)
    }
    
    @IBAction func btnTapDeliveryTakeway(_ sender: UIButton) {
        self.setUpPicksType(index: sender.tag)
        if sender.tag == 0{
            getDeliveryTakeawayRes(deliveryType: 1, longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, search: "")
        }else if sender.tag == 1{
            getDeliveryTakeawayRes(deliveryType: 2, longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, search: "")
        }
    }
    
    @IBAction func btnTapAllDeliverytakeaway(_ sender: UIButton) {
        let vc = AllRestaurantsVC.instantiate(fromAppStoryboard: .Home)
        vc.screenType = 3
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapAllRestaurent(_ sender: UIButton) {
        self.didTapAllRestaurants()
    }
    
    @IBAction func btnTapOffer(_ sender: UIButton) {
//        let vc = OfferRestaurantListVC.instantiate(fromAppStoryboard: .Home)
//        self.navigationController?.present(vc, animated: true)
    }
}
//MARK: tableview Extension
extension OrderFoodVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        arrAllCateRestro[section].restaurants?.count == 0 || arrAllCateRestro[section].banners?.count == 0 ? 0 : 1
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return arrAllCateRestro.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let category = arrAllCateRestro[indexPath.section]
        let identifier: String
        if category.categoryName == "categoryBanners" {
            identifier = "FoodBannerTableCell"
            let cell = tableView.dequeueReusableCell(withIdentifier: identifier, for: indexPath) as! FoodBannerTableCell
            cell.configure(banner: category.banners)
            cell.bannerOfferCallBack1 = { offerId in
                let vc = AllRestaurantsVC.instantiate(fromAppStoryboard: .Home)
                vc.offerId = offerId
                vc.screenType = 2
                self.navigationController?.pushViewController(vc, animated: true)
            }
//            colorCode = {
//
//            }
            return cell
        } else {
            identifier = "RestaurantCategoryTableCell"
            let cell = tableView.dequeueReusableCell(withIdentifier: identifier, for: indexPath) as! RestaurantCategoryTableCell
            cell.categotyCellType = 0
            cell.configure(restaurant: category.restaurants)
            cell.colorCode = { color in
                self.colorCode = color
                self.colorCodeCallback?(color)
            }
            cell.lblRestroCatName.text = category.categoryName
            cell.delegate = self
            cell.btnGymNaerBy.isHidden = true
            cell.forwordCallBack = {
                let vc = AllRestaurantsVC.instantiate(fromAppStoryboard: .Home)
                vc.categoryId = category._id
                vc.screenType = 0
                self.navigationController?.pushViewController(vc, animated: true)
            }
            cell.favCallback = { restroId in
                self.addRemoveFavouriteRestaurant(restaurantID: restroId)
            }
            cell.restaurantCollectionView.reloadData()
            
            return cell
        }
    }
    
    func didSelectRestaurant(withID id: String, distance: Double?, colorCode: String) {
            let vc = DetailPageVC.instantiate(fromAppStoryboard: .Home)
            vc.restroID = id
            vc.distanceInKm = distance
            vc.colorCode = colorCode
            self.navigationController?.pushViewController(vc, animated: true)
        }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}

//MARK: collectionView Extension
extension OrderFoodVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        switch collectionView {
        case quickPicksCollectionView :
            return quickPicksRestrorant.count
        case allRestaurantCollectionView:
            return allRestrorant.count
        default:
            break
        }
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        switch collectionView {
        case quickPicksCollectionView:
            let obj = quickPicksRestrorant[indexPath.row]
            let cell = quickPicksCollectionView.dequeueReusableCell(withReuseIdentifier: "TopRatedCollectionCell", for: indexPath)
            as! TopRatedCollectionCell
            cell.lblRestaurantName.text = obj.resName
            cell.imgRestaurant.sd_setImage(with: URL(string: String.getString(obj.addressDetails?.resLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
            cell.restroCateList = obj
        
            let distance = obj.distanceInKm ?? 0.0
            let formattedAmount = String(format: "%.2f", distance)
            cell.lblDistance.text = String.getString(distance) + " kms"
            cell.lblDeliveryFee.text = "KD " + String.getString(obj.deliveryAmount)
            if Global.shared.user?.mobileNumber != nil{
                if obj.isWishlist == true{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_active"), for: .normal)
                }else{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_inactive"), for: .normal)
                }
            }else{
                cell.viewFav.isHidden = true
            }
            
            cell.favRestroCallBack = {
                self.addRemoveFavouriteRestaurant(restaurantID: obj._id ?? "")
            }
            cell.cuisineTypeCollectionView.reloadData()
            return cell
        case allRestaurantCollectionView:
            let obj = allRestrorant[indexPath.row]
            let cell = allRestaurantCollectionView.dequeueReusableCell(withReuseIdentifier: "TopRatedCollectionCell", for: indexPath)
            as! TopRatedCollectionCell
            cell.lblRestaurantName.text = obj.resName
         
            
            cell.imgRestaurant.sd_setImage(with: URL(string: String.getString(obj.addressDetails?.resLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
            cell.restroCateList = obj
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
                cell.viewFav.isHidden = true
            }
            
            cell.favRestroCallBack = {
                self.addRemoveFavouriteRestaurant(restaurantID: obj._id ?? "")
            }
            cell.cuisineTypeCollectionView.reloadData()
            return cell
        default:
            break
        }
        return UICollectionViewCell()
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
            if collectionView == quickPicksCollectionView {
                let isLastItem = indexPath.row == quickPicksRestrorant.count - 1
                let width = quickPicksCollectionView.layer.frame.width / 1.3
                return CGSize(width: width - (isLastItem ? 20 : 0), height: 225)
            }else if collectionView == allRestaurantCollectionView{
                let isLastItem = indexPath.row == allRestrorant.count - 1
                let width = allRestaurantCollectionView.layer.frame.width / 1.3
                return CGSize(width: width - (isLastItem ? 20 : 0), height: 225)
            }
            return CGSize(width: quickPicksCollectionView.layer.frame.width / 1.3, height: 225)
        }

        func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
            return UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 20)
//            return UIEdgeInsets.zero
        }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        switch collectionView {
        case quickPicksCollectionView:
            let obj = quickPicksRestrorant[indexPath.row]
            let vc = DetailPageVC.instantiate(fromAppStoryboard: .Home)
            vc.restroID = obj._id
            self.navigationController?.pushViewController(vc, animated: true)
        case allRestaurantCollectionView:
            let obj = allRestrorant[indexPath.row]
            let vc = DetailPageVC.instantiate(fromAppStoryboard: .Home)
            vc.restroID = obj._id
            self.navigationController?.pushViewController(vc, animated: true)
        default:
            break
        }
    }
}

//MARK: Api Integration
extension OrderFoodVC{
    private func getAllCategoryRestoApi(cuisineName:String, longitude:Double, latitude:Double, Search:String) {
        WebService.sharedInstance.allCategoryRestaurant(cuisineName: cuisineName, long:longitude, lat: latitude, Search: Search) { list in
            self.arrAllCateRestro = list
            self.restaurantTableView.reloadData()
            self.refreshControl.endRefreshing()
            self.skeletonStopView()
        }
    }
    
    private func addRemoveFavouriteRestaurant(restaurantID:String) {
        WebService.sharedInstance.favouriteAddRemove(restroID: restaurantID) { list in
            self.allRestoApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, search: "")
            self.getAllCategoryRestoApi(cuisineName: "", longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "")
        }
    }
    
    private func getDeliveryTakeawayRes(deliveryType:Int, longitude:Double, latitude:Double, search:String) {
        WebService.sharedInstance.getDeliveryTakeawayRest(deliveryType: deliveryType, long: longitude, lat: latitude, Search: search) { list in
            self.quickPicksRestrorant = list
            if list.count == 0{
                self.viewNoRestro.isHidden = false
                self.heightQuickPic.constant = 130
                self.quickPicksCollectionView.isHidden = true
            }else{
                self.viewNoRestro.isHidden = true
                self.heightQuickPic.constant = 205
                self.quickPicksCollectionView.isHidden = false
            }
            self.allRestoApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, search: "")
            self.quickPicksCollectionView.reloadData()
            self.refreshControl.endRefreshing() 
        }
    }
    
    private func allRestoApi(longitude:Double, latitude:Double, search:String) {
        WebService.sharedInstance.allRestaurant(long:longitude, lat:latitude, search: search) { list in
            self.allRestrorant = list
            self.viewNoRestro.isHidden = list.count != 0
            self.allRestaurantCollectionView.reloadData()
        }
    }
}

extension OrderFoodVC: SkeletonCollectionViewDelegate, SkeletonCollectionViewDataSource {
    func collectionSkeletonView(_ skeletonView: UICollectionView, cellIdentifierForItemAt indexPath: IndexPath) -> SkeletonView.ReusableCellIdentifier {
        if skeletonView == quickPicksCollectionView {
            return "TopRatedCollectionCell"
        } else if skeletonView == allRestaurantCollectionView {
            return "TopRatedCollectionCell"
        } else {
            fatalError("Unknown collection view")
        }
    }
}

// MARK: Skeleton View Functionality
extension OrderFoodVC {
    /// Views to apply skeleton animation
    private var skeletonableViews: [UIView] {
        return [
            quickPicksCollectionView, allRestaurantCollectionView, quickStackView, stackViewFilterType,lblQickPicks,lblAllRestaurant,viewSearch, restaurantTableView
        ]
    }
    /// Views to apply skeleton animation along with their corner radii
    private var skeletonableViewsWithCornerRadius: [(view: UIView, cornerRadius: CGFloat)] {
        return [
            (allRestaurantCollectionView, 8),
            (quickStackView, 16),
            (stackViewFilterType, 10),
            (lblQickPicks, 4),
            (lblAllRestaurant, 4),
            (viewSearch, 8),
            (restaurantTableView, 8)
        ]
    }

    /// Starts skeleton animation for specified views with their corner radii.
    func skeletonStartView() {
        skeletonableViewsWithCornerRadius.forEach { entry in
            applySkeleton(to: entry.view, cornerRadius: entry.cornerRadius)
        }
    }
    /// Stops skeleton animation with a delay and reloads content.
    func skeletonStopView() {
            self.stopAndHideSkeleton(for: self.skeletonableViews)
            self.quickPicksCollectionView.reloadData()
        }
    
    /// Applies skeleton animation to a view with specified corner radius.
    /// - Parameters:
    ///   - view: The view to apply skeleton animation to.
    ///   - cornerRadius: The corner radius for the skeleton layer.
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

    /// Stops skeleton animation for a list of views.
    /// - Parameter views: The views to stop skeleton animation for.
    private func stopAndHideSkeleton(for views: [UIView]) {
        views.forEach { view in
            view.stopSkeletonAnimation()
            view.hideSkeleton(reloadDataAfter: true, transition: .crossDissolve(0.25))
        }
    }
}
