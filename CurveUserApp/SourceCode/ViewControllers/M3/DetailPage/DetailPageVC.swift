//
//  DetailPageVC.swift
//  CurveUserApp
//
//  Created by fluper on 15/05/24.
//

import UIKit
import Device
import SkeletonView

class DetailPageVC: UIViewController, UITextFieldDelegate {
    
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var restaurantImageCollectionView: UICollectionView!
    @IBOutlet weak var lblRestaurantName: UILabel!
    @IBOutlet var btnDeliveryTakeaway: [UIButton]!
    @IBOutlet weak var bannerCollectionView: UICollectionView!
    @IBOutlet weak var pageController: UIPageControl!
    @IBOutlet weak var recommendedCollectionView: UICollectionView!
    @IBOutlet weak var lblLocation: UILabel!
    @IBOutlet weak var dishTableView: UITableView!
    @IBOutlet weak var viewBackGround: UIView!
    @IBOutlet weak var viewTable: UIView!
    @IBOutlet weak var menuListTableView: UITableView!
    @IBOutlet weak var viewDiscount: UIView!
    @IBOutlet weak var bannerCollectionHeight: NSLayoutConstraint!
    @IBOutlet weak var recommendedVerticalSpacing: NSLayoutConstraint!
    @IBOutlet weak var viewCartDetail: CustomView!
    @IBOutlet weak var lblQuantity: UILabel!
    @IBOutlet weak var deliveryTypeStackView: UIStackView!
    @IBOutlet weak var viewSearch: UIView!
    @IBOutlet weak var txtSearch: UITextField!
    @IBOutlet weak var btnCancel: UIButton!
    @IBOutlet weak var tableViewHeight: NSLayoutConstraint!
    @IBOutlet weak var btnVeg: UIButton!
    @IBOutlet weak var btnNonveg: UIButton!
    @IBOutlet weak var lblDeliveryTime: UILabel!
    @IBOutlet weak var lblDeliveryFee: UILabel!
    @IBOutlet weak var lblFreeDelivery: UILabel!
    @IBOutlet weak var imageVeg: UIImageView!
    @IBOutlet weak var imageNonVeg: UIImageView!
    @IBOutlet weak var viewDevider: UIView!
    @IBOutlet weak var baseTopView: UIView!
    @IBOutlet weak var baseScrollView: UIScrollView!
    @IBOutlet weak var viewBackButton: CustomView!
    @IBOutlet weak var viewShare: CustomView!
    @IBOutlet weak var viewTopSearch: CustomView!
    @IBOutlet weak var viewDelivertTakeaway: CustomView!
    @IBOutlet weak var viewDeliveryDetail: CustomView!
    @IBOutlet weak var btnAddress: UIButton!
    @IBOutlet weak var lblRecommended: UILabel!
    @IBOutlet weak var btnMenu: UIButton!
    @IBOutlet weak var viewVeg: CustomView!
    @IBOutlet weak var viewNonVeg: CustomView!
    @IBOutlet weak var lblRating: UILabel!
    @IBOutlet weak var lblRatingCount: UILabel!
    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var imgStar: UIImageView!
    @IBOutlet weak var imgDeliveryCharge: UIImageView!
    @IBOutlet weak var imgLocation: UIImageView!
    @IBOutlet weak var btnShare: UIButton!
    @IBOutlet weak var btnSearch: UIButton!
    @IBOutlet weak var viewCartBg: CustomView!
    
    
    var detailPage : DetailPageModel?
    var suggestedItem : [suggestedItemsModel]?
    var cartList : GetCartRestaurantModel?
    var restroID:String?
    var distanceInKm: Double?
    var arrBannerData: [BannerOfferData] = []
    var dishmenuList: [MenuListDataModel] = []
    var menuCountData: [menuCountListModel] = []
    var addToCart: addToCartDataModel?
    var selectedIndex = -1
    var searchTimer: Timer?
    var currentIndex = 0
    var selectedVegItem = false
    var selectedNonVegItem = false
    var itemType = 3
    var timer = Timer()
    var counter = 0
    var selectedDishQuantity:Int?
    var totalItems:Int?
    var customIzationArray:[String]?
    var instruction = ""
    var menuItemId = ""
    var itemListArr:[Item] = []
    var deliveryType = 1
    let refreshControl = UIRefreshControl()
    var currentDay:String?
    var colorCode:String?

    override func viewDidLoad() {
        super.viewDidLoad()
        baseScrollView.delegate = self
        bannerCollectionView.collectionViewLayout = getBannerCollectionLayout()
        setupSearchTextField()
        setupRefreshControl()
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE" // Full name of the day (e.g., Monday, Tuesday)
        currentDay = dateFormatter.string(from: Date())
        let login = UserDefaults.standard.string(forKey: "isLogin")
        if login == "Yes" || Global.shared.user?.mobileNumber != nil{
            self.viewCartDetail.isHidden = true
        }else{
            self.viewCartDetail.isHidden = true
        }
        self.baseTopView.backgroundColor = .clear
        DispatchQueue.main.async{
            self.skeletonStartView()
        }
        self.setUpUI()
        print("colorCode: \(colorCode ?? "")")
        setColor()
        
//        btnDeliveryTakeaway[0].backgroundColor = UIColor(hexString: colorCode ?? "")
//        btnDeliveryTakeaway[1].backgroundColor = UIColor(hexString: colorCode ?? "")
        
//        deliveryTypeStackView.backgroundColor = UIColor(hexString: colorCode ?? "")
//        viewDelivertTakeaway.backgroundColor = UIColor(hexString: colorCode ?? "")

    }
    
