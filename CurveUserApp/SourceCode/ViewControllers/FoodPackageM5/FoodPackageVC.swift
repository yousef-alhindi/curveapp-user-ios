//
//  FoodPackageVC.swift
//  CurveUserApp
//
//  Created by fluper on 11/10/24.
//

import UIKit
import Device
import SkeletonView

class FoodPackageVC: UIViewController, RestaurantCategoryTableCellDelegate, UITextFieldDelegate {
    
    @IBOutlet weak var lblRestroPackage: UILabel!
    @IBOutlet weak var lblAdminPackage: UILabel!
    @IBOutlet weak var viewBottomRestro: UIView!
    @IBOutlet weak var viewBottomAdmin: UIView!
    @IBOutlet weak var tblPackage: TableViewDynamicHeight!
    @IBOutlet weak var viewTop: UIView!
    @IBOutlet weak var bannerCollectionView: UICollectionView!{
        didSet {
            let layout = bannerCollectionView.collectionViewLayout as! UPCarouselFlowLayout
            layout.scrollDirection = .horizontal
            layout.spacingMode = .overlap(visibleOffset: 5)
            if Device.size() == .screen6_7Inch_2 || Device.size() == .screen6_7Inch {
                layout.itemSize = CGSizeMake(bannerCollectionView.bounds.size.width - 15, bannerCollectionView.frame.size.height)
            } else if Device.size() == .screen6_1Inch_2 || Device.size() == .screen6_1Inch {
                layout.itemSize = CGSizeMake(bannerCollectionView.frame.size.width - 20, bannerCollectionView.frame.size.height)
            } else if Device.size() == .screen5_4Inch || Device.size() == .screen5_8Inch {
                layout.itemSize = CGSizeMake(bannerCollectionView.frame.size.width - 40, bannerCollectionView.frame.size.height)
            } else {
                layout.itemSize = CGSizeMake(bannerCollectionView.frame.size.width - 20, bannerCollectionView.frame.size.height)
            }
            bannerCollectionView.collectionViewLayout = layout
        }
    }
    @IBOutlet weak var viewPlanGoal: UIView!
    @IBOutlet weak var tableViewBottom: NSLayoutConstraint!
    @IBOutlet weak var txtSearch: UITextField!
    @IBOutlet weak var viewSerach: UIView!
    @IBOutlet weak var viewSearchwithButton: UIView!
    @IBOutlet weak var btnCross: UIButton!
    @IBOutlet weak var viewFilter: CustomView!
    @IBOutlet weak var stackView: UIStackView!
    
    var arrAllCateRestro: [AllCategoryRestaurantModel] = []
    var tableType = 0
    var arrAdminPackageList: [AdminPackageDataModel] = []
    var packageDuration:Int?
    var searchTimer: Timer?
    var serviceBanner: [BannerListModel] = []
    var bannerOfferCallBack2:((String)->())?
    var callBackValueSend: ((Int) -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.skeletonStartView()
        self.setUpTableView()
        self.setUpCollectionView()
        self.viewBottomRestro.isHidden = false
        self.viewBottomAdmin.isHidden = true
        self.lblRestroPackage.textColor = UIColor(hexString: "#333333")
        self.lblAdminPackage.textColor = UIColor(hexString: "#9D9D9D")
        self.setupSearchTextField()
        let getValue = UserDefaults.standard.string(forKey: "PlanGoal")
        if getValue == nil || getValue == "true" {
            self.viewTop.isHidden = false
            UserDefaults.standard.setValue("false", forKey: "PlanGoal")
        } else {
            self.viewTop.isHidden = true
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        btnCross.isHidden = true
        self.getRestaurantByPackageListApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, calory: kSharedAppDelegate.caloryInTake ?? "", goal: kSharedAppDelegate.goal ?? "")
    }
    
