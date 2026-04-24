//
//  FoodPackageDetailVC.swift
//  CurveUserApp
//
//  Created by fluper on 11/10/24.
//

import UIKit
import SkeletonView

class FoodPackageDetailVC: UIViewController {
    
    @IBOutlet weak var imgPackage: UIImageView!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var lblRating: UILabel!
    @IBOutlet weak var lblAddressDistance: UILabel!
    @IBOutlet weak var tblPackage: TableViewDynamicHeight!
    @IBOutlet weak var bannerCollectionView: UICollectionView!{
        didSet{
            bannerCollectionView.collectionViewLayout = getBannerCollectionLayout()
        }
    }
    @IBOutlet weak var btnFavourite: UIButton!
    @IBOutlet weak var viewCartBottom: CustomView!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var tbleViewBottom: NSLayoutConstraint!
    @IBOutlet weak var pageController: UIPageControl!
    @IBOutlet weak var tableViewVerticalSpace: NSLayoutConstraint!
    @IBOutlet weak var baseTopView: UIView!
    @IBOutlet weak var baseScrollView: UIScrollView!{
        didSet {
            baseScrollView.delegate = self
        }
    }
    @IBOutlet weak var btnBack: CustomButton!
    @IBOutlet weak var imgLocation: UIImageView!
    @IBOutlet weak var imgstar: UIImageView!
    @IBOutlet weak var lblRatingCount: UILabel!
    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var viewfav: CustomView!
    
    var detailPage : DetailPageModel?
    var restroId:String?
    var arrRestroPackage: [RestaurantPackageDataModel] = []
    var addToCartRestPackage:AddToCartRestroPackageModel?
    var singleRestCart:AddToCartRestroPackageModel?
    var weeklybutton = false
    var monthlybutton = false
    var packageID:String?
    var duration:Int?
    var arrBannerData: [BannerOfferData] = []
    var counter = 0
    var currentIndex = 0
    var currentDay:String?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.skeletonStartView()
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE" // Full name of the day (e.g., Monday, Tuesday)
        currentDay = dateFormatter.string(from: Date())
        self.setUpTableView()
        self.viewCartBottom.isHidden = true
        self.baseTopView.backgroundColor = .clear
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.getPackageRestroDetailPage(restaurantID: restroId ?? "", lat: kSharedAppDelegate.latitude, long: kSharedAppDelegate.longitude)
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let view1FrameInScrollView = imgPackage.convert(imgPackage.bounds, to: baseScrollView)
        let view2FrameInScrollView = baseTopView.convert(baseTopView.bounds, to: baseScrollView)
        
