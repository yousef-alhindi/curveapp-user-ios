//
//  HomeVC.swift
//  CurveUserApp
//
//  Created by fluper on 23/04/24.
//

import UIKit
import SkeletonView

class HomeVC: UIViewController {
    
    @IBOutlet weak var baseTopView:UIView!
    @IBOutlet weak var baseScrollView:UIScrollView! {
        didSet {
            baseScrollView.delegate = self
        }
    }
    
    @IBOutlet weak var bannerCollectionView: UICollectionView! {
        didSet {
            bannerCollectionView.delegate = self
            bannerCollectionView.dataSource = self
            bannerCollectionView.collectionViewLayout = getBannerCollectionLayout()
        }
    }
    
    @IBOutlet weak var pageControlBanner: BannerPageControl!
    @IBOutlet weak var pastOrderCollectionView: UICollectionView!
    @IBOutlet weak var lblAddress:UILabel!
    @IBOutlet weak var imgLocation: UIImageView!
    @IBOutlet weak var imgLocationDropDown: UIImageView!
    @IBOutlet weak var lblPastOrder: UILabel!
    @IBOutlet weak var viewFoodPackage: UIView!
    @IBOutlet weak var viewGymMembership: UIView!
    @IBOutlet weak var viewFood: UIView!
    @IBOutlet weak var ViewGroceries: UIView!
    @IBOutlet weak var viewSuplements: UIView!
    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var ViewReferEarn: UIView!
    @IBOutlet weak var viewPoints: CustomView!
    @IBOutlet weak var viewBanner: UIView!
    @IBOutlet weak var lblNoDataFound: UILabel!
    
    var timer:Timer?
    var counter = 0
    var currentPage = 0
    var bannerList : [Banner] = []
    var arrGetPastData = ["ANS Nutrition", "Burger King", "Wendy's", "The Market"]
    var arrPastImage = ["ans_nutrition","burger_king", "wendy's","groceryPast"]
    var myOrderList:[GetOrderModel]?
    var userId = Global.shared.user?.Id
    
    override func viewDidLoad() {
        super.viewDidLoad()
        NotificationCenter.default.addObserver(self, selector: #selector(handleLocationUpdate(_:)), name: .locationDidUpdate, object: nil)
        if kSharedAppDelegate.latitude == 0 || kSharedAppDelegate.longitude == 0{
            kSharedAppDelegate.latitude = LocationManager.sharedInstance.location?.latitude ?? 0.0
            kSharedAppDelegate.longitude = LocationManager.sharedInstance.location?.longitude ?? 0.0
        }
       
        bannerCollectionView.showsHorizontalScrollIndicator = false
        pageControlBanner.activeSize = CGSize(width: 15, height: 10)
        pageControlBanner.inactiveSize = CGSize(width: 10, height: 10)
        pageControlBanner.activeColor = UIColor(hexString: "#33BD8C")
        pageControlBanner.inactiveColor = UIColor(hexString: "#F6F6F6")
        pageControlBanner.isUserInteractionEnabled = false
        pastOrderCollectionView.showsHorizontalScrollIndicator = false
        DispatchQueue.main.async{
            self.skeletonStartView()
        }
        lblAddress.text = "Fetching location..."
        LocationManager.sharedInstance.startUpdatingLocation()
        self.getOrderListApi(UserID: userId ?? "", filterBy: "all")
    }
    
    override func viewDidLayoutSubviews() {
        baseScrollView.layoutSubviews()
        viewBanner.layoutSubviews()
    }
    
    //MARK: Access Location
    @objc func handleLocationUpdate(_ notification: Notification) {
        kSharedAppDelegate.latitude = LocationManager.sharedInstance.location?.latitude ?? 0.0
        kSharedAppDelegate.longitude = LocationManager.sharedInstance.location?.longitude ?? 0.0
        lblAddress.text = kSharedAppDelegate.getLocation == "" ? LocationManager.sharedInstance.currentLocation : kSharedAppDelegate.getLocation
        kSharedAppDelegate.userLatLong = [LocationManager.sharedInstance.location?.latitude ?? 0.0, LocationManager.sharedInstance.location?.longitude ?? 0.0]
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self, name: .locationDidUpdate, object: nil)
    }
    
