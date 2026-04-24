//
//  AdminPackageCartListVC.swift
//  CurveUserApp
//
//  Created by fluper on 22/11/24.
//

import UIKit
import IQKeyboardManagerSwift

class AdminPackageCartListVC: UIViewController {
    
    @IBOutlet weak var cartTableView: TableViewDynamicHeight!
    @IBOutlet weak var lblAddressTitle: UILabel!
    @IBOutlet weak var lblAddress: UILabel!
    @IBOutlet weak var imgPackage: CustomImageView!
    @IBOutlet weak var lblPackageName: UILabel!
    @IBOutlet weak var lblPackageType: UILabel!
    @IBOutlet weak var lblTotalAmount: UILabel!
    @IBOutlet weak var imgLocation: UIImageView!
    @IBOutlet weak var btnAddress: UIButton!
    @IBOutlet weak var imgAddressDropDown: UIImageView!
    @IBOutlet weak var viewAddressSeperator: UIView!
    @IBOutlet weak var bottomAddressBtn: NSLayoutConstraint!
    @IBOutlet weak var lblPackageAmont: UILabel!
    
    var addressId = ""
    var userLatLong:[Double] = []
    var restLatLong:[Double] = []
    var remark = ""
    var CartList:AdminPackageCartListModel?
    var packageId:String?
    var deliveryAmount:deliveryAmountModel?
    var deliveryAmountValue:Double?
    var duration:Int?
    var inActive:Bool = false
    var dateTimeArray: [[String: Any]] = []
    var closedRestaurants: [String] = []
    var currentDay:String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE" // Full name of the day (e.g., "Monday")
        currentDay = dateFormatter.string(from: Date()).lowercased() // Convert to lowercase for case-insensitive comparison
        cartTableView.showsVerticalScrollIndicator = false
        setUpAddress()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.getCartListApi(packageId: packageId ?? "")
    }
    
    func setUpData(){
        self.lblPackageName.text = CartList?.packageID?.name
        if CartList?.packageID?.duration == 1{
            self.lblPackageType.text = "Weekly".localiz()
        }else if CartList?.packageID?.duration == 2{
            self.lblPackageType.text = "Monthly".localiz()
        }
        self.imgPackage.sd_setImage(with: URL(string: String.getString(CartList?.packageID?.image)), placeholderImage: nil, options: .highPriority, completed: nil)
        self.lblTotalAmount.text = "KD " + String.getString(CartList?.totalAmount)
        self.lblPackageAmont.text = "KD " + String.getString(CartList?.totalAmount)
    }
    
    private func validFields() -> Bool {
        var errorMessage : AlertConstant = .none
        if kSharedAppDelegate.selectedAdreess == "" && kSharedAppDelegate.selectedCity == "" {
            errorMessage = .selectAddress
        }
        if (errorMessage != .none) {
            self.showAlert(msg: errorMessage.rawValue.localiz())
        }
        self.view.endEditing(true)
        return errorMessage == .none
    }
    
    func setUpAddress(){
        if kSharedAppDelegate.selectedAdreess == "" && kSharedAppDelegate.selectedCity == ""{
            lblAddress.isHidden = true
            lblAddressTitle.isHidden = true
            imgLocation.isHidden = true
            imgAddressDropDown.isHidden = true
            viewAddressSeperator.isHidden = true
            bottomAddressBtn.constant = 25
        }else{
            lblAddress.isHidden = false
            lblAddressTitle.isHidden = false
            imgLocation.isHidden = false
            imgAddressDropDown.isHidden = false
            viewAddressSeperator.isHidden = false
            bottomAddressBtn.constant = 4
            lblAddress.text = kSharedAppDelegate.selectedAdreess
            if kSharedAppDelegate.addressType == 1{
                self.lblAddressTitle.text = "Home".localiz()
            }else if kSharedAppDelegate.addressType == 2{
                self.lblAddressTitle.text = "Work".localiz()
            }else if kSharedAppDelegate.addressType == 3{
                self.lblAddressTitle.text = remark
            }
            self.getDeliveryAmountApi()
            btnAddress.setTitle("Change Address".localiz(), for: .normal)
        }
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapChangeAddress(_ sender: UIButton) {
        let vc = SavedAddressesVC.instantiate(fromAppStoryboard: .Checkout)
        vc.savedAddressScreenType = 1
        vc.getAddressCallBack = { adress, landmark , addressId , userCoordinates, addressLabel, remark in
            self.lblAddress.isHidden = false
            self.lblAddressTitle.isHidden = false
            self.imgLocation.isHidden = false
            self.imgAddressDropDown.isHidden = false
            self.viewAddressSeperator.isHidden = false
            self.bottomAddressBtn.constant = 4
            kSharedAppDelegate.selectedAdreess = adress
            kSharedAppDelegate.selectedCity = landmark
            kSharedAppDelegate.addressId = addressId
            kSharedAppDelegate.addressType = addressLabel
            self.addressId = addressId
            self.remark = remark
            self.lblAddress.text = adress
            if addressLabel == 1{
                self.lblAddressTitle.text = "Home".localiz()
            }else if addressLabel == 2{
                self.lblAddressTitle.text = "Work".localiz()
            }else if addressLabel == 3{
                self.lblAddressTitle.text = remark
            }
            self.userLatLong = userCoordinates
            kSharedAppDelegate.userLatLong = userCoordinates
            self.btnAddress.setTitle("Change Address".localiz(), for: .normal)
            self.getDeliveryAmountApi()
        }
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapEdit(_ sender: UIButton) {
        let vc = RestaurantsVC.instantiate(fromAppStoryboard: .FoodPackage)
        vc.packageId = CartList?.packageID?.id ?? ""
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapCheckout(_ sender: UIButton) {
        if inActive{
            self.showSimpleAlert(msg: "Restaurant is not accepting order today")
        }else if !closedRestaurants.isEmpty {
            let closedNames = closedRestaurants.joined(separator: ", ")
            print("Closed Today: \(closedNames)")
            DispatchQueue.main.async {
                let alert = UIAlertController(
                    title: "Closed Restaurants",
                    message: "\(closedNames) Restaurants are closed today",
                    preferredStyle: .alert
                )
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                self.present(alert, animated: true)
            }
        }else{
            if validFields(){
                if validateAllCells() {
                    let vc = FoodPackagePaymentVC.instantiate(fromAppStoryboard: .FoodPackage)
                    vc.paymentScreenType = 1
                    vc.itemTotal = CartList?.totalAmount
                    vc.deliveryAmount = deliveryAmountValue
                    vc.duration = duration
                    vc.cartId = CartList?.id
                    vc.dateTimeArray = dateTimeArray
                    self.navigationController?.pushViewController(vc, animated: true)
                } else {
                    showAlert(msg: "Please ensure all date and time fields are filled out.".localiz())
                }
            }
            print(dateTimeArray)
        }
       
    }
    
    func validateAllCells() -> Bool {
        for i in 0..<cartTableView.numberOfRows(inSection: 0) {
            let indexPath = IndexPath(row: i, section: 0)
            if let cell = cartTableView.cellForRow(at: indexPath) as? RestaurantCartTableCell {
                
                if let date = cell.txtStartDate.text, date.isEmpty {
                    return false
                }
                if let time = cell.txtSelectTime.text, time.isEmpty {
                    return false
                }
            }
        }
        return true
    }
}

extension AdminPackageCartListVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return CartList?.restaurants.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let obj = CartList?.restaurants[indexPath.row]
        let cell = cartTableView.dequeueReusableCell(withIdentifier: "RestaurantCartTableCell", for: indexPath) as! RestaurantCartTableCell
        if obj?.id?.documents?.workingDays?.map({ $0.lowercased() }).contains(self.currentDay ?? "") == true {
            cell.lblNotAcceptingOrder.isHidden = true
        }else{
            cell.lblNotAcceptingOrder.isHidden = false
        }
        cell.lblRestroName.text = obj?.id?.resName
        cell.lblAmount.text = "KD " + String.getString(obj?.amount)
        cell.timeDateCallBack = { date, time, suggestion in
            guard let restaurantId = obj?.id?.id else { return }
            
            let param: [String: Any] = [
                "time": time,
                "startDate": date,
                "_id": restaurantId,
                "anySuggestion":suggestion
            ]
            if let index = self.dateTimeArray.firstIndex(where: { $0["_id"] as? String == restaurantId }) {
                self.dateTimeArray[index] = param
            } else {
                self.dateTimeArray.append(param)
            }
        }
        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}

//MARK: API Integration
extension AdminPackageCartListVC{
    private func getCartListApi(packageId: String) {
        WebService.sharedInstance.getAdminPackageOCartList(packageId: packageId) { list in
            self.CartList = list
            self.duration = list?.packageID?.duration
            self.inActive = list?.restaurants.contains(where: { $0.id?.active == false }) ?? false
           
            
            for restaurant in list?.restaurants ?? [] {
                if let workingDays = restaurant.id?.documents?.workingDays?.map({ $0.lowercased() }),
                   let restaurantName = restaurant.id?.resName {
                    if !workingDays.contains(self.currentDay ?? "") {
                        self.closedRestaurants.append(restaurantName)
                    }
                }
            }
            kSharedAppDelegate.restroId = list?.restaurants.map { $0.id?.id ?? "" }
            self.setUpData()
            self.cartTableView.reloadData()
            if kSharedAppDelegate.selectedAdreess != "" && kSharedAppDelegate.selectedCity != "" {
                self.getDeliveryAmountApi()
            }
        }
    }

    private func getDeliveryAmountApi() {
        let param:[String:Any] = [APIKeys.addressCoordinates:kSharedAppDelegate.userLatLong,
                                  "restaurants": kSharedAppDelegate.restroId ?? [],
                                  APIKeys.duration:duration ?? 0
        ]
        WebService.sharedInstance.deliveryAmountAdminPackage(dict: param) { add in
            self.deliveryAmount = add
            self.deliveryAmountValue = add.deliveryAmount
            kSharedAppDelegate.deliveryAmonuntRestroPack = add.deliveryAmount
        }
    }
}

class RestaurantCartTableCell: UITableViewCell, UITextFieldDelegate{
    
    @IBOutlet weak var imgRestaurant: CustomImageView!
    @IBOutlet weak var lblRestroName: UILabel!
    @IBOutlet weak var lblRating: UILabel!
    @IBOutlet weak var lblAmount: UILabel!
    @IBOutlet weak var txtStartDate: UITextField!
    @IBOutlet weak var txtSelectTime: UITextField!
    @IBOutlet weak var txtViewSuggestion: IQTextView!
    @IBOutlet weak var lblNotAcceptingOrder: UILabel!
    
    var viewDate = UIDatePicker()
    var Selected = false
    var date:String?
    var selectedTimeStamp: Int = 0
    var timeStamp:Int?
    var timeDateCallBack:((Int ,Int, String)->())?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        txtStartDate.delegate = self
        txtSelectTime.delegate = self
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        switch textField {
        case txtStartDate:
            self.setUpDate()
        case txtSelectTime:
            self.setUpTime()
        default:
            break
        }
    }
    
    func setUpDate() {
        if #available(iOS 13.4, *) {
            viewDate.frame = CGRect(x: 0, y: 0, width: self.contentView.bounds.width, height: 250.0)
            viewDate.preferredDatePickerStyle = .wheels
        }
        viewDate.datePickerMode = .date
        let currentDate = Date()
        let calendar = Calendar(identifier: .gregorian)
        viewDate.minimumDate = calendar.startOfDay(for: currentDate) // Start of current day
        viewDate.maximumDate = calendar.date(byAdding: .year, value: 100, to: currentDate)
        
        txtStartDate.inputView = viewDate
        txtStartDate.inputAccessoryView = gettoolBar()
    }
    
    func gettoolBar() -> UIToolbar {
        let toolBar = UIToolbar()
        toolBar.barStyle = .default
        toolBar.isTranslucent = true
        let myColor: UIColor = UIColor(red: 2/255, green: 14/255, blue: 70/255, alpha: 1.0)
        toolBar.tintColor = myColor
        toolBar.sizeToFit()
        
        // Adding Buttons to ToolBar
        let doneButton = UIBarButtonItem(title: "Done", style: .plain, target: self, action: #selector(DoneClick))
        let spaceButton = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let cancelButton = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(CancelClick))
        toolBar.setItems([cancelButton, spaceButton, doneButton], animated: false)
        toolBar.isUserInteractionEnabled = true
        return toolBar
    }

    @objc func DoneClick() {
        self.contentView.endEditing(true)
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd/MM/yyyy" // Corrected format: "YYYY" is for week year; "yyyy" is for calendar year.
        
        let selectedDate = viewDate.date
        self.txtStartDate.text = dateFormatter.string(from: selectedDate)
        
        self.timeStamp = Int(selectedDate.timeIntervalSince1970 * 1000)
        self.timeDateCallBack?(timeStamp ?? 0,selectedTimeStamp, txtViewSuggestion.text )
        // Store the formatted date as a string
        self.date = dateFormatter.string(from: selectedDate)
        print("Selected Date: \(self.date ?? "")")
        print("Timestamp: \(self.timeStamp ?? 0)")
    }
    
    @objc func CancelClick() {
        self.contentView.endEditing(true)
    }
    
    func getCurrentDate() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd/MM/YYYY"
        return dateFormatter.string(from: Date())
    }
    
    func setUpTime() {
        if #available(iOS 13.4, *) {
            viewDate.frame = CGRect(x: 0, y: 0, width: self.contentView.bounds.width, height: 250.0)
            viewDate.preferredDatePickerStyle = .wheels
        }
        self.viewDate.datePickerMode = .time
        
        // Set minimum date to the start of the day
        let currentDate = Date()
        let calendar = Calendar.init(identifier: .gregorian)
        let minDate = calendar.startOfDay(for: currentDate)
        viewDate.minimumDate = minDate
        
        // Set maximum date to the end of the day
        let components = calendar.dateComponents([.year, .month, .day], from: currentDate)
        let maxDate = calendar.date(byAdding: DateComponents(day: 1, second: -1), to: calendar.date(from: components)!)
        viewDate.maximumDate = maxDate
      
        self.txtSelectTime.inputView = self.viewDate
        self.txtSelectTime.inputAccessoryView = self.GettoolBarr()
    }
    
    func GettoolBarr() -> UIToolbar {
        let toolBar = UIToolbar()
        toolBar.barStyle = .default
        toolBar.isTranslucent = true
        let myColor : UIColor = UIColor( red: 2/255, green: 14/255, blue:70/255, alpha: 1.0 )
        toolBar.tintColor = myColor
        toolBar.sizeToFit()
        // Adding Button ToolBar
        let doneButton = UIBarButtonItem(title: AlertTitle.kDone, style: .plain, target: self, action: #selector(doneeClick))
        let spaceButton = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let cancelButton = UIBarButtonItem(title: AlertTitle.kCancel, style: .plain, target: self, action: #selector(cancellClick))
        toolBar.setItems([cancelButton, spaceButton, doneButton], animated: false)
        toolBar.isUserInteractionEnabled = true
        return toolBar
    }
    
    @objc func doneeClick() {
        self.contentView.endEditing(true) // Use `contentView` to end editing in a UITableViewCell
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "hh:mm a"
        self.txtSelectTime.text = dateFormatter.string(from: self.viewDate.date)
        self.isSelected = true
        
        self.date = dateFormatter.string(from: viewDate.date)
        let datestr = dateFormatter.date(from: self.date ?? "")
       
        self.selectedTimeStamp = Int.getInt(datestr?.millisecondsSince1970)
        self.timeDateCallBack?(timeStamp ?? 0,selectedTimeStamp, txtViewSuggestion.text)
    }
    
    @objc func cancellClick() {
        self.contentView.endEditing(true)
    }
    
}