    func setColor() {
        imgStar.image = UIImage(named: "rating_star")?.tinted(with: colorCode ?? "")
        imgDeliveryCharge.image = UIImage(named: "delivery_charge")?.tinted(with: colorCode ?? "")
        imgLocation.image = UIImage(named: "location_search_pin")?.tinted(with: colorCode ?? "")
        btnCancel.tintImage(with: colorCode ?? "")
        viewDiscount.setBackgroundColor(hex: colorCode ?? "", alpha: 0.5)
        btnShare.tintImage(with: colorCode ?? "")
        btnSearch.tintImage(with: colorCode ?? "")
        lblRating.setTextColor(hex: colorCode ?? "")
        viewCartBg.backgroundColor = UIColor(hexString: colorCode ?? "")
        btnMenu.tintImage(with: colorCode ?? "")
    }
    
    override func viewDidLayoutSubviews() {
        baseScrollView.layoutSubviews()
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let view1FrameInScrollView = restaurantImageCollectionView.convert(restaurantImageCollectionView.bounds, to: baseScrollView)
        let view2FrameInScrollView = baseTopView.convert(baseTopView.bounds, to: baseScrollView)
        if view1FrameInScrollView.maxY < view2FrameInScrollView.maxY {
            self.baseTopView.backgroundColor = .white
            self.viewBackButton.backgroundColor = .clear
            self.viewShare.backgroundColor = .clear
            self.viewTopSearch.backgroundColor = .clear
        }else{
            self.baseTopView.backgroundColor = .clear
            self.viewBackButton.backgroundColor = UIColor(hexString: "0B0B0B").withAlphaComponent(0.1)
            self.viewShare.backgroundColor = UIColor(hexString: "0B0B0B").withAlphaComponent(0.1)
            self.viewTopSearch.backgroundColor = UIColor(hexString: "0B0B0B").withAlphaComponent(0.1)
            
        }
    }
    