    func setUpCollectionView(){
        if tableType == 0{
            bannerCollectionView.isHidden = true
            viewSerach.isHidden = true
            viewSearchwithButton.isHidden = false
        }else if tableType == 1{
            viewSerach.isHidden = false
            viewSearchwithButton.isHidden = true
            bannerCollectionView.isHidden = false
            bannerCollectionView.delegate = self
            bannerCollectionView.dataSource = self
            self.bannerCollectionView.register(FoodBannerCollectionCell.nib, forCellWithReuseIdentifier: FoodBannerCollectionCell.identifier)
        }
    }
    //MARK: tableView Set UP
    func setUpTableView(){
        tblPackage.delegate = self
        tblPackage.dataSource = self
        
        if tableType == 0{
            tblPackage.register(UINib(nibName: RestaurantCategoryTableCell.identifier, bundle: nil), forCellReuseIdentifier: RestaurantCategoryTableCell.identifier)
            tblPackage.register(UINib(nibName: FoodBannerTableCell.identifier, bundle: nil), forCellReuseIdentifier: FoodBannerTableCell.identifier)
            self.tblPackage.reloadData()
        }else if tableType == 1{
            tblPackage.register(UINib(nibName: AdminPackageTableCell.identifier, bundle: nil), forCellReuseIdentifier: AdminPackageTableCell.identifier)
            self.tblPackage.reloadData()
        }
    }
    
    //MARK: serch Function
    private func setupSearchTextField() {
        txtSearch.delegate = self
        txtSearch.addTarget(self, action: #selector(textFieldDidEditingChanged(_:)), for: .editingChanged)
    }
    
    @objc func textFieldDidEditingChanged(_ textField: UITextField) {
        btnCross.isHidden = false
        if searchTimer != nil {
            searchTimer?.invalidate()
            searchTimer = nil
        }
        searchTimer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(searchForKeyword(_:)), userInfo: textField.text!, repeats: false)
    }
    
    @objc func searchForKeyword(_ timer: Timer) {
        if let keyword = timer.userInfo as? String {
            if !keyword.isEmpty {
                self.getAdminPackageApi(long: kSharedAppDelegate.longitude, lat: kSharedAppDelegate.latitude, search: keyword, duration: packageDuration ?? 0, offerId: "")
            }else {
                arrAdminPackageList.removeAll()
                self.getAdminPackageApi(long: kSharedAppDelegate.longitude, lat: kSharedAppDelegate.latitude, search: "", duration: packageDuration ?? 0, offerId: "")
                tblPackage.reloadData()
            }
        }
    }
    
