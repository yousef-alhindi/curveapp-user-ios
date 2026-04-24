//
//  RestaurantCartListVC.swift
//  CurveUserApp
//
//  Created by fluper on 22/11/24.
//

import UIKit
import IQKeyboardManagerSwift

class RestaurantCartListVC: UIViewController, UITextFieldDelegate {
    
    @IBOutlet weak var lblAddress: UILabel!
    @IBOutlet weak var imgLocation: UIImageView!
    @IBOutlet weak var lblAddressTitle: UILabel!
    @IBOutlet weak var imgDropDown: UIImageView!
    @IBOutlet weak var viewAddressSeperator: UIView!
    @IBOutlet weak var btnAddress: UIButton!
    @IBOutlet weak var lblRestroName: UILabel!
    @IBOutlet weak var imgPackage: CustomImageView!
    @IBOutlet weak var lblPackageName: UILabel!
    @IBOutlet weak var lblPackageAddress: UILabel!
    @IBOutlet weak var lblPackageType: UILabel!
    @IBOutlet weak var lblPackagePrice: UILabel!
    @IBOutlet weak var lblTotalPrice: UILabel!
    @IBOutlet weak var txtStartDate: UITextField!
    @IBOutlet weak var txtSelectTime: UITextField!
    @IBOutlet weak var bottomAddressbtn: NSLayoutConstraint!
    @IBOutlet weak var txtSuggestion: IQTextView!
    
    var viewDate = UIDatePicker()
    var isSelected = false
    var date:String?
    var selectedTimeStamp: Int = 0
    var timeStamp:Int?
 
    var addressId = ""
    var userLatLong:[Double] = []
    var restLatLong:[Double] = []
    var remark = ""
    var arrCartList:RestroPackageCartModel?
    var restroID:String?
    var deliveryAmount:deliveryAmountModel?
    var deliveryAmountValue:Double?
    var duration:Int?
    var currentDay:String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE" // Full name of the day (e.g., Monday, Tuesday)
        currentDay = dateFormatter.string(from: Date())
    }

    func setUpAddress(){
        txtStartDate.delegate = self
        txtSelectTime.delegate = self
        if kSharedAppDelegate.selectedAdreess == "" && kSharedAppDelegate.selectedCity == ""{
            lblAddress.isHidden = true
            lblAddressTitle.isHidden = true
            imgLocation.isHidden = true
            imgDropDown.isHidden = true
            viewAddressSeperator.isHidden = true
            bottomAddressbtn.constant = 25
        }else{
            lblAddress.isHidden = false
            lblAddressTitle.isHidden = false
            imgLocation.isHidden = false
            imgDropDown.isHidden = false
            viewAddressSeperator.isHidden = false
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
            bottomAddressbtn.constant = 4
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.getRestaurantPackageCartApi(restroID: restroID ?? "")
        self.setUpAddress()
    }
    
    func setUPData(){
        self.lblRestroName.text = arrCartList?.restId?.resName
        self.lblPackageName.text = arrCartList?.packageId?.name
        if arrCartList?.duration == 1{
            self.lblPackageType.text = "Weekly".localiz()
        }else if arrCartList?.duration == 2{
            self.lblPackageType.text = "Monthly".localiz()
        }
        self.imgPackage.sd_setImage(with: URL(string: String.getString(arrCartList?.packageId?.image)), placeholderImage: nil, options: .highPriority, completed: nil)
        self.lblPackagePrice.text =  "KD " + String.getString(arrCartList?.amount)
        self.lblTotalPrice.text =  "KD " + String.getString(arrCartList?.amount)
        self.lblPackageAddress.text = arrCartList?.restId?.addressDetails?.address
        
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
    private func validFields() -> Bool {
        var errorMessage : AlertConstant = .none
        if kSharedAppDelegate.selectedAdreess == "" && kSharedAppDelegate.selectedCity == "" {
            errorMessage = .selectAddress
        }else if txtStartDate.text!.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errorMessage = .SelectDate
        } else if txtSelectTime.text!.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
           errorMessage = .SelectTime
        }
        if (errorMessage != .none) {
            self.showAlert(msg: errorMessage.rawValue.localiz())
        }
        self.view.endEditing(true)
        return errorMessage == .none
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
            self.imgDropDown.isHidden = false
            self.viewAddressSeperator.isHidden = false
            self.bottomAddressbtn.constant = 4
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
        let vc = FoodPackageDetailVC.instantiate(fromAppStoryboard: .FoodPackage)
        vc.restroId = arrCartList?.restId?._id
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapCheckout(_ sender: UIButton) {
        if self.arrCartList?.restId?.active == true && self.arrCartList?.restId?.documents?.workingDays?.contains(self.currentDay ?? "") == true{
            if validFields(){
                let vc = FoodPackagePaymentVC.instantiate(fromAppStoryboard: .FoodPackage)
                vc.timeStamp = selectedTimeStamp
                vc.dateTimeStamp = timeStamp
                vc.duration = duration
                vc.deliveryAmount = deliveryAmountValue
                vc.itemTotal = arrCartList?.amount
                vc.restId = arrCartList?.restId?._id
                vc.restroCartId = arrCartList?._id
                vc.paymentScreenType = 0
                vc.suggestion = txtSuggestion.text
                self.navigationController?.pushViewController(vc, animated: true)
            }
        }else{
            showSimpleAlert(msg: "Restaurant is not accepting order today")
        }
    }
}