        if view1FrameInScrollView.maxY < view2FrameInScrollView.maxY {
            self.baseTopView.backgroundColor = .white
            self.btnBack.backgroundColor = .clear
        }else{
            self.baseTopView.backgroundColor = .clear
            self.btnBack.backgroundColor = UIColor(hexString: "0B0B0B").withAlphaComponent(0.4)
        }
    }
    
    //MARK: setUp tableView
    func setUpTableView(){
        self.tblPackage.showsVerticalScrollIndicator = false
        tblPackage.register(UINib(nibName: DeitPackageTableCell.identifier, bundle: nil), forCellReuseIdentifier: DeitPackageTableCell.identifier)
    }
    
    func setUpData(){
        self.lblName.text = detailPage?.resName
        self.lblAddressDistance.text = (detailPage?.addressDetails?.address ?? "") + "  |  " + String.getString(detailPage?.distance) + " kms"
        self.imgPackage.sd_setImage(with: URL(string: String.getString(detailPage?.addressDetails?.resLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
        if detailPage?.isWishlist == true{
            self.btnFavourite.setImage(UIImage(named: "faavourite_active"), for: .normal)
        }else{
            self.btnFavourite.setImage(UIImage(named: "faavourite_inactive"), for: .normal)
        }
        if singleRestCart == nil{
            viewCartBottom.isHidden = true
            tbleViewBottom.constant = 30
        }else{
            viewCartBottom.isHidden = false
            tbleViewBottom.constant = 100
        }
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapFavorite(_ sender: UIButton) {
        self.addRemoveFavouriteRestaurant(restaurantID: detailPage?._id ?? "")
    }
    
    @IBAction func btnTapViewCart(_ sender: UIButton) {
        let vc = RestaurantCartListVC.instantiate(fromAppStoryboard: .FoodPackage)
        vc.restroID = restroId
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

extension FoodPackageDetailVC: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return arrRestroPackage.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        var obj = arrRestroPackage[indexPath.row]
        let cell = tblPackage.dequeueReusableCell(withIdentifier: "DeitPackageTableCell", for: indexPath) as! DeitPackageTableCell
        cell.lblName.text = obj.name
        cell.lblDescription.text = obj.description
        
        let attributedText = NSMutableAttributedString(
            string: "T & C    ",
            attributes: [.font: UIFont(name: "Montserrat-SemiBold", size: 11) ?? .systemFont(ofSize: 11, weight: .semibold), .foregroundColor: UIColor.black]
        )
        attributedText.append(NSAttributedString(
            string: obj.termsAndCondition ?? "",
            attributes: [.font: UIFont(name: "Montserrat-Regular", size: 12) ?? ""]
        ))
        cell.lblTermAndCondition.attributedText = attributedText
        
        cell.viewMoreCallBack = {
            let vc = ViewMenuListVC.instantiate(fromAppStoryboard: .FoodPackage)
            vc.categoeyList = obj.categories
            self.navigationController?.present(vc, animated: true)
        }
        
        cell.btnWeekly.setTitleColor(UIColor(hexString: "#333333"), for: .normal)
        cell.btnMonthly.setTitleColor(UIColor(hexString: "#333333"), for: .normal)

        // Check for matching package ID
        if obj._id == packageID, let durations = obj.durations {
            for durationObj in durations {
                if durationObj.duration == duration {
                    if duration == 1 {
                        cell.btnWeekly.setTitleColor(UIColor(hexString: "#EA4335"), for: .normal)
                        break
                    } else if duration == 2 {
                        cell.btnMonthly.setTitleColor(UIColor(hexString: "#EA4335"), for: .normal)
                        break
                    }
                }
            }
        }

        if let durations = obj.durations  {
            for duration in durations {
                if duration.duration == 1 {
                    obj.isWeeklyEnable = true
                }
                if duration.duration == 2 {
                    obj.isMonthlyEnable = true
                }
            }
        }

        cell.weeklyCallBack = {
            if Global.shared.user?.mobileNumber != nil{
                if self.detailPage?.active == true && self.detailPage?.documents?.workingDays?.contains(self.currentDay ?? "") == true {
                    if obj.isWeeklyEnable == true {
                        self.addToCartRestroPackageApi(packageId: obj._id ?? "", durationId: obj.durations?.first?._id ?? "")
                    } else {
                        self.showAlert(msg: "Weekly package is not available.".localiz())
                    }
                }else{
                    self.showSimpleAlert(msg: "Restaurant is not accepting order today".localiz())
                }
            }else{
                CommonUtils.showToast(message: "Please Login!".localiz())
                let vc = LoginVC.instantiate(fromAppStoryboard: .Main)
                vc.modalTransitionStyle = .crossDissolve
                vc.modalPresentationStyle = .overFullScreen
                vc.isGuest = true
                vc.isGuestCallBack = {
                    let vc = OtpVerificationVC.instantiate(fromAppStoryboard: .Main)
                    vc.otpScreenType = 0
                    vc.modalPresentationStyle = .overFullScreen
                    vc.modalTransitionStyle = .crossDissolve
                    vc.isGuestComing = true
                    vc.isGuestCallBack = { getProfileStatus in
                        if getProfileStatus == true{
                            self.dismiss(animated: true)
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1){
                                self.getSingleRestCartApi(restroID: self.restroId ?? "")
                            }
                        }else{
                            let vc = CompleteProfileViewController.instantiate(fromAppStoryboard: .Main)
                            vc.isGuest = true
                            vc.completeBackCallBack = {
                                let vc = LoginVC.instantiate(fromAppStoryboard: .Main)
                                self.navigationController?.pushViewController(vc, animated: false)
                            }
                            self.navigationController?.pushViewController(vc, animated: true)
                        }
                    }
                    vc.backCallBack = {
                        let vc = LoginVC.instantiate(fromAppStoryboard: .Main)
                        vc.isGuest = true
                        vc.modalTransitionStyle = .crossDissolve
                        vc.modalPresentationStyle = .overFullScreen
                        vc.isGuestCallBack = {
                            let vc = OtpVerificationVC.instantiate(fromAppStoryboard: .Main)
                            vc.otpScreenType = 0
                            vc.modalPresentationStyle = .overFullScreen
                            vc.modalTransitionStyle = .crossDissolve
                            vc.isGuestComing = true
                            vc.isGuestCallBack = { getProfileStatus in
                                if getProfileStatus == true{
                                    self.dismiss(animated: true)
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1){
                                        self.getSingleRestCartApi(restroID: self.restroId ?? "")
                                    }
                                }else{
                                    let vc = CompleteProfileViewController.instantiate(fromAppStoryboard: .Main)
                                    vc.isGuest = true
                                    vc.completeBackCallBack = {
                                        let vc = LoginVC.instantiate(fromAppStoryboard: .Main)
                                        self.navigationController?.pushViewController(vc, animated: false)
                                    }
                                    self.navigationController?.pushViewController(vc, animated: true)
                                }
                            }
                            vc.backCallBack = {
                                let vc = LoginVC.instantiate(fromAppStoryboard: .Main)
                                vc.isGuest = true
                                vc.modalTransitionStyle = .crossDissolve
                                vc.modalPresentationStyle = .overFullScreen
                                self.navigationController?.present(vc, animated: false)
                            }
                            self.navigationController?.present(vc, animated: false)
                        }
                        self.navigationController?.present(vc, animated: false)
                    }
                    self.navigationController?.present(vc, animated: false)
                }
                self.navigationController?.present(vc, animated: false)
            }
        }
        
        cell.monthlyCallBack = {
            if Global.shared.user?.mobileNumber != nil{
                if self.detailPage?.active == true && self.detailPage?.documents?.workingDays?.contains(self.currentDay ?? "") == true {
                    if obj.isMonthlyEnable == true {
                        self.addToCartRestroPackageApi(packageId: obj._id ?? "", durationId: obj.durations?.last?._id ?? "")
                    } else {
                        self.showAlert(msg: "Monthly package is not available.".localiz())
                    }
                }else{
                    self.showSimpleAlert(msg: "Restaurant is not accepting order today".localiz())
                }
            }else{
                CommonUtils.showToast(message: "Please Login!".localiz())
                let vc = LoginVC.instantiate(fromAppStoryboard: .Main)
                vc.modalTransitionStyle = .crossDissolve
                vc.modalPresentationStyle = .overFullScreen
                vc.isGuest = true
                vc.isGuestCallBack = {
                    let vc = OtpVerificationVC.instantiate(fromAppStoryboard: .Main)
                    vc.otpScreenType = 0
                    vc.modalPresentationStyle = .overFullScreen
                    vc.modalTransitionStyle = .crossDissolve
                    vc.isGuestComing = true
                    vc.isGuestCallBack = { getProfileStatus in
                        if getProfileStatus == true{
                            self.dismiss(animated: true)
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1){
                                self.getSingleRestCartApi(restroID: self.restroId ?? "")
                            }
                        }else{
                            let vc = CompleteProfileViewController.instantiate(fromAppStoryboard: .Main)
                            vc.isGuest = true
                            vc.completeBackCallBack = {
                                let vc = LoginVC.instantiate(fromAppStoryboard: .Main)
                                self.navigationController?.pushViewController(vc, animated: false)
                            }
                            self.navigationController?.pushViewController(vc, animated: true)
                        }
                    }
                    vc.backCallBack = {
                        let vc = LoginVC.instantiate(fromAppStoryboard: .Main)
                        vc.isGuest = true
                        vc.modalTransitionStyle = .crossDissolve
                        vc.modalPresentationStyle = .overFullScreen
                        vc.isGuestCallBack = {
                            let vc = OtpVerificationVC.instantiate(fromAppStoryboard: .Main)
                            vc.otpScreenType = 0
                            vc.modalPresentationStyle = .overFullScreen
                            vc.modalTransitionStyle = .crossDissolve
                            vc.isGuestComing = true
                            vc.isGuestCallBack = { getProfileStatus in
                                if getProfileStatus == true{
                                    self.dismiss(animated: true)
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1){
                                        self.getSingleRestCartApi(restroID: self.restroId ?? "")
                                    }
                                }else{
                                    let vc = CompleteProfileViewController.instantiate(fromAppStoryboard: .Main)
                                    vc.isGuest = true
                                    vc.completeBackCallBack = {
                                        let vc = LoginVC.instantiate(fromAppStoryboard: .Main)
                                        self.navigationController?.pushViewController(vc, animated: false)
                                    }
                                    self.navigationController?.pushViewController(vc, animated: true)
                                }
                            }
                            vc.backCallBack = {
                                let vc = LoginVC.instantiate(fromAppStoryboard: .Main)
                                vc.isGuest = true
                                vc.modalTransitionStyle = .crossDissolve
                                vc.modalPresentationStyle = .overFullScreen
                                self.navigationController?.present(vc, animated: false)
                            }
                            self.navigationController?.present(vc, animated: false)
                        }
                        self.navigationController?.present(vc, animated: false)
                    }
                    self.navigationController?.present(vc, animated: false)
                }
                self.navigationController?.present(vc, animated: false)
            }
        }
        
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}