    override func viewWillAppear(_ animated: Bool) {
//        lblAddress.text = kSharedAppDelegate.getLocation == "" ? LocationManager.sharedInstance.currentLocation : kSharedAppDelegate.getLocation
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.getBanner()
        }
    }
    
    //MARK: Skeleton View functionality
    func skeletonStartView(){
        let skeletonableViews: [UIView] = [
            pastOrderCollectionView,
            lblPastOrder,
            lblTitle,
            viewFoodPackage,
            viewGymMembership,
            viewFood,
            ViewGroceries,
            viewSuplements,
            ViewReferEarn,
            viewPoints,
            viewBanner
        ]
        skeletonableViews.forEach { view in
            applySkeleton(to: view, cornerRadius: 4)
        }
    }
    
    func skeletonStopView(){
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            let viewsToHideSkeleton: [UIView?] = [
                self.pastOrderCollectionView,
                self.lblPastOrder,
                self.lblTitle,
                self.ViewReferEarn,
                self.viewFoodPackage,
                self.viewGymMembership,
                self.viewFood,
                self.ViewGroceries,
                self.viewSuplements,
                self.viewPoints,
                self.viewBanner
            ]
            self.stopAndHideSkeleton(for: viewsToHideSkeleton.compactMap { $0 })
            self.pastOrderCollectionView.reloadData()
        }
    }
    
    private func applySkeleton(to view: UIView, cornerRadius: CGFloat) {
        view.isSkeletonable = true
        view.layer.cornerRadius = cornerRadius
        view.layer.masksToBounds = true
        
        view.showAnimatedGradientSkeleton(
            usingGradient: SkeletonGradient(baseColor: UIColor(hexString: "#F7F7F7")),
            animation: nil,
            transition: .crossDissolve(0.25)
        )
    }
    
    func stopAndHideSkeleton(for views: [UIView?]) {
        for view in views {
            view?.stopSkeletonAnimation()
            view?.hideSkeleton(reloadDataAfter: true, transition: .crossDissolve(0.25))
        }
    }

    //MARK: button Actions
    @IBAction func btnTapFoodOrder(_ sender: UIButton) {
        let vc = AllSevicesVC.instantiate(fromAppStoryboard: .Home)
        vc.serviceScreenType = 0
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapGroceries(_ sender: UIButton) {

    }
    
    @IBAction func btnTapSupplements(_ sender: UIButton) {
        let vc = AllSevicesVC.instantiate(fromAppStoryboard: .Home)
        vc.serviceScreenType = 3
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapFoodPackage(_ sender: UIButton) {
        let vc = AllSevicesVC.instantiate(fromAppStoryboard: .Home)
        vc.serviceScreenType = 1
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapGymMembership(_ sender: UIButton) {
        let vc = AllSevicesVC.instantiate(fromAppStoryboard: .Home)
        vc.serviceScreenType = 4
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnLocation(_ sender: UIButton) {
        let vc = SearchLocationVC.instantiate(fromAppStoryboard: .Home)
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

//MARK: collectionView Extension
extension HomeVC: UICollectionViewDelegate, UICollectionViewDataSource, UIScrollViewDelegate, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        switch collectionView {
        case bannerCollectionView:
            return self.bannerList.count > 1 ? Int.max : self.bannerList.count
        case pastOrderCollectionView:
            return self.myOrderList?.count ?? 0
        default:
            break
        }
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        switch collectionView {
        case bannerCollectionView:
            if let cell = cell as? BannerCollectionCell {
              //  let obj = bannerList[indexPath.row % self.bannerList.count]
            }
        default:
            return
        }
    }
    
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        switch collectionView {
        case bannerCollectionView:
            let obj = bannerList[indexPath.row % self.bannerList.count]
            
            let cell = bannerCollectionView.dequeueReusableCell(withReuseIdentifier: "BannerCollectionCell", for: indexPath) as! BannerCollectionCell
            cell.imgBanner.sd_setImage(with: URL(string: String.getString(obj.image)), placeholderImage: UIImage(named: ""), options: .highPriority, completed: nil)
            cell.lblDescription.text = obj.name
            
            cell.orderNowCallBack = {
                let vc = AllRestaurantsVC.instantiate(fromAppStoryboard: .Home)
                vc.offerId = obj.offerRef?._id
                vc.screenType = 2
                self.navigationController?.pushViewController(vc, animated: true)
            }
            
            if obj.offerRef?.percentDiscountValue != 0{
                if let discountValue = obj.offerRef?.percentDiscountValue {
                    cell.lblDiscount.text = "GET \(discountValue)% OFF"
                }
            }else if obj.offerRef?.flatDiscountValue != 0{
                if let discountValue = obj.offerRef?.flatDiscountValue {
                    cell.lblDiscount.text = "GET \(discountValue) FLAT OFF"
                }
            }else if obj.offerRef?.bogoValues?.buy != 0 && obj.offerRef?.bogoValues?.get != 0{
                cell.lblDiscount.text = "BUY \(String.getString(obj.offerRef?.bogoValues?.buy)) GET \(String.getString(obj.offerRef?.bogoValues?.get)) OFF"
            }
            
//            if let percent = obj.offerRef?.percentDiscountValue, percent != 0 {
//                cell.lblDiscount.text = String(format: NSLocalizedString("GET_DISCOUNT", comment: ""), "\(percent)")
//            } else if let flat = obj.offerRef?.flatDiscountValue, flat != 0 {
//                cell.lblDiscount.text = String(format: NSLocalizedString("FLAT_DISCOUNT", comment: ""), "\(flat)")
//            } else if let buy = obj.offerRef?.bogoValues?.buy, let get = obj.offerRef?.bogoValues?.get, buy != 0, get != 0 {
//                cell.lblDiscount.text = String(format: NSLocalizedString("BOGO_DISCOUNT", comment: ""), "\(buy)", "\(get)")
//            }

            
//            if obj.offerRef?.percentDiscountValue != 0, let discountValue = obj.offerRef?.percentDiscountValue {
//                let format = NSLocalizedString("GET %@%% OFF".localiz(), comment: "Percentage discount label")
//                cell.lblDiscount.text = String.localizedStringWithFormat(format, discountValue)
//            
//            } else if obj.offerRef?.flatDiscountValue != 0, let discountValue = obj.offerRef?.flatDiscountValue {
//                let format = NSLocalizedString("GET %@ FLAT OFF".localiz(), comment: "Flat discount label")
//                cell.lblDiscount.text = String.localizedStringWithFormat(format, discountValue)//String(format: format, discountValue)
//            } else if let buy = obj.offerRef?.bogoValues?.buy, let get = obj.offerRef?.bogoValues?.get,
//                     buy != 0, get != 0 {
//                let format = NSLocalizedString("BUY %@ GET %@ OFF".localiz(), comment: "BOGO offer label")
//                 cell.lblDiscount.text = String.localizedStringWithFormat(format, buy, get)//String(format: format, buy, get)
//             }
            return cell
        case pastOrderCollectionView:
            let cell = pastOrderCollectionView.dequeueReusableCell(withReuseIdentifier: "PastOrdersCollectionCell", for: indexPath) as! PastOrdersCollectionCell
//            cell.lblRestaurantNameL.text = self.arrGetPastData[indexPath.row].localiz()
//            cell.pastOrderImg.image = UIImage(named: self.arrPastImage[indexPath.row])
            if let order = myOrderList?[indexPath.row] {
                
                // Restaurant Name
                cell.lblRestaurantNameL.text = order.restaurant?.resName
                
                // Restaurant Image
//                if let imgURL = order.restaurant. restaurantImage, let url = URL(string: imgURL) {
//                    cell.pastOrderImg.sd_setImage(with: url,
//                                                  placeholderImage: UIImage(named: "placeholder"))
//                } else {
                    cell.pastOrderImg.image = UIImage(named: "wendy's")
//                }
            }
            return cell
        default:
            break
        }
        return UICollectionViewCell()
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView == pastOrderCollectionView {
            let obj = myOrderList?[indexPath.row]
            let vc = OrderDetailVC.instantiate(fromAppStoryboard: .Checkout)
            vc.delegate = .orderScheduled
            vc.orderId = obj?._id ?? ""
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
//    func getBannerCollectionLayout() -> UICollectionViewLayout {
//        return UICollectionViewCompositionalLayout { (sec, env) -> NSCollectionLayoutSection? in
//            let item = NSCollectionLayoutItem(layoutSize: .init(widthDimension: .fractionalWidth(1.0), heightDimension: .fractionalHeight(1.0)))
//            let group = NSCollectionLayoutGroup.horizontal(layoutSize: .init(widthDimension: .fractionalWidth(1.0), heightDimension: .fractionalHeight(1.0)), subitems: [item])
//            
//            let sec = NSCollectionLayoutSection(group: group)
//            sec.orthogonalScrollingBehavior = .groupPagingCentered
//            sec.visibleItemsInvalidationHandler = { (visibleItems, scrollOffset, environment) in
//                let pageWidth = environment.container.contentSize.width
//                let currentPage = Int((scrollOffset.x / pageWidth).rounded())
//                if self.bannerList.count > 0{
//                    self.pageControlBanner.isHidden = false
//                    if self.pageControlBanner.numberOfPages >= Int.getInt(currentPage % self.bannerList.count) {
//                        self.pageControlBanner.currentPage = Int.getInt(currentPage % self.bannerList.count)
//                        self.counter = Int.getInt(currentPage)
//                        
//                        let obj = self.bannerList[currentPage % self.bannerList.count]
//                        self.lblAddress.textColor = UIColor(hexString: String.getString(obj.colorCode)).bestTextColor()
//                        self.imgLocation.image = UIImage(named: "location_ic")
//                        self.imgLocationDropDown.image = UIImage(named: "white_dropdown")
//                        } else {
//                        self.lblAddress.textColor = .white.bestTextColor()
//                        self.imgLocation.image = UIImage(named: "location_ic")
//                        self.imgLocationDropDown.image = UIImage(named: "white_dropdown")
//                    }
//                }
//            }
//            return sec
//        }
//    }
    func getBannerCollectionLayout() -> UICollectionViewLayout {
        return UICollectionViewCompositionalLayout { (sec, env) -> NSCollectionLayoutSection? in
            let item = NSCollectionLayoutItem(layoutSize: .init(widthDimension: .fractionalWidth(1.0), heightDimension: .fractionalHeight(1.0)))
            let group = NSCollectionLayoutGroup.horizontal(layoutSize: .init(widthDimension: .fractionalWidth(1.0), heightDimension: .fractionalHeight(1.0)), subitems: [item])
            
            let sec = NSCollectionLayoutSection(group: group)
            sec.orthogonalScrollingBehavior = .groupPagingCentered
            sec.visibleItemsInvalidationHandler = { (visibleItems, scrollOffset, environment) in
                
                let pageWidth = environment.container.contentSize.width
                let currentPage = Int((scrollOffset.x / pageWidth).rounded())
                self.pageControlBanner.isHidden = false
                self.baseTopView.backgroundColor = .clear
                if self.pageControlBanner.numberOfPages >= Int.getInt(currentPage % self.bannerList.count) {
                    self.pageControlBanner.currentPage = Int.getInt(currentPage % self.bannerList.count)
                    self.counter = Int.getInt(currentPage)
                    let obj = self.bannerList[currentPage % self.bannerList.count]
                    self.lblAddress.textColor = UIColor(hexString: String.getString(obj.colorCode)).bestTextColor()
                    self.imgLocation.image = UIImage(named: "location_ic")
                    self.imgLocationDropDown.image = UIImage(named: "white_dropdown")
                    
                } else {
                    self.lblAddress.textColor = .white.bestTextColor()
                    self.imgLocation.image = UIImage(named: "location_ic")
                    self.imgLocationDropDown.image = UIImage(named: "white_dropdown")
                }
            }
            return sec
        }
    }
    
//    func calculateScrollPercentage(for indexPath: Int, offset:CGPoint, in collectionView: UICollectionView) -> CGFloat? {
//        guard let cell = collectionView.cellForItem(at: IndexPath(row: indexPath, section: 0)) else { return nil }
//        let cellFrame = collectionView.convert(cell.frame, to: collectionView.superview)
//        let visibleRect = CGRect(origin: offset, size: collectionView.bounds.size)
//        
//        if visibleRect.intersects(cellFrame) {
//            let visibleWidth = visibleRect.width
//            let cellVisibleRect = visibleRect.intersection(cellFrame)
//            let cellVisibleWidth = cellVisibleRect.width
//            let scrollPercentage = cellVisibleWidth / visibleWidth
//            return scrollPercentage
//        }
//        return nil
//    }
    
//    func scrollViewDidScroll(_ scrollView: UIScrollView) {
//        let view1FrameInScrollView = bannerCollectionView.convert(bannerCollectionView.bounds, to: baseScrollView)
//        let view2FrameInScrollView = baseTopView.convert(baseTopView.bounds, to: baseScrollView)
//    
//        if view1FrameInScrollView.maxY > view2FrameInScrollView.maxY {
////            if view2FrameInScrollView.maxY > 150{
////                self.baseTopView.backgroundColor = bannerList.count > pageControlBanner.currentPage ? UIColor(hexString: String.getString(bannerList[pageControlBanner.currentPage].colorCode)) : .clear
////            }else{
////                self.baseTopView.backgroundColor = .clear
////            }
//            self.baseTopView.backgroundColor = .clear
//            if self.timer == nil {
//                if bannerList.count > 1{
//                    validateTimer()
//                }
//                self.bannerCollectionView.reloadData()
//            }
//        } else {
//            self.baseTopView.backgroundColor = .white
//            self.imgLocation.image = UIImage(named: "gym_map_view_map_pin")
//            self.imgLocationDropDown.image = UIImage(named: "dropdown")
//            self.lblAddress.textColor = .white.bestTextColor()
//            self.timer?.invalidate()
//            self.timer = nil
//        }
//    }
   
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        
        let view1FrameInScrollView = bannerCollectionView.convert(bannerCollectionView.bounds, to: baseScrollView)
        let view2FrameInScrollView = baseTopView.convert(baseTopView.bounds, to: baseScrollView)
        
        if view1FrameInScrollView.maxY > view2FrameInScrollView.maxY {
            if self.bannerList.count > 0 {
                let obj = self.bannerList[counter % self.bannerList.count]
                if let code = obj.colorCode {
                    self.baseTopView.backgroundColor = UIColor(hexString: code)
                }
            }
            if self.timer == nil {
                self.validateTimer()
                self.bannerCollectionView.reloadData()
            }
        } else {
            self.baseTopView.backgroundColor = .white
            self.imgLocation.image = UIImage(named: "gym_map_view_map_pin")
            self.imgLocationDropDown.image = UIImage(named: "dropdown")
            self.lblAddress.textColor = .white.bestTextColor()
            self.timer?.invalidate()
            self.timer = nil
        }
    }
    
    func doesView(_ view1: UIView, intersectWithView view2: UIView, in scrollView: UIScrollView) -> Bool {
        let view1FrameInScrollView = view1.convert(view1.bounds, to: scrollView)
        let view2FrameInScrollView = view2.convert(view2.bounds, to: scrollView)
        
        let view1YRange = view1FrameInScrollView.minY..<view1FrameInScrollView.maxY
        let view2YRange = view2FrameInScrollView.minY..<view2FrameInScrollView.maxY
        
        return view1YRange.overlaps(view2YRange)
    }
}

//MARK: - Banner View
extension HomeVC {
    func pageControlConfigure(){
        pageControlBanner.currentPage = 0
        pageControlBanner.numberOfPages = bannerList.count
        if bannerList.count > 1{
            validateTimer()
        }
    }
    
    @objc func slideToNextPage() {
        guard !bannerList.isEmpty else { return }
        let nextItem = counter % bannerList.count
        let index = IndexPath(item: bannerList.count > 1 ? counter : nextItem, section: 0)
        self.bannerCollectionView.scrollToItem(at: index, at: .centeredHorizontally, animated: true)
        counter += 1
    }

    func validateTimer() {
        self.timer?.invalidate()
        DispatchQueue.main.async {
            self.timer = Timer.scheduledTimer(timeInterval: 3.0, target: self, selector: #selector(self.slideToNextPage), userInfo: nil, repeats: true)
            RunLoop.current.add(self.timer!, forMode: .default)
        }
    }
}

extension HomeVC {
    private func getBanner() {
        WebService.sharedInstance.getBanner { list in
            self.bannerList = list
            if self.bannerList.count > 5 {
                self.bannerList.removeLast(self.bannerList.count - 5)
            }
            DispatchQueue.main.async {
                if self.bannerList.count > 1 {
                    self.pageControlConfigure()
                }
            }
            
            self.bannerCollectionView.reloadData()
            self.bannerCollectionView.collectionViewLayout.invalidateLayout()
            self.skeletonStopView()
            if self.bannerList.count > 0 {
                self.counter = self.bannerList.count * 10
                self.slideToNextPage()
            }
        }
    }
    
    private func getOrderListApi(UserID:String, filterBy:String) {
        WebService.sharedInstance.getOrderList(UserId: UserID, filterBy: filterBy){ list in
            self.myOrderList = list
            self.lblNoDataFound.isHidden = self.myOrderList?.count ?? 0 > 0
            self.pastOrderCollectionView.reloadData()
        }
    }
}

extension UIView {
    func isVisible(in scrollView: UIScrollView) -> Bool {
        guard let superview = self.superview else { return false }
        let viewFrame = superview.convert(self.frame, to: scrollView.superview)
        return scrollView.frame.intersects(viewFrame)
    }
}

extension UIColor {
    func luminance() -> CGFloat {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        self.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return 0.2126 * red + 0.7152 * green + 0.0722 * blue
    }
    
    func bestTextColor() -> UIColor {
        let luminance = self.luminance()
        return luminance < 0.5 ? UIColor.white : UIColor.black
    }
}

extension HomeVC: SkeletonCollectionViewDelegate, SkeletonCollectionViewDataSource{
    func collectionSkeletonView(_ skeletonView: UICollectionView, cellIdentifierForItemAt indexPath: IndexPath) -> SkeletonView.ReusableCellIdentifier {
        return "PastOrdersCollectionCell"
    }
}