//MARK: API Integration
extension RestaurantCartListVC{
    private func getRestaurantPackageCartApi(restroID: String) {
        WebService.sharedInstance.getRestaurantPackageSingleCart(restroID: restroID) { list in
            self.arrCartList = list
            self.duration = list?.duration
            self.restLatLong = list?.restId?.location?.coordinates ?? []
            kSharedAppDelegate.restLatLong = list?.restId?.location?.coordinates ?? []
            self.setUPData()
            if kSharedAppDelegate.selectedAdreess != "" && kSharedAppDelegate.selectedCity != ""{
                self.getDeliveryAmountApi()
            }
        }
    }
    
    private func getDeliveryAmountApi() {
        let param:[String:Any] = [APIKeys.addressCoordinates:kSharedAppDelegate.userLatLong,
                                  APIKeys.restaurantCoordinates: kSharedAppDelegate.restLatLong,
                                  APIKeys.duration:duration ?? 0
        ]
        WebService.sharedInstance.deliveryAmountRestaurantPackage(dict: param) { add in
            self.deliveryAmount = add
            self.deliveryAmountValue = add.deliveryAmount
            kSharedAppDelegate.deliveryAmonuntRestroPack = add.deliveryAmount
        }
    }

}
//MARK: datePicker Extension
extension RestaurantCartListVC {
    func setUpDate() {
        if #available(iOS 13.4, *) {
            viewDate.frame = CGRect(x: 0, y: 0, width: self.view.bounds.width, height: 250.0)
            viewDate.preferredDatePickerStyle = .wheels
        }
        viewDate.datePickerMode = .date
        // Set the minimum date to the current date
        let currentDate = Date()
        let calendar = Calendar(identifier: .gregorian)
        
        // Allow dates only in the future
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

    
    
//    @objc func DoneClick() {
//        // Dismiss the date picker
//        self.view.endEditing(true)
//        
//        // Configure the date formatter
//        let dateFormatter = DateFormatter()
//        dateFormatter.dateFormat = "dd/MM/yyyy" // Corrected format: "YYYY" is for week year; "yyyy" is for calendar year.
//        
//        // Format the selected date
//        let selectedDate = viewDate.date
//        self.txtStartDate.text = dateFormatter.string(from: selectedDate)
//        
//        // Convert date to timestamp
//        self.timeStamp = Int(selectedDate.timeIntervalSince1970 * 1000)
//        
//        // Store the formatted date as a string
//        self.date = dateFormatter.string(from: selectedDate)
//        
//        // Print for debugging
//        print("Selected Date: \(self.date ?? "")")
//        print("Timestamp: \(self.timeStamp ?? 0)")
//    }
    @objc func DoneClick() {
        // Dismiss the date picker
        self.view.endEditing(true)
        
        // Configure the date formatter
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd/MM/yyyy" // Correct date format
        
        // Format the selected date
        let selectedDate = viewDate.date
        
        // Create a calendar instance
        let calendar = Calendar.current
        
        // Extract date components and set time to 12:00 AM
        if let midnightDate = calendar.date(bySettingHour: 0, minute: 0, second: 0, of: selectedDate) {
            // Update text field with formatted date
            self.txtStartDate.text = dateFormatter.string(from: midnightDate)
            
            // Convert midnight date to timestamp
            self.timeStamp = Int(midnightDate.timeIntervalSince1970 * 1000)
            
            // Store the formatted date as a string
            self.date = dateFormatter.string(from: midnightDate)
            
            // Print for debugging
            print("Selected Date: \(self.date ?? "")")
            print("Timestamp: \(self.timeStamp ?? 0)")
        } else {
            print("Failed to set time to midnight.")
        }
    }

    @objc func CancelClick() {
        self.view.endEditing(true)
    }
    
    func getCurrentDate() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd/MM/YYYY"
        return dateFormatter.string(from: Date())
    }
}

extension RestaurantCartListVC{
    func setUpTime() {
        if #available(iOS 13.4, *) {
            viewDate.frame = CGRect(x: 0, y: 0, width: self.view.bounds.width, height: 250.0)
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

//    @objc func doneeClick() {
//        self.view.endEditing(true)
//        let dateFormatter = DateFormatter()
//        dateFormatter.dateFormat = "hh:mm a"
//        self.txtSelectTime.text = dateFormatter.string(from: self.viewDate.date)
//        self.isSelected = true
//
//        self.date = dateFormatter.string(from: viewDate.date)
//        let datestr = dateFormatter.date(from: self.date ?? "")
//        self.selectedTimeStamp = Int.getInt(datestr?.millisecondsSince1970)
//    }
    @objc func doneeClick() {
        self.view.endEditing(true)
        
        // Format the selected time to a string and display it
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "hh:mm a" // 12-hour format with AM/PM
        let selectedDate = viewDate.date // The selected time from UIDatePicker
        
        // Set the selected time string in the text field
        self.txtSelectTime.text = dateFormatter.string(from: selectedDate)
        self.isSelected = true
        
        // Convert the date to a timestamp
        self.selectedTimeStamp = Int(selectedDate.timeIntervalSince1970 * 1000)
        
        // Optionally log or print for debugging
        print("Selected Timestamp: \(self.selectedTimeStamp)")
    }

    @objc func cancellClick() {
        self.view.endEditing(true)
    }
}