extension FoodPackageDetailVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return arrBannerData.count > 1 ? Int.max : self.arrBannerData.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let obj = arrBannerData[indexPath.row % arrBannerData.count]
        let cell = bannerCollectionView.dequeueReusableCell(withReuseIdentifier: "DetailPageBannerCollectionCell", for: indexPath) as! DetailPageBannerCollectionCell
        if obj.eligibityCriteria == 1{
            cell.lblDescription.text = "Eligible for First Order".localiz()
        }else if obj.eligibityCriteria == 2{
            cell.lblDescription.text = "Eligible for Every Order".localiz()
        }
        
        if obj.percentDiscountValue != 0{
            if let discountValue = obj.percentDiscountValue {
                cell.lblDiscountPercentage.text = "GET \(discountValue)% OFF"
            }
        }else if obj.flatDiscountValue != 0{
            if let discountValue = obj.flatDiscountValue {
                cell.lblDiscountPercentage.text = "GET \(discountValue) FLAT OFF"
            }
        }else if obj.bogoValues?.buy != 0 && obj.bogoValues?.get != 0{
            cell.lblDiscountPercentage.text = "BUY \(String.getString(obj.bogoValues?.buy)) GET \(String.getString(obj.bogoValues?.get)) OFF"
        }
        return cell
    }
}

