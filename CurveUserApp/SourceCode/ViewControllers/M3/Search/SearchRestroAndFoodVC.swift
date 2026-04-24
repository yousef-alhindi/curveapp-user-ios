//
//  SearchRestroAndFoodVC.swift
//  CurveUserApp
//
//  Created by fluper on 30/08/24.
//

import UIKit

class SearchRestroAndFoodVC: UIViewController, UITextFieldDelegate {
    //MARK: outlets
    @IBOutlet weak var txtSearch: UITextField!
    @IBOutlet weak var btnCancel: UIButton!
    @IBOutlet weak var searchListTableView: UITableView!
    @IBOutlet weak var lblNoDataFound: UILabel!
    
    //MARK: variables
    var arrAllCateRestro: [AllCategoryRestaurantModel] = []
    var restro: [RestaurantListModel] = []
    var searchTimer: Timer?
    var searchScreenType = 0
    var calory:String?
    var supplementCateList:[AllSupplementCategoryDataModel] = []
    var supplementSeller: [supplementSellersModel] = []
    var gymCateList:[AllGymCategoryDataModel] = []
    var gymList:[gymDataModel] = []
    
    //MARK: life Cycle
    override func viewDidLoad() {
        super.viewDidLoad()
        self.btnCancel.isHidden = true
        self.setupSearchTextField()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.txtSearch.placeholder = searchScreenType == 3 ? "Search Supplement".localiz() : "Search Restaurant/Food".localiz()
        self.lblNoDataFound.text = searchScreenType == 3 ? "No Supplement Seller Found!".localiz() : "No Restaurant/Food Found!".localiz()
    }
    
    //MARK: serch Function
    private func setupSearchTextField() {
        txtSearch.delegate = self
        txtSearch.addTarget(self, action: #selector(textFieldDidEditingChanged(_:)), for: .editingChanged)
    }

    @objc func textFieldDidEditingChanged(_ textField: UITextField) {
        btnCancel.isHidden = textField.text?.isEmpty ?? true
        if searchTimer != nil {
            searchTimer?.invalidate()
            searchTimer = nil
        }

        searchTimer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(searchForKeyword(_:)), userInfo: textField.text ?? "", repeats: false)
    }

    @objc func searchForKeyword(_ timer: Timer) {
        if let keyword = timer.userInfo as? String {
            if !keyword.isEmpty {
                if searchScreenType == 0{
                    self.getAllCategoryRestoApi(cuisineName: "", longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: keyword)
                }else if searchScreenType == 1{
                    self.getRestaurantByPackageListApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, search: keyword, calory: calory ?? "")
                }else if searchScreenType == 3{
                    self.getAllSupplementCategoryApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: keyword)
                }else if searchScreenType == 4{
                   self.getAllGymCategoryApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: keyword)
                }
            } else {
                if searchScreenType == 0{
                    arrAllCateRestro.removeAll()
                    self.getAllCategoryRestoApi(cuisineName: "", longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "=")
                }else if searchScreenType == 1{
                    arrAllCateRestro.removeAll()
                    self.getRestaurantByPackageListApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, search: "=", calory: calory ?? "")
                }else if searchScreenType == 3{
                    supplementCateList.removeAll()
                    self.getAllSupplementCategoryApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "=")
                }else if searchScreenType == 4{
                    gymCateList.removeAll()
                    self.getAllGymCategoryApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "keyword")
                 }
                searchListTableView.reloadData()
            }
        }
    }

    //MARK: Actions
    @IBAction func btnTapback(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapCancel(_ sender: UIButton) {
        if searchScreenType == 0{
            self.txtSearch.text = ""
            arrAllCateRestro.removeAll()
            self.getAllCategoryRestoApi(cuisineName: "", longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "=")
        }else if searchScreenType == 1{
            self.txtSearch.text = ""
            arrAllCateRestro.removeAll()
            self.getRestaurantByPackageListApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, search: "=", calory: calory ?? "")
        }else if searchScreenType == 3{
            self.txtSearch.text = ""
            supplementCateList.removeAll()
            self.getAllSupplementCategoryApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "=")
        }else if searchScreenType == 4{
            gymCateList.removeAll()
            self.getAllGymCategoryApi(longitude: kSharedAppDelegate.longitude, latitude: kSharedAppDelegate.latitude, Search: "=")
         }
        searchListTableView.reloadData()
        btnCancel.isHidden = true
    }
}

