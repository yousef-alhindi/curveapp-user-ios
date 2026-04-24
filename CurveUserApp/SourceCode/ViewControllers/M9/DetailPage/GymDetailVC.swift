//
//  GymDetailVC.swift
//  CurveUserApp
//
//  Created by Shweta Singh on 17/05/25.
//

import UIKit

class GymDetailVC: UIViewController {
    
    @IBOutlet weak var imgGym: UIImageView!
    @IBOutlet weak var bannerCollectionView: UICollectionView!{
        didSet{
            bannerCollectionView.collectionViewLayout = getBannerCollectionLayout()
        }
    }
    @IBOutlet weak var tblGymPackage: TableViewDynamicHeight!
    @IBOutlet weak var pageController: UIPageControl!
    @IBOutlet weak var baseScrollView: UIScrollView!
    @IBOutlet weak var baseTopView: UIView!
    @IBOutlet weak var btnBack: UIButton!
    @IBOutlet weak var viewShare: UIView!
    @IBOutlet weak var viewTopSearch: UIView!
    @IBOutlet weak var lblGymName: UILabel!
    @IBOutlet weak var lblAddressDistance: UILabel!
    @IBOutlet weak var lblRating: UILabel!
    @IBOutlet weak var lblRatingCount: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var lblGymType: UILabel!
    @IBOutlet weak var viewCart: CustomView!
    @IBOutlet weak var bannerCollectionHeight: NSLayoutConstraint!
    @IBOutlet weak var packageVerticalSpace: NSLayoutConstraint!
    