//MARK: Api Integration
extension FoodPackageDetailVC{
    private func getPackageRestroDetailPage(restaurantID:String, lat: Double, long:Double) {
        WebService.sharedInstance.getDetailPage(restaurantId: restaurantID, lat: lat, long: long) { list in
            self.detailPage = list
            self.setUpData()
            self.getRestaurantPackageApi(restroID: self.restroId ?? "", calory: kSharedAppDelegate.caloryInTake ?? "", goal: kSharedAppDelegate.goal ?? "")
            let login = UserDefaults.standard.string(forKey: "isLogin")
            if login == "Yes" || Global.shared.user?.mobileNumber != nil{
            }
            self.getBanner(restaurantID: self.restroId ?? "")
            self.skeletonStopView()
        }
    }
    
    private func addRemoveFavouriteRestaurant(restaurantID:String) {
        WebService.sharedInstance.favouriteAddRemove(restroID: restaurantID) { list in
            self.getPackageRestroDetailPage(restaurantID: self.restroId ?? "", lat: kSharedAppDelegate.latitude, long: kSharedAppDelegate.longitude)
        }
    }
    
    //MARK: Package List Restaurants
    private func getRestaurantPackageApi(restroID:String, calory:String, goal:String) {
        WebService.sharedInstance.getRestaurantPackage(restroId: restroID, calory: calory, goal: goal) { list in
            self.arrRestroPackage = list
            self.tblPackage.reloadData()
            if Global.shared.user?.mobileNumber != nil{
                self.getSingleRestCartApi(restroID: self.restroId ?? "")
            }
        }
    }
    
    private func addToCartRestroPackageApi(packageId:String, durationId:String) {
        let param:[String:Any] = ["packageId": packageId,
                                  "durationId": durationId
        ]
        WebService.sharedInstance.addToCartRestroPackage(dict: param) { add in
            self.addToCartRestPackage  = add
            self.getSingleRestCartApi(restroID: self.restroId ?? "")
            
        }
    }
    