//MARK: table View Extension
extension SearchRestroAndFoodVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if searchScreenType == 3{
            return supplementSeller.count
        }else if searchScreenType == 3{
            return gymList.count
        }else{
            return restro.count
        }
       
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if searchScreenType == 3{
            let obj = supplementSeller[indexPath.row]
            let cell = searchListTableView.dequeueReusableCell(withIdentifier: "SearchRestroFoodTableCell", for: indexPath) as! SearchRestroFoodTableCell
            cell.lblName.text = obj.name
            cell.imgView.sd_setImage(with: URL(string: String.getString(obj.addressDetails?.supLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
            return cell
        }else if searchScreenType == 4{
            let obj = gymList[indexPath.row]
            let cell = searchListTableView.dequeueReusableCell(withIdentifier: "SearchRestroFoodTableCell", for: indexPath) as! SearchRestroFoodTableCell
            cell.lblName.text = obj.name
            cell.imgView.sd_setImage(with: URL(string: String.getString(obj.addressDetails?.gymLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
            return cell
        }else{
            let obj = restro[indexPath.row]
            let cell = searchListTableView.dequeueReusableCell(withIdentifier: "SearchRestroFoodTableCell", for: indexPath) as! SearchRestroFoodTableCell
            cell.lblName.text = obj.resName
            cell.imgView.sd_setImage(with: URL(string: String.getString(obj.addressDetails?.resLogo)), placeholderImage: nil, options: .highPriority, completed: nil)
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if searchScreenType == 0{
            let obj = restro[indexPath.row]
            let vc = DetailPageVC.instantiate(fromAppStoryboard: .Home)
            vc.restroID = obj._id
            vc.distanceInKm = obj.distanceInKm
            vc.colorCode = obj.colorCode
            self.navigationController?.pushViewController(vc, animated: true)
        }else if searchScreenType == 1{
            let obj = restro[indexPath.row]
            let vc = FoodPackageDetailVC.instantiate(fromAppStoryboard: .FoodPackage)
            vc.restroId = obj._id
            self.navigationController?.pushViewController(vc, animated: true)
        }else if searchScreenType == 3{
            let obj = supplementSeller[indexPath.row]
            let vc = SupplementDetailVC.instantiate(fromAppStoryboard: .Supplement)
            vc.supplementSellerId = obj._id ?? ""
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}

//MARK: Api integration
extension SearchRestroAndFoodVC {
    private func getAllCategoryRestoApi(cuisineName: String, longitude: Double, latitude: Double, Search: String) {
        WebService.sharedInstance.allCategoryRestaurant(cuisineName: cuisineName, long: longitude, lat: latitude, Search: Search) { list in
            self.arrAllCateRestro = list
            var uniqueRestros: [RestaurantListModel] = []
            var seenIds: Set<String> = []
            for restaurant in self.arrAllCateRestro.compactMap({ $0.restaurants }).flatMap({ $0 }) {
                if !seenIds.contains(restaurant._id ?? "") {
                    uniqueRestros.append(restaurant)
                    seenIds.insert(restaurant._id ?? "")
                }
            }
            self.restro = uniqueRestros
            self.lblNoDataFound.isHidden = !self.restro.isEmpty
            self.searchListTableView.reloadData()
            self.lblNoDataFound.text = "No Restaurant Found!".localiz()
        }
    }
    
    private func getRestaurantByPackageListApi(longitude:Double, latitude:Double, search:String, calory:String) {
        WebService.sharedInstance.getRestaurantByPackageList(long: longitude, lat: latitude, search: search, calory: calory, goal: "") { list in
            self.arrAllCateRestro = list
            var uniqueRestros: [RestaurantListModel] = []
            var seenIds: Set<String> = []
            for restaurant in self.arrAllCateRestro.compactMap({ $0.restaurants }).flatMap({ $0 }) {
                if !seenIds.contains(restaurant._id ?? "") {
                    uniqueRestros.append(restaurant)
                    seenIds.insert(restaurant._id ?? "")
                }
            }
            self.restro = uniqueRestros
            self.lblNoDataFound.isHidden = !self.restro.isEmpty
            self.searchListTableView.reloadData()
            self.lblNoDataFound.text = "No Restaurant Found!".localiz()
        }
    }
    
    private func getAllSupplementCategoryApi(longitude:Double, latitude:Double, Search:String) {
        WebService.sharedInstance.allSupplementCategoryList(long:longitude, lat: latitude, Search: Search) { list in
            self.supplementCateList = list
            var uniqueRestros: [supplementSellersModel] = []
            var seenIds: Set<String> = []
            for restaurant in self.supplementCateList.compactMap({ $0.supplementSellers }).flatMap({ $0 }) {
                if !seenIds.contains(restaurant._id ?? "") {
                    uniqueRestros.append(restaurant)
                    seenIds.insert(restaurant._id ?? "")
                }
            }
            self.supplementSeller = uniqueRestros
            self.lblNoDataFound.isHidden = !self.supplementSeller.isEmpty
            self.searchListTableView.reloadData()
            self.lblNoDataFound.text = "No Supplement Seller Found!".localiz()
        }
    }
    
    private func getAllGymCategoryApi(longitude:Double, latitude:Double, Search:String) {
        WebService.sharedInstance.allGymCategoryList(long:longitude, lat: latitude, Search: Search) { list in
            self.gymCateList = list
            var uniqueRestros: [gymDataModel] = []
            var seenIds: Set<String> = []
            for gym in self.gymCateList.compactMap({ $0.gyms }).flatMap({ $0 }) {
                if !seenIds.contains(gym._id ?? "") {
                    uniqueRestros.append(gym)
                    seenIds.insert(gym._id ?? "")
                }
            }
            self.gymList = uniqueRestros
            self.lblNoDataFound.isHidden = !self.gymList.isEmpty
            self.searchListTableView.reloadData()
            self.lblNoDataFound.text = "No Gym Found!".localiz()
        }
    }
}

//MARK: table cell class
class SearchRestroFoodTableCell: UITableViewCell{
    @IBOutlet weak var imgView: CustomImageView!
    @IBOutlet weak var lblName: UILabel!
}