    @IBAction func btnTapSearch(_ sender: UIButton) {
        let vc = SearchRestroAndFoodVC.instantiate(fromAppStoryboard: .Home)
        vc.searchScreenType = 1
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    @IBAction func btnTapCross(_ sender: UIButton) {
        if tableType == 0{
            
        }else if tableType == 1{
            btnCross.isHidden = true
            self.txtSearch.text = ""
            arrAdminPackageList.removeAll()
            self.getAdminPackageApi(long: kSharedAppDelegate.longitude, lat: kSharedAppDelegate.latitude, search: "", duration: packageDuration ?? 0, offerId: "")
            tblPackage.reloadData()
        }
    }
    
    @IBAction func btnTapFilter(_ sender: UIButton) {
        if tableType == 0{
            let vc = FilterVC.instantiate(fromAppStoryboard: .Home)
            vc.filterScreenType = 0
            self.navigationController?.present(vc, animated: true)
        }else if tableType == 1{
            let vc = FilterVC.instantiate(fromAppStoryboard: .Home)
            vc.filterScreenType = 3
            vc.packageDurationCallBack = { packageDuration in
                self.getAdminPackageApi(long: kSharedAppDelegate.longitude, lat: kSharedAppDelegate.latitude, search: "", duration: packageDuration ?? 0, offerId: "")
                self.packageDuration = packageDuration ?? 0
            }
            vc.duration = packageDuration
            self.navigationController?.present(vc, animated: true)
        }
    }
    
    @IBAction func btnTapPackageType(_ sender: UIButton) {
        switch sender.tag {
        case 0:
            self.tableType = 0
            self.viewBottomRestro.isHidden = false
            self.viewBottomAdmin.isHidden = true
            self.lblRestroPackage.textColor = UIColor(hexString: "#333333")
            self.lblAdminPackage.textColor = UIColor(hexString: "#9D9D9D")
            self.setUpTableView()
            self.setUpCollectionView()
            self.callBackValueSend?(1)
        case 1:
            self.tableType = 1
            self.viewBottomRestro.isHidden = true
            self.viewBottomAdmin.isHidden = false
            self.lblAdminPackage.textColor = UIColor(hexString: "#333333")
            self.lblRestroPackage.textColor = UIColor(hexString: "#9D9D9D")
            self.setUpTableView()
            self.setUpCollectionView()
            self.getAdminPackageApi(long: kSharedAppDelegate.longitude, lat: kSharedAppDelegate.latitude, search: "", duration: 0, offerId: "")
            self.callBackValueSend?(2)
        default:
            break
        }
    }
    
    @IBAction func btnTapPlanGoal(_ sender: UIButton) {
        self.viewTop.isHidden = false
    }
    
    @IBAction func btnTapCalculate(_ sender: UIButton) {
        let vc = SurveyFirstStepVC.instantiate(fromAppStoryboard: .FoodPackage)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapSkip(_ sender: UIButton) {
        self.viewTop.isHidden = true
    }
    
}
extension FoodPackageVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if tableType == 0{
            return arrAllCateRestro[section].restaurants?.count == 0 || arrAllCateRestro[section].banners?.count == 0 ? 0 : 1
        }else if tableType == 1{
            return arrAdminPackageList.count
        }
        return 0
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        if tableType == 0{
            return arrAllCateRestro.count
        }else if tableType == 1{
            return 1
        }
        return 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableType == 0{
            let category = arrAllCateRestro[indexPath.section]
            let identifier: String
            if category.categoryName == "categoryBanners" {
                identifier = "FoodBannerTableCell"
                let cell = tableView.dequeueReusableCell(withIdentifier: identifier, for: indexPath) as! FoodBannerTableCell
                cell.configure(banner: category.banners)
                cell.bannerOfferCallBack1 = { offerId in
                    let vc = AllRestaurantsVC.instantiate(fromAppStoryboard: .Home)
                    vc.offerId = offerId
                    vc.screenType = 5
                    self.navigationController?.pushViewController(vc, animated: true)
                }
                return cell
            } else {
                identifier = "RestaurantCategoryTableCell"
                let cell = tableView.dequeueReusableCell(withIdentifier: identifier, for: indexPath) as! RestaurantCategoryTableCell
                cell.configure(restaurant: category.restaurants)
                cell.lblRestroCatName.text = category.categoryName
                cell.delegate = self
                cell.categotyCellType = 1
                cell.btnGymNaerBy.isHidden = true
                cell.forwordCallBack = {
                    let vc = AllRestaurantsVC.instantiate(fromAppStoryboard: .Home)
                    vc.categoryId = category._id
                    vc.screenType = 4
                    self.navigationController?.pushViewController(vc, animated: true)
                }
                cell.favCallback = { restroId in
                    self.addRemoveFavouriteRestaurant(restaurantID: restroId)
                }
                cell.restaurantCollectionView.reloadData()
                return cell
            }
        }else if tableType == 1{
            let obj = arrAdminPackageList[indexPath.row]
            let cell = tblPackage.dequeueReusableCell(withIdentifier: "AdminPackageTableCell", for: indexPath) as!
            AdminPackageTableCell
            cell.lblName.text = obj.name
            cell.lblDescription.text = obj.description
            cell.lblPrice.text = "KD " + String.getString(obj.price)
            cell.lblRestCount.text = String.getString(obj.totalRestaurants)
            cell.imgPackage.sd_setImage(with: URL(string: String.getString(obj.image)), placeholderImage: UIImage(named: "food_package"), options: .highPriority, completed: nil)
            if obj.duration == 1{
                cell.lblPackageType.text = "Weekly".localiz()
            }else if obj.duration == 2{
                cell.lblPackageType.text = "Monthly".localiz()
            }
            let attributedText = NSMutableAttributedString(
                string: "T & C    ",
                attributes: [.font: UIFont(name: "Montserrat-SemiBold", size: 11) ?? .systemFont(ofSize: 11, weight: .semibold), .foregroundColor: UIColor.black]
            )
            attributedText.append(NSAttributedString(
                string: obj.termAndCondition ?? "",
                attributes: [.font: UIFont(name: "Montserrat-Regular", size: 12) ?? ""]
            ))
            cell.lblTermAndCondition.attributedText = attributedText
            return cell
        }
        return UITableViewCell()
    }
    