    //MARK: Single Rest Cart
    private func getSingleRestCartApi(restroID:String) {
        WebService.sharedInstance.getSingleRestCart(restroId: restroID) { list in
            self.singleRestCart = list
            self.packageID = list?.packageId
            self.duration = list?.duration
            self.lblPrice.text = "KD " + String.getString(list?.amount)
            if list?.duration == nil{
                self.viewCartBottom.isHidden = true
                self.tbleViewBottom.constant = 30
            }else{
                self.viewCartBottom.isHidden = false
                self.tbleViewBottom.constant = 100
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1, execute: {
                self.tblPackage.reloadData()
            })
            
        }
    }
    
    private func getBanner(restaurantID:String) {
        WebService.sharedInstance.getBannerDetailPage(restaurantId: restaurantID) { list in
            self.arrBannerData = list
            let isBannerListEmpty = self.arrBannerData.isEmpty
         //   self.bannerCollectionHeight.constant = isBannerListEmpty ? 0 : 83
            self.tableViewVerticalSpace.constant = isBannerListEmpty ? -90 : 30
            self.bannerCollectionView.reloadData()
            self.pageControlConfigure()
        }
    }
}

extension FoodPackageDetailVC{
    func getBannerCollectionLayout() -> UICollectionViewLayout {
        return UICollectionViewCompositionalLayout { (sec, env) -> NSCollectionLayoutSection? in
            let item = NSCollectionLayoutItem(layoutSize: .init(widthDimension: .fractionalWidth(1.0), heightDimension: .fractionalHeight(1.0)))
            let group = NSCollectionLayoutGroup.horizontal(layoutSize: .init(widthDimension: .fractionalWidth(1.0), heightDimension: .fractionalHeight(1.0)), subitems: [item])
            let sec = NSCollectionLayoutSection(group: group)
            sec.orthogonalScrollingBehavior = .groupPagingCentered
            sec.visibleItemsInvalidationHandler = { visibleItems, scrollOffset, environment in
                let pageWidth = environment.container.contentSize.width
                let currentPage = Int((scrollOffset.x / pageWidth).rounded())
                if self.pageController.numberOfPages >= Int.getInt(currentPage % self.arrBannerData.count) {
                    self.pageController.currentPage = Int.getInt(currentPage % self.arrBannerData.count)
                    self.currentIndex = Int.getInt(currentPage)
                }
            }
            return sec
        }
    }
    
    //MARK: Page Controller
    func pageControlConfigure(){
        self.pageController.currentPage = 0
        pageController.numberOfPages = arrBannerData.count
    }
    
    @objc func slideToNextPage() {
        if counter == arrBannerData.count {
            counter = 0
            let index = IndexPath.init(item: counter, section: 0)
            self.bannerCollectionView.scrollToItem(at: index, at: .centeredHorizontally, animated: false)
            counter = 1
        } else {
            let index = IndexPath.init(item: counter, section: 0)
            self.bannerCollectionView.scrollToItem(at: index, at: .centeredHorizontally, animated: true)
            counter = counter + 1
        }
    }
}
extension FoodPackageDetailVC: SkeletonTableViewDelegate, SkeletonTableViewDataSource {
    func collectionSkeletonView(_ skeletonView: UITableView, cellIdentifierForRowAt indexPath: IndexPath) -> String {
        return "DeitPackageTableCell"
    }
}

// MARK: Skeleton View Functionality
extension FoodPackageDetailVC {
    private var skeletonableViews: [UIView] {
        return [
            tblPackage, viewCartBottom, lblName, lblRating ,lblAddressDistance,pageController,imgPackage,btnBack, imgstar, imgLocation,lblRatingCount,lblTitle, viewfav
        ]
    }
    private var skeletonableViewsWithCornerRadius: [(view: UIView, cornerRadius: CGFloat)] {
        return [
            (tblPackage, 8),(viewCartBottom, 4),(lblName, 4),(lblRating, 4),(lblAddressDistance, 4),(pageController, 4), (imgPackage, 4),(btnBack, 20), (lblRatingCount, 4), (imgstar, 4), (imgLocation, 4), (lblTitle, 4), (viewfav, 4)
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