    var arrBannerData: [GymPackagePromoCodeModel] = []
    var counter = 0
    var currentIndex = 0
    var gymId:String?
    var gymDetail:gymDataModel?
    var addToCartGymPackage:GymPackageAddToCartModel?
    var gymCartId:String?
    var durationId:String?
    var packageDuration:Int?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        baseScrollView.delegate = self
        self.baseTopView.backgroundColor = .clear
        self.viewCart.isHidden = true
        setUpTableView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.getGymDetailApi(gymID: gymId ?? "", longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude)
       // self.getGymDetailApi(gymID: gymId ?? "", longitude:  77.1830131, latitude: 28.6774022)
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let view1FrameInScrollView = imgGym.convert(imgGym.bounds, to: baseScrollView)
        let view2FrameInScrollView = baseTopView.convert(baseTopView.bounds, to: baseScrollView)
        if view1FrameInScrollView.maxY < view2FrameInScrollView.maxY {
            self.baseTopView.backgroundColor = UIColor(hexString: "#F7F7F7")
            self.btnBack.backgroundColor = .clear
            self.viewShare.backgroundColor = .clear
            self.viewTopSearch.backgroundColor = .clear
        }else{
            self.baseTopView.backgroundColor = .clear
            self.btnBack.backgroundColor = UIColor(hexString: "0B0B0B").withAlphaComponent(0.1)
            self.viewShare.backgroundColor = UIColor(hexString: "0B0B0B").withAlphaComponent(0.1)
            self.viewTopSearch.backgroundColor = UIColor(hexString: "0B0B0B").withAlphaComponent(0.1)
        }
    }
    
    func setUpData(){
        let distance = gymDetail?.distance ?? 0
        let distanceInKm = distance / 1000 // Convert to KM
        let formattedDistance = String(format: "%.2f", distanceInKm)
        self.lblGymName.text = gymDetail?.name
        self.imgGym.sd_setImage(with: URL(string: gymDetail?.addressDetails?.gymLogo ?? ""), placeholderImage: nil)
        self.lblAddressDistance.text = (gymDetail?.addressDetails?.address ?? "") + " | " + String.getString(formattedDistance) + " kms"
        self.lblGymType.text = gymDetail?.gymType
    }
    
    //MARK: setUp tableView
    func setUpTableView(){
        self.tblGymPackage.showsVerticalScrollIndicator = false
        tblGymPackage.register(UINib(nibName: GymPackageTableCell.identifier, bundle: nil), forCellReuseIdentifier: GymPackageTableCell.identifier)
    }

    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapViewCart(_ sender: UIButton) {
        let vc = GymCartVC.instantiate(fromAppStoryboard: .GymPackage)
        vc.cartId = addToCartGymPackage?._id
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
}
//MARK: table View Extension
extension GymDetailVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return gymDetail?.packages?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let obj = gymDetail?.packages?[indexPath.row]
        let cell = tblGymPackage.dequeueReusableCell(withIdentifier: "GymPackageTableCell", for: indexPath) as! GymPackageTableCell
        cell.durations = obj?.durations ?? []
        cell.durationId = durationId
        cell.packageDuration = packageDuration
        cell.imgGymPackage.sd_setImage(with: URL(string: obj?.image ?? ""), placeholderImage: nil)
        cell.lblPackageName.text = obj?.name
        cell.lblDescription.text = obj?.description
        cell.lblPrice.text = "KD " + String.getString(addToCartGymPackage?._id == nil ? obj?.durations?.first?.price ?? 0 : addToCartGymPackage?.amount)
        let attributedText = NSMutableAttributedString(
            string: "T & C    ",
            attributes: [.font: UIFont(name: "Montserrat-SemiBold", size: 11) ?? .systemFont(ofSize: 11, weight: .semibold), .foregroundColor: UIColor.black]
        )
        attributedText.append(NSAttributedString(
            string: obj?.termAndCond ?? "",
            attributes: [.font: UIFont(name: "Montserrat-Regular", size: 12) ?? ""]
        ))
        cell.lblTermCondition.attributedText = attributedText
        cell.durationCollectionView.reloadData()
        
        cell.addGymPackageCallBack = { packageDuration, price in
            if Global.shared.user?.mobileNumber != nil{
                self.addToCartGymPackageApi(GymId: obj?.gymId ?? "", packageId: obj?._id ?? "", duration:packageDuration ?? 0)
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
                                self.getViewCartGymPackageApi(gymID: self.gymId ?? "")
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
                                        self.getViewCartGymPackageApi(gymID: self.gymId ?? "")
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
}

//MARK: CollectionView Extension
extension GymDetailVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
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
        
//        if obj.percentDiscountValue != 0, let discountValue = obj.percentDiscountValue {
//            let format = NSLocalizedString("GET %@%% OFF".localiz(), comment: "Percentage discount label")
//            cell.lblDiscountPercentage.text = String(format: format, discountValue)
//        } else if obj.flatDiscountValue != 0, let discountValue = obj.flatDiscountValue {
//            let format = NSLocalizedString("GET %@ FLAT OFF".localiz(), comment: "Flat discount label")
//            cell.lblDiscountPercentage.text = String(format: format, discountValue)
//        } else if let buy = obj.bogoValues?.buy, let get = obj.bogoValues?.get,
//                 buy != 0, get != 0 {
//            let format = NSLocalizedString("BUY %@ GET %@ OFF".localiz(), comment: "BOGO offer label")
//             cell.lblDiscountPercentage.text = String(format: format, buy, get)
//         }
        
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

extension GymDetailVC{
    private func getGymDetailApi(gymID:String, longitude:Double, latitude:Double) {
        WebService.sharedInstance.getGymDetail(gymId: gymID, lat: latitude, long: longitude) { list in
            self.gymDetail = list
            self.setUpData()
            self.tblGymPackage.reloadData()
            self.getGymPackageOfferListApi(gymID: self.gymId ?? "", search: "")
            if Global.shared.user?.mobileNumber != nil{
                self.getViewCartGymPackageApi(gymID: self.gymId ?? "")
            }
        }
    }
    private func addToCartGymPackageApi(GymId:String, packageId:String, duration:Int) {
        let param:[String:Any] = ["gymId": GymId,
                                  "packageId": packageId,
                                  "duration":duration]
        WebService.sharedInstance.addToCartGymPackage(dict: param) { add in
            self.addToCartGymPackage  = add
            if Global.shared.user?.mobileNumber != nil{
                self.getViewCartGymPackageApi(gymID: add.gymId ?? "")
            }
        }
    }
    private func getViewCartGymPackageApi(gymID: String) {
        WebService.sharedInstance.getViewCartGymPackage(gymId: gymID) { list in
            self.addToCartGymPackage = list
            self.packageDuration = list.duration
            if let durations = list.packageId?.durations {
                for duration in durations {
                    if duration.duration == self.packageDuration {
                        self.durationId = duration._id
                    }
                }
            }
            
            self.viewCart.isHidden = self.addToCartGymPackage?._id == nil
            self.lblPrice.text = (self.addToCartGymPackage?._id == nil) ? "" : "KD \(String.getString(list.amount))"
            self.tblGymPackage.reloadData()
        }
    }
    
    private func getGymPackageOfferListApi(gymID:String, search:String) {
        WebService.sharedInstance.getGymPackagePromoCode(gymID: gymID, search: search) { list in
            self.arrBannerData = list
            let isBannerListEmpty = self.arrBannerData.isEmpty
            self.pageController.isHidden = isBannerListEmpty ? true : false
            self.bannerCollectionHeight.constant = isBannerListEmpty ? 0 : 83
            self.packageVerticalSpace.constant = isBannerListEmpty ? -20 : 10
            self.bannerCollectionView.reloadData()
            self.pageControlConfigure()
        }
    }
}

extension GymDetailVC{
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