    func didSelectRestaurant(withID id: String, distance: Double?, colorCode: String) {
        let vc = FoodPackageDetailVC.instantiate(fromAppStoryboard: .FoodPackage)
        vc.restroId = id
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if tableType == 1{
            let obj = arrAdminPackageList[indexPath.row]
            let vc = RestaurantsVC.instantiate(fromAppStoryboard: .FoodPackage)
            vc.packageId = obj._id ?? ""
            vc.upToValue = obj.upTo
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}

extension FoodPackageVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return serviceBanner.count * 1000
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = bannerCollectionView.dequeueReusableCell(withReuseIdentifier: "FoodBannerCollectionCell", for: indexPath) as! FoodBannerCollectionCell
        cell.configure(banner: serviceBanner[indexPath.row % serviceBanner.count])
        cell.bannerOfferCallBack = { offerId in
            let vc = AdminPackageOfferVC.instantiate(fromAppStoryboard: .FoodPackage)
            vc.offerId = offerId
            self.navigationController?.pushViewController(vc, animated: true)
        }
        return cell
    }
}
//MARK: Api Integration
extension FoodPackageVC{
    private func getRestaurantByPackageListApi(longitude:Double, latitude:Double, calory:String, goal:String) {
        WebService.sharedInstance.getRestaurantByPackageList(long: longitude, lat: latitude, search: "", calory: calory, goal: goal) { list in
            self.arrAllCateRestro = list
            self.tblPackage.reloadData()
            self.skeletonStopView()
        }
    }
    
    private func addRemoveFavouriteRestaurant(restaurantID:String) {
        WebService.sharedInstance.favouriteAddRemove(restroID: restaurantID) { list in
            self.getRestaurantByPackageListApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, calory: kSharedAppDelegate.caloryInTake ?? "", goal: kSharedAppDelegate.goal ?? "")
        }
    }
    
    //Get admin package
    // duration for weekly = 1, for monthly = 2, for all = 0
    private func getAdminPackageApi(long:Double, lat:Double, search:String, duration:Int, offerId:String) {
        WebService.sharedInstance.getAdminPackage(long: long, lat: lat, search: search, duration: duration, offerId: offerId) { list in
            self.arrAdminPackageList = list
            self.tblPackage.reloadData()
            self.getFoodPackagServiceBannerApi()
        }
    }
    
    private func getFoodPackagServiceBannerApi() {
        WebService.sharedInstance.getFoodPackageServiceBanner { list in
            self.serviceBanner = list
            self.bannerCollectionView.reloadData()
        }
    }
}

extension FoodPackageVC: SkeletonCollectionViewDelegate, SkeletonCollectionViewDataSource {
    func collectionSkeletonView(_ skeletonView: UICollectionView, cellIdentifierForItemAt indexPath: IndexPath) -> SkeletonView.ReusableCellIdentifier {
            return "FoodBannerCollectionCell"
    }
}

// MARK: Skeleton View Functionality
extension FoodPackageVC {
    private var skeletonableViews: [UIView] {
        return [
            tblPackage, viewSerach, viewPlanGoal, viewFilter,viewSearchwithButton,stackView,
        ]
    }
    private var skeletonableViewsWithCornerRadius: [(view: UIView, cornerRadius: CGFloat)] {
        return [
            (tblPackage, 8),(viewSerach, 4),(viewPlanGoal, 4),(viewFilter, 4),(viewSearchwithButton, 4),(stackView, 4)
        ]
    }

    func skeletonStartView() {
        skeletonableViewsWithCornerRadius.forEach { entry in
            applySkeleton(to: entry.view, cornerRadius: entry.cornerRadius)
        }
    }
    func skeletonStopView() {
            self.stopAndHideSkeleton(for: self.skeletonableViews)
            self.tblPackage.reloadData()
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