    private func setupRefreshControl() {
        refreshControl.addTarget(self, action: #selector(refreshData), for: .valueChanged)
        scrollView.refreshControl = refreshControl
    }
    
    @objc private func refreshData() {
        self.getRestroDetailPage(restaurantID: self.restroID ?? "", lat: kSharedAppDelegate.latitude, long: kSharedAppDelegate.longitude)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.getRestroDetailPage(restaurantID: self.restroID ?? "", lat: kSharedAppDelegate.latitude, long: kSharedAppDelegate.longitude)
    }
    
    func setUpUI(){
        self.reloadXib()
        self.viewBackGround.isHidden = true
        self.menuListTableView.layer.cornerRadius = 9
        self.menuListTableView.showsVerticalScrollIndicator = false
        self.deliveryTypeStackView.layer.cornerRadius = 10.5
        self.setUpTableView()
    }
    
    func setUpData(){
        self.lblRestaurantName.text = detailPage?.resName
        self.lblLocation.text = String.getString(detailPage?.distance) + " kms"
        self.lblDeliveryTime.text = detailPage?.deliveryEstimatedTime
        self.lblDeliveryFee.text = "KD " + String.getString(detailPage?.deliveryAmount) + " Delivery Fee".localiz()
        self.lblFreeDelivery.text = "Get Free Delivery Order above KD " + String.getString(detailPage?.freeDeliveryAmount)
        if detailPage?.isDelivery == false{
            btnDeliveryTakeaway[0].isUserInteractionEnabled = false
            btnDeliveryTakeaway[0].backgroundColor = UIColor(hexString: colorCode ?? "")
        }else if detailPage?.isPickUp == false{
            btnDeliveryTakeaway[1].isUserInteractionEnabled = false
            btnDeliveryTakeaway[1].backgroundColor = UIColor(hexString: colorCode ?? "")
        }
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.viewBackGround.isHidden = true
    }
    
    //MARK: serch Function
    private func setupSearchTextField() {
        txtSearch.delegate = self
        txtSearch.addTarget(self, action: #selector(textFieldDidEditingChanged(_:)), for: .editingChanged)
    }
    
    @objc func textFieldDidEditingChanged(_ textField: UITextField) {
        if searchTimer != nil {
            searchTimer?.invalidate()
            searchTimer = nil
        }
        searchTimer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(searchForKeyword(_:)), userInfo: textField.text!, repeats: false)
    }
    
    @objc func searchForKeyword(_ timer: Timer) {
        if let keyword = timer.userInfo as? String {
            if !keyword.isEmpty {
                self.getAllMenuList(restaurantID: self.restroID ?? "", itemType: 3, itemId: "", search: keyword)
            }else {
                dishmenuList.removeAll()
                self.getAllMenuList(restaurantID: self.restroID ?? "", itemType: 3, itemId: "", search: "")
                dishTableView.reloadData()
            }
        }
    }
    
    //MARK: setUp TableView
    func setUpTableView() {
        dishTableView.register(UINib(nibName: DishTableCell.identifier, bundle: nil), forCellReuseIdentifier: DishTableCell.identifier)
        dishTableView.register(UINib(nibName: "CustomHeaderView", bundle: nil), forHeaderFooterViewReuseIdentifier: "CustomHeaderView")
        self.viewSearch.isHidden = true
    }
    
    func reloadXib(){
        self.recommendedCollectionView.delegate = self
        self.recommendedCollectionView.dataSource = self
        self.recommendedCollectionView.register(RecommendedCollectionCell.nib, forCellWithReuseIdentifier: RecommendedCollectionCell.identifier)
    }
    
    //MARK: Actions
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapSearch(_ sender: UIButton) {
        self.viewSearch.isHidden = false
    }
    
    @IBAction func btnTapCencel(_ sender: UIButton) {
        self.viewSearch.isHidden = true
        self.txtSearch.text = ""
        self.getAllMenuList(restaurantID: self.restroID ?? "", itemType: 3, itemId: "", search: "")
    }
    
//    func setUpPicksType(index:Int){
//        self.btnDeliveryTakeaway.forEach{
//            $0.backgroundColor = UIColor(hexString: "#33BD8C")
//            $0.setTitleColor(UIColor(hexString: "#FFFFFF"), for: .normal)
//        }
//        self.btnDeliveryTakeaway[index].backgroundColor = UIColor(hexString: "#DAF4EB")
//        self.btnDeliveryTakeaway[index].setTitleColor(UIColor(hexString: "#333333"), for: .normal)
//    }
    
//    func setUpPicksType(index:Int){
//        self.btnDeliveryTakeaway.forEach{
////            $0.backgroundColor = UIColor(hexString:colorCode ?? "")
////            $0.setTitleColor(UIColor(hexString: "#FFFFFF"), for: .normal)
//            $0.backgroundColor = UIColor(hexString: "#DAF4EB")
//            $0.setTitleColor(UIColor(hexString: "#333333"), for: .normal)
//        }
//        let gradientColor = UIColor(hexString:colorCode ?? "") // Base skeleton color
//        
////        self.btnDeliveryTakeaway[index].backgroundColor = gradientColor
////        self.btnDeliveryTakeaway[index].setTitleColor(UIColor(hexString: "#333333"), for: .normal)
//        self.btnDeliveryTakeaway[index].backgroundColor = UIColor(hexString: "#33BD8C")
//        self.btnDeliveryTakeaway[index].setTitleColor(UIColor(hexString: "#FFFFFF"), for: .normal)
//    }
    
    func setUpPicksType(index:Int){
        self.btnDeliveryTakeaway.forEach{
            $0.backgroundColor = UIColor(hexString: "#DAF4EB")
            $0.setTitleColor(UIColor(hexString: "#333333"), for: .normal)
        }
        self.btnDeliveryTakeaway[index].backgroundColor = UIColor(hexString: "#33BD8C")
        self.btnDeliveryTakeaway[index].setTitleColor(UIColor(hexString: "#FFFFFF"), for: .normal)
    }
    
    @IBAction func btnTapLocation(_ sender: UIButton) {
        let vc = RestroDetailVC.instantiate(fromAppStoryboard: .Home)
        vc.restroDetail = detailPage
        vc.restroCateList = detailPage?.resCategory
        vc.restroLong = detailPage?.location?.coordinates?[0]
        vc.restroLat = detailPage?.location?.coordinates?[1]
        vc.restroDetailPage = 0
        self.navigationController?.present(vc, animated: true)
    }
    
    @IBAction func btnTapDeliveryType(_ sender: UIButton) {
//        self.setUpPicksType(index: sender.tag)
//        deliveryType = (sender.tag == 0) ? 1 : 0
        self.setUpPicksType(index: sender.tag)
        if sender.tag == 0{
            deliveryType = 1
        }else{
            deliveryType = 0
        }
    }
    
    @IBAction func btnTapVeg(_ sender: UIButton) {
        if !selectedNonVegItem {
            selectedVegItem = false
            selectedNonVegItem = true
        } else {
            selectedVegItem.toggle()
        }
        checkSelections()
        updateImageSelection()
    }
    
    @IBAction func btnTapNonVeg(_ sender: UIButton) {
        if !selectedVegItem {
            selectedNonVegItem = false
            selectedVegItem = true
        } else {
            selectedNonVegItem.toggle()
        }
        checkSelections()
        updateImageSelection()
    }
    
    //MARK: update Veg Nonveg functionality
    func checkSelections() {
        if !selectedVegItem && !selectedNonVegItem {
            selectedVegItem = true
        }
    }
    func updateImageSelection() {
        imageVeg.image = UIImage(named: selectedVegItem ? "veg_active" : "veg_inactive")
        imageNonVeg.image = UIImage(named: selectedNonVegItem ? "non_veg_active" : "non_veg_inactive")
        if selectedVegItem && selectedNonVegItem {
            itemType = 3  // Both are selected
        } else if selectedVegItem {
            itemType = 1  // Only img1 is selected
        } else if selectedNonVegItem {
            itemType = 2  // Only img2 is selected
        }
        self.getAllMenuList(restaurantID: self.restroID ?? "", itemType: itemType, itemId: "", search: "")
    }
    
    @IBAction func btnTapMenu(_ sender: UIButton) {
        if self.menuCountData.count == 0{
            self.viewBackGround.isHidden = true
        }else{
            self.viewBackGround.isHidden = false
        }
    }
    
    @IBAction func btnTapViewCart(_ sender: UIButton) {
        let vc = CartVC.instantiate(fromAppStoryboard: .Home)
        vc.restroID = detailPage?._id
        vc.cartId = cartList?._id
        vc.colorCode = self.colorCode
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

//MARK: tableView Extension
extension DetailPageVC: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        switch tableView {
        case dishTableView:
            return dishmenuList.count
        case menuListTableView:
            return 1
        default:
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch tableView {
        case dishTableView:
            return dishmenuList[section].menu?.count ?? 0
        case menuListTableView:
            return menuCountData.count
        default:
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch tableView {
        case dishTableView:
            let cell = tableView.dequeueReusableCell(withIdentifier: "DishTableCell", for: indexPath) as! DishTableCell
            if let menuItems = dishmenuList[indexPath.section].menu {
                let menuItem = menuItems[indexPath.row]
                // Configure cell with menuItem data
                cell.btnAdd.tintImage(with: colorCode ?? "")
                cell.btnDecreaseImg.tintImage(with: colorCode ?? "")
                cell.btnIncreaseImg.tintImage(with: colorCode ?? "")
                
                if menuItem.itemType == 1{
                    cell.imgDishType.image = UIImage(named: "veg")
                }else{
                    cell.imgDishType.image = UIImage(named: "non_veg")
                }
                cell.lblDishName.text = menuItem.name
                cell.lblPrice.text = "KD " + String.getString(menuItem.price)
                cell.imgDish.sd_setImage(with: URL(string: String.getString(menuItem.image)), placeholderImage: nil, options: .highPriority, completed: nil)
                cell.imgDish.layer.cornerRadius = 6
                
                func formatNutrientValue(_ value: Double) -> String {
                    if value >= 1000 {
                        let valueKg = value / 1000
                        return String.getString(valueKg) + " kg"
                    } else {
                        return String.getString(value) + " g"
                    }
                }
                let fat = menuItem.nutrition?.fat ?? 0
                let carbs = menuItem.nutrition?.carbs ?? 0
                let protein = menuItem.nutrition?.protein ?? 0
                cell.lblFat.text = formatNutrientValue(Double(fat))
                cell.lblCarbs.text = formatNutrientValue(Double(carbs))
                cell.lblProtein.text = formatNutrientValue(Double(protein))
                cell.viewQuantity.isHidden = true
                
                if let menuId = menuItem._id, menuItem.quantity != 0 {
                    cell.viewQuantity.isHidden = false
                    cell.lblQuantity.text = String.getString(menuItem.quantity)
                } else {
                    cell.viewQuantity.isHidden = true
                }
                cell.lblCustomisable.isHidden = ((menuItem.customizeItems?.isEmpty) != nil)
                
                //MARK: add Item Call Back
                cell.addCartCallBack = {
                    if Global.shared.user?.mobileNumber != nil{
                        if self.detailPage?.active == true && self.detailPage?.documents?.workingDays?.contains(self.currentDay ?? "") == true {
                            let vc = CustomizationsVC.instantiate(fromAppStoryboard: .Home)
                            vc.itemId = menuItem._id ?? ""
                            vc.colorCode = self.colorCode
                            vc.addToCartCallBack = { getMenuId , customIdArray, itemInstruction in
                                self.customIzationArray = customIdArray
                                self.instruction = itemInstruction
                                self.menuItemId = getMenuId ?? ""
                                if menuItem.quantity != 1{
                                    self.addToCartApi(itemId: menuItem._id ?? "", itemQuantity: 1, customItem: self.customIzationArray ?? [], instructions: self.instruction, type: 1)
                                    cell.lblQuantity.text = "1"
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1){
                                        self.getRestroCartApi(restaurantID: self.restroID ?? "")
                                        self.getSuggestedItemApi(restaurantID: self.restroID ?? "")
                                    }
                                }else{
                                    self.addToCartApi(itemId: menuItem._id ?? "", itemQuantity: 1, customItem: self.customIzationArray ?? [], instructions: self.instruction, type: 1)
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1){
                                        self.getRestroCartApi(restaurantID: self.restroID ?? "")
                                        self.getSuggestedItemApi(restaurantID: self.restroID ?? "")
                                    }
                                }
                               // self.getRestroCartApi(restaurantID: self.restroID ?? "")
                                if getMenuId == menuItem._id{
                                    cell.viewQuantity.isHidden = false
                                }else{
                                    cell.viewQuantity.isHidden = true
                                }
                            }
                            self.navigationController?.present(vc, animated: true)
                        }else{
                            self.showSimpleAlert(msg: "Restaurant is not accepting order today")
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
                                        self.getAllMenuList(restaurantID: self.restroID ?? "", itemType: 3, itemId: "", search: "")
                                        cell.lblQuantity.text = String.getString(menuItem.quantity)
                                        self.getRestroCartApi(restaurantID: self.restroID ?? "")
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
                                                self.getAllMenuList(restaurantID: self.restroID ?? "", itemType: 3, itemId: "", search: "")
                                                cell.lblQuantity.text = String.getString(menuItem.quantity)
                                                self.getRestroCartApi(restaurantID: self.restroID ?? "")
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
                
                //MARK: Decrease Quantity Call Back
                cell.decreaseQuntCallBack = {
                    let vc = CustomiseOrderPopupVC.instantiate(fromAppStoryboard: .Home)
                    vc.itemID = menuItem._id
                    vc.cameForm = 0
                    vc.restroID = self.restroID
                    
                    vc.confirmCallBack = {
                        self.getAllMenuList(restaurantID: self.restroID ?? "", itemType: 3, itemId: "", search: "")
                        self.getRestroCartApi(restaurantID: self.restroID ?? "")
                    }
                    self.navigationController?.present(vc, animated: true)
                }
                
                //MARK: Increase Quantity Call Back
                cell.increaseQuntCallBack = {
                    if self.detailPage?.active == true && self.detailPage?.documents?.workingDays?.contains(self.currentDay ?? "") == true{
                        let vc = CustomizationsVC.instantiate(fromAppStoryboard: .Home)
                        vc.itemId = menuItem._id ?? ""
                        vc.colorCode = self.colorCode
                        vc.addToCartCallBack = { getMenuId , customIdArray, itemInstruction in
                            self.customIzationArray = customIdArray
                            self.instruction = itemInstruction
                            self.menuItemId = getMenuId ?? ""
                            self.addToCartApi(itemId: menuItem._id ?? "", itemQuantity: 1, customItem: self.customIzationArray ?? [], instructions: self.instruction, type: 1)
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1){
                                self.getAllMenuList(restaurantID: self.restroID ?? "", itemType: 3, itemId: "", search: "")
                                cell.lblQuantity.text = String.getString(menuItem.quantity)
                                self.getRestroCartApi(restaurantID: self.restroID ?? "")
                                self.getSuggestedItemApi(restaurantID: self.restroID ?? "")
                            }
                            self.getRestroCartApi(restaurantID: self.restroID ?? "")
                            if getMenuId == menuItem._id{
                                cell.viewQuantity.isHidden = false
                            }else{
                                cell.viewQuantity.isHidden = true
                            }
                        }
                        self.navigationController?.present(vc, animated: true)
                    }else{
                        self.showSimpleAlert(msg: "Restaurant is not accepting order today")
                    }
                    }
                 
            }
            
            //MARK: See More Call Back
            cell.moreCallBack = {
                let vc = DishDetailVC.instantiate(fromAppStoryboard: .Home)
                vc.nutritionData = self.dishmenuList[indexPath.section].menu?[indexPath.row].nutrition
                vc.price = self.dishmenuList[indexPath.section].menu?[indexPath.row].price ?? 0.0
                vc.des = self.dishmenuList[indexPath.section].menu?[indexPath.row].description ?? ""
                vc.dishName = self.dishmenuList[indexPath.section].menu?[indexPath.row].name ?? ""
                self.navigationController?.present(vc, animated: true)
            }
            return cell
            
        case menuListTableView:
            let obj = menuCountData[indexPath.row]
            let cell = tableView.dequeueReusableCell(withIdentifier: "MenuListTableCell", for: indexPath) as! MenuListTableCell
            cell.lblDishName.text = obj.resCategory
            cell.lblNoumberOfDish.text = String.getString(obj.menuCount)
            return cell
        default:
            return UITableViewCell()
        }
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        switch tableView {
        case dishTableView:
            let headerView = tableView.dequeueReusableHeaderFooterView(withIdentifier: "CustomHeaderView") as! CustomHeaderView
            headerView.sectionHeaderLabel.text = dishmenuList[section].resCategory
            headerView.viewHeader.backgroundColor = .clear
            return headerView
        case menuListTableView:
            return nil
        default:
            return nil
        }
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        switch tableView {
        case dishTableView:
            return 30
        case menuListTableView:
            return 0
        default:
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        switch tableView {
        case dishTableView:
            let cell = tableView.dequeueReusableCell(withIdentifier: "DishTableCell", for: indexPath) as! DishTableCell
            if let menuItems = dishmenuList[indexPath.section].menu {
                let menuItem = menuItems[indexPath.row]
                let vc = CustomizationsVC.instantiate(fromAppStoryboard: .Home)
                vc.itemId = menuItem._id ?? ""
                vc.colorCode = self.colorCode
                if Global.shared.user?.mobileNumber != nil{
                    if self.detailPage?.active == true && self.detailPage?.documents?.workingDays?.contains(self.currentDay ?? "") == true{
                        vc.addToCartCallBack = { getMenuId , customIdArray, itemInstruction in
                            self.customIzationArray = customIdArray
                            self.menuItemId = getMenuId ?? ""
                            self.addToCartApi(itemId: menuItem._id ?? "", itemQuantity: 1, customItem: self.customIzationArray ?? [], instructions: itemInstruction, type: 1)
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1){
                                self.getAllMenuList(restaurantID: self.restroID ?? "", itemType: 3, itemId: "", search: "")
                                cell.lblQuantity.text = String.getString(menuItem.quantity)
                                self.getRestroCartApi(restaurantID: self.restroID ?? "")
                                self.getSuggestedItemApi(restaurantID: self.restroID ?? "")
                            }
                            self.getRestroCartApi(restaurantID: self.restroID ?? "")
                            if getMenuId == menuItem._id{
                                cell.viewQuantity.isHidden = false
                            }else{
                                cell.viewQuantity.isHidden = true
                            }
                        }}else{
                        self.showSimpleAlert(msg: "Restaurant is not accepting order today")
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
                                    self.getAllMenuList(restaurantID: self.restroID ?? "", itemType: 3, itemId: "", search: "")
                                    cell.lblQuantity.text = String.getString(menuItem.quantity)
                                    self.getRestroCartApi(restaurantID: self.restroID ?? "")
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
                                            self.getAllMenuList(restaurantID: self.restroID ?? "", itemType: 3, itemId: "", search: "")
                                            cell.lblQuantity.text = String.getString(menuItem.quantity)
                                            self.getRestroCartApi(restaurantID: self.restroID ?? "")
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
                
                self.navigationController?.present(vc, animated: true)
            }
        case menuListTableView:
            let obj = menuCountData[indexPath.row]
            self.viewBackGround.isHidden = true
            self.getAllMenuList(restaurantID: self.restroID ?? "", itemType: 3, itemId: obj._id ?? "", search: "")
            self.btnVeg.isSelected = false
            self.btnNonveg.isSelected = false
        default:
            break
        }
    }
}

//MARK: collectionView Extension
extension DetailPageVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        switch collectionView {
        case restaurantImageCollectionView:
            return 1//detailPage?.addressDetails?.resLogo?.count ?? 0
        case bannerCollectionView:
            return arrBannerData.count > 1 ? Int.max : self.arrBannerData.count
        case recommendedCollectionView:
            return suggestedItem?.count ?? 0
        default:
            break
        }
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        switch collectionView {
        case restaurantImageCollectionView:
            let cell = restaurantImageCollectionView.dequeueReusableCell(withReuseIdentifier: "RestaurantImageCollectionCell", for: indexPath) as! RestaurantImageCollectionCell
            let obj = detailPage
            cell.imgRestaurant.sd_setImage(with: URL(string: String.getString(obj?.addressDetails?.resLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
            if Global.shared.user?.mobileNumber != nil{
                if obj?.isWishlist == true{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_active"), for: .normal)
                }else{
                    cell.btnFavourite.setImage(UIImage(named: "faavourite_inactive"), for: .normal)
                }
            }else{
                cell.viewFav.isHidden = true
            }
            cell.addFavCallBack = {
                self.addRemoveFavouriteRestaurant(restaurantID: obj?._id ?? "")
            }
            return cell
        case bannerCollectionView:
            let cell = bannerCollectionView.dequeueReusableCell(withReuseIdentifier: "DetailPageBannerCollectionCell", for: indexPath) as! DetailPageBannerCollectionCell
            let obj = arrBannerData[indexPath.row % arrBannerData.count]
            cell.viewBanner.setBackgroundColor(hex: colorCode ?? "", alpha: 0.5)
            cell.imgDiscount.image = UIImage(named: "offer_badge")?.tinted(with: colorCode ?? "")
            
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
        case recommendedCollectionView:
            let obj = suggestedItem?[indexPath.row]
            let cell = recommendedCollectionView.dequeueReusableCell(withReuseIdentifier: "RecommendedCollectionCell", for: indexPath) as! RecommendedCollectionCell
            cell.lblDishName.text = obj?.name
            cell.lblPrice.text = "KD " + String.getString(obj?.price)
            cell.imgFood.sd_setImage(with: URL(string: String.getString(obj?.image)), placeholderImage: nil, options: .highPriority, completed: nil)
            cell.imgFood.layer.cornerRadius = 9
            cell.imgFood.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
            cell.lblDescription.text = obj?.description
            cell.viewQuantity.isHidden = true
            if obj?.itemType == 1{
                cell.imgDishType.image = UIImage(named: "veg")
            }else{
                cell.imgDishType.image = UIImage(named: "non_veg")
            }
            if obj?.quantity == 0{
                cell.viewQuantity.isHidden = true
            }else{
                cell.viewQuantity.isHidden = false
                cell.lblQuantity.text = String.getString(obj?.quantity)
            }
            //MARK: add To cart
            cell.btnAdd.tintImage(with: colorCode ?? "")
            cell.btnSubtractImg.tintImage(with: colorCode ?? "")
            cell.btnAddImg.tintImage(with: colorCode ?? "")
            cell.addCustomizationCallBack = {
                if Global.shared.user?.mobileNumber != nil{
                    if self.detailPage?.active == true && self.detailPage?.documents?.workingDays?.contains(self.currentDay ?? "") == true{
                        let vc = CustomizationsVC.instantiate(fromAppStoryboard: .Home)
                        vc.itemId = obj?._id ?? ""
                        vc.colorCode = self.colorCode
                        vc.addToCartCallBack = { getMenuId , customIdArray, itemInstruction in
                            self.customIzationArray = customIdArray
                            self.instruction = itemInstruction
                            self.menuItemId = getMenuId ?? ""
                            if obj?.quantity != 1{
                                self.addToCartApi(itemId: obj?._id ?? "", itemQuantity: 1, customItem: self.customIzationArray ?? [], instructions: self.instruction, type: 1)
                                cell.lblQuantity.text = "1"
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2){
                                    self.getRestroCartApi(restaurantID: self.restroID ?? "")
                                    self.getSuggestedItemApi(restaurantID: self.restroID ?? "")
                                }
                            }else{
                                self.addToCartApi(itemId: obj?._id ?? "", itemQuantity: 1, customItem: self.customIzationArray ?? [], instructions: self.instruction, type: 1)
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2){
                                    self.getRestroCartApi(restaurantID: self.restroID ?? "")
                                    self.getSuggestedItemApi(restaurantID: self.restroID ?? "")
                                }
                            }
                          //  self.getRestroCartApi(restaurantID: self.restroID ?? "")
                            if getMenuId == obj?._id{
                                cell.viewQuantity.isHidden = false
                            }else{
                                cell.viewQuantity.isHidden = true
                            }
                        }
                        self.navigationController?.present(vc, animated: true)
                    }else{
                        self.showSimpleAlert(msg: "Restaurant is not accepting order today")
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
                                    self.getAllMenuList(restaurantID: self.restroID ?? "", itemType: 3, itemId: "", search: "")
                                    cell.lblQuantity.text = String.getString(obj?.quantity)
                                    self.getRestroCartApi(restaurantID: self.restroID ?? "")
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
                                            self.getAllMenuList(restaurantID: self.restroID ?? "", itemType: 3, itemId: "", search: "")
                                            cell.lblQuantity.text = String.getString(obj?.quantity)
                                            self.getRestroCartApi(restaurantID: self.restroID ?? "")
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
            //MARK: Increase quantity call back
            cell.increaseCallBack = {
                if self.detailPage?.active == true && self.detailPage?.documents?.workingDays?.contains(self.currentDay ?? "") == true{
                    let vc = CustomizationsVC.instantiate(fromAppStoryboard: .Home)
                    vc.itemId = obj?._id ?? ""
                    vc.colorCode = self.colorCode
                    vc.addToCartCallBack = { getMenuId , customIdArray, itemInstruction in
                        self.customIzationArray = customIdArray
                        self.instruction = itemInstruction
                        self.menuItemId = getMenuId ?? ""
                        self.addToCartApi(itemId: obj?._id ?? "", itemQuantity: 1, customItem: self.customIzationArray ?? [], instructions: self.instruction, type: 1)
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1){
                            self.getAllMenuList(restaurantID: self.restroID ?? "", itemType: 3, itemId: "", search: "")
                            cell.lblQuantity.text = String.getString(obj?.quantity)
                            self.getRestroCartApi(restaurantID: self.restroID ?? "")
                            self.getSuggestedItemApi(restaurantID: self.restroID ?? "")
                        }
                        self.getRestroCartApi(restaurantID: self.restroID ?? "")
                        if getMenuId == obj?._id{
                            cell.viewQuantity.isHidden = false
                        }else{
                            cell.viewQuantity.isHidden = true
                        }
                    }
                    self.navigationController?.present(vc, animated: true)
                }else{
                    self.showSimpleAlert(msg: "Restaurant is not accepting order today".localiz())
                }
            }
            
            //MARK: Decrease quantity call back
            cell.decreaseCallBack = {
                let vc = CustomiseOrderPopupVC.instantiate(fromAppStoryboard: .Home)
                vc.itemID = obj?._id
                vc.cameForm = 0
                vc.restroID = self.restroID
                vc.confirmCallBack = {
                    self.getAllMenuList(restaurantID: self.restroID ?? "", itemType: 3, itemId: "", search: "")
                    self.getRestroCartApi(restaurantID: self.restroID ?? "")
                }
                self.navigationController?.present(vc, animated: true)
            }
            
            cell.moreCallBack = {
                let vc = DishDetailVC.instantiate(fromAppStoryboard: .Home)
                vc.nutritionData = obj?.nutrition
                vc.price = obj?.price ?? 0.0
                vc.des = obj?.description ?? ""
                vc.dishName = obj?.name ?? ""
                self.navigationController?.present(vc, animated: true)
            }
            return cell
        default:
            break
        }
        return UICollectionViewCell()
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let obj = suggestedItem?[indexPath.row]
        let cell = recommendedCollectionView.dequeueReusableCell(withReuseIdentifier: "RecommendedCollectionCell", for: indexPath) as! RecommendedCollectionCell
        let vc = CustomizationsVC.instantiate(fromAppStoryboard: .Home)
        vc.itemId = obj?._id ?? ""
        vc.colorCode = self.colorCode
        if Global.shared.user?.mobileNumber != nil{
            if self.detailPage?.active == true && self.detailPage?.documents?.workingDays?.contains(self.currentDay ?? "") == true{
                vc.addToCartCallBack = { getMenuId , customIdArray, itemInstruction in
                    self.customIzationArray = customIdArray
                    self.menuItemId = getMenuId ?? ""
                    self.addToCartApi(itemId: obj?._id ?? "", itemQuantity: 1, customItem: self.customIzationArray ?? [], instructions: itemInstruction, type: 1)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1){
                        self.getAllMenuList(restaurantID: self.restroID ?? "", itemType: 3, itemId: "", search: "")
                        cell.lblQuantity.text = String.getString(obj?.quantity)
                        self.getRestroCartApi(restaurantID: self.restroID ?? "")
                        self.getSuggestedItemApi(restaurantID: self.restroID ?? "")
                    }
                    self.getRestroCartApi(restaurantID: self.restroID ?? "")
                    if getMenuId == obj?._id{
                        cell.viewQuantity.isHidden = false
                    }else{
                        cell.viewQuantity.isHidden = true
                    }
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
                            self.getAllMenuList(restaurantID: self.restroID ?? "", itemType: 3, itemId: "", search: "")
                            cell.lblQuantity.text = String.getString(obj?.quantity)
                            self.getRestroCartApi(restaurantID: self.restroID ?? "")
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
                                    self.getAllMenuList(restaurantID: self.restroID ?? "", itemType: 3, itemId: "", search: "")
                                    cell.lblQuantity.text = String.getString(obj?.quantity)
                                    self.getRestroCartApi(restaurantID: self.restroID ?? "")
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
        
        self.navigationController?.present(vc, animated: true)
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        switch collectionView {
        case restaurantImageCollectionView:
            return restaurantImageCollectionView.frame.size
        case bannerCollectionView:
            return bannerCollectionView.frame.size
        case recommendedCollectionView:
            return CGSize(width: recommendedCollectionView.layer.frame.width / 1.7 - 10, height: 260)
        default:
            break
        }
        return CGSize()
    }
}

//MARK: Api integration
extension DetailPageVC{
    private func getRestroDetailPage(restaurantID:String, lat: Double, long:Double) {
        WebService.sharedInstance.getDetailPage(restaurantId: restaurantID, lat: lat, long: long) { list in
            self.detailPage = list
            self.setUpData()
            self.restaurantImageCollectionView.reloadData()
            self.getAllMenuList(restaurantID: self.restroID ?? "", itemType: 3, itemId: "", search: "")
            self.getBanner(restaurantID: self.restroID ?? "")
            self.getSuggestedItemApi(restaurantID: self.restroID ?? "")
            let login = UserDefaults.standard.string(forKey: "isLogin")
            if login == "Yes" || Global.shared.user?.mobileNumber != nil{
                self.getRestroCartApi(restaurantID: self.restroID ?? "")
            }
            self.refreshControl.endRefreshing()
            self.skeletonStopView()
        }
    }
    
    private func getSuggestedItemApi(restaurantID:String) {
        let param:[String:Any] = ["userId": Global.shared.user?.Id ?? ""]
//        self.suggestedItem = []
//        self.recommendedCollectionView.reloadData()
        WebService.sharedInstance.getSuggestedItem(restaurantId: restaurantID, dict: param) { list in
            self.suggestedItem = list
            self.recommendedCollectionView.reloadData()
            let login = UserDefaults.standard.string(forKey: "isLogin")
            if login == "Yes" || Global.shared.user?.mobileNumber != nil{
                self.getRestroCartApi(restaurantID: self.restroID ?? "")
            }
        }
    }
    
    private func addRemoveFavouriteRestaurant(restaurantID:String) {
        WebService.sharedInstance.favouriteAddRemove(restroID: restaurantID) { list in
            print(list)
            self.getRestroDetailPage(restaurantID: self.restroID ?? "", lat: kSharedAppDelegate.latitude, long: kSharedAppDelegate.longitude)
        }
    }
    
    private func getAllMenuList(restaurantID:String, itemType:Int, itemId:String, search:String) {
        WebService.sharedInstance.getMenuList(restaurantId: restaurantID, itemType: itemType, itemID: itemId, searchText: search) { list in
            self.dishmenuList = list
            self.dishTableView.reloadData()
            self.getMenuCountList(restaurantID: self.restroID ?? "")
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1, execute: {
                self.getSuggestedItemApi(restaurantID: self.restroID ?? "")
            })
        }
    }
    
    private func getMenuCountList(restaurantID:String) {
        WebService.sharedInstance.getMenuCount(restaurantId: restaurantID) { list in
            self.menuCountData = list
            self.viewDevider.isHidden = (list.count == 0)
            self.menuListTableView.reloadData()
        }
    }
    
    private func getBanner(restaurantID:String) {
        WebService.sharedInstance.getBannerDetailPage(restaurantId: restaurantID) { list in
            self.arrBannerData = list
            let isBannerListEmpty = self.arrBannerData.isEmpty
            self.bannerCollectionHeight.constant = isBannerListEmpty ? 0 : 83
            self.recommendedVerticalSpacing.constant = isBannerListEmpty ? 0 : 39
            self.bannerCollectionView.reloadData()
            self.pageControlConfigure()
        }
    }
    
    private func addToCartApi(itemId:String, itemQuantity:Int, customItem:[String], instructions:String, type:Int) {
        let param:[String:Any] = [APIKeys.itemId: itemId,
                                  APIKeys.quantity: itemQuantity,
                                  APIKeys.customize:customItem,
                                  APIKeys.instructions:instructions,
                                  APIKeys.type:type,
                                  APIKeys.deliveryOption:deliveryType
        ]
        WebService.sharedInstance.addToCart(dict: param) { add in
            self.addToCart  = add
        }
    }
    
    private func getRestroCartApi(restaurantID:String) {
        WebService.sharedInstance.getDetaipPageRestroCart(restaurantId: restaurantID) { list in
            self.cartList = list
            self.viewCartDetail.isHidden = self.cartList?.totalItems == 0
            self.lblQuantity.text = (self.cartList?.totalItems == 0) ? "" : "\(String.getString(list.totalItems)) items | KD \(String.getString(list.totalAmount))"
        }
    }
    
    private func deleteCartApi(itemID:String) {
        WebService.sharedInstance.deleteCart(itemId: itemID ) { list in
            self.getRestroCartApi(restaurantID: self.restroID ?? "")
        }
    }
}

extension DetailPageVC{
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
extension DetailPageVC: SkeletonCollectionViewDelegate, SkeletonCollectionViewDataSource {
    func collectionSkeletonView(_ skeletonView: UICollectionView, cellIdentifierForItemAt indexPath: IndexPath) -> SkeletonView.ReusableCellIdentifier {
        if skeletonView == restaurantImageCollectionView {
            return "RestaurantImageCollectionCell"
        } else if skeletonView == recommendedCollectionView {
            return "RecommendedCollectionCell"
        } else {
            fatalError("Unknown collection view")
        }
    }
}

// MARK: Skeleton View Functionality
extension DetailPageVC {
    /// Views to apply skeleton animation
    private var skeletonableViews: [UIView] {
        return [
            restaurantImageCollectionView,
            viewShare, viewBackButton, viewTopSearch, viewDeliveryDetail,
            viewDiscount, viewCartDetail, btnAddress, lblRecommended, btnMenu,
            viewVeg, viewNonVeg, lblRating, lblRatingCount, lblTitle, imgStar, pageController, recommendedCollectionView, deliveryTypeStackView, viewDelivertTakeaway
        ]
    }
    /// Starts skeleton animation for specified views.
    //    func skeletonStartView() {
    //        skeletonableViews.forEach { view in
    //            applySkeleton(to: view, cornerRadius: 4)
    //        }
    //    }
    /// Views to apply skeleton animation along with their corner radii
    private var skeletonableViewsWithCornerRadius: [(view: UIView, cornerRadius: CGFloat)] {
        return [
            (restaurantImageCollectionView, 8),
            (viewShare, 16),
            (viewBackButton, 22),
            (viewTopSearch, 16),
            (viewDeliveryDetail, 8),
            (viewDiscount, 12),
            (viewCartDetail, 8),
            (btnAddress, 20),
            (lblRecommended, 4),
            (btnMenu, 10),
            (viewVeg, 12),
            (viewNonVeg, 12),
            (lblRating, 4),
            (lblRatingCount, 4),
            (lblTitle, 6),
            (imgStar, 8),
            (pageController, 4),
            (recommendedCollectionView, 10),
            (deliveryTypeStackView, 8),
            (viewDelivertTakeaway, 13)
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
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            guard let self = self else { return }
            self.stopAndHideSkeleton(for: self.skeletonableViews)
            self.restaurantImageCollectionView.reloadData()
        }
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
