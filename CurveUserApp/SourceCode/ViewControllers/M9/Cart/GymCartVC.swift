//
//  GymCartVC.swift
//  CurveUserApp
//
//  Created by Shweta Singh on 18/05/25.


import UIKit

class GymCartVC: UIViewController, UITextFieldDelegate {
    @IBOutlet weak var imgGym: CustomImageView!
    @IBOutlet weak var lblGymName: UILabel!
    @IBOutlet weak var lblRating: UILabel!
    @IBOutlet weak var lblAddressDistance: UILabel!
    @IBOutlet weak var imgPackage: CustomImageView!
    @IBOutlet weak var lblPackageName: UILabel!
    @IBOutlet weak var lblDuration: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var lblTotalAmount: UILabel!
    @IBOutlet weak var txtSelectDate: UITextField!
    
    var cartData:GymPackageSingleCartModel?
    var cartId:String?
    var viewDate = UIDatePicker()
    var timeStamp = Int()
    var date = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.txtSelectDate.delegate = self
        self.setDate()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.getSingleCartGymPackageApi(cartID: cartId ?? "")
    }
    
    //MARK: Field Validation
    func validField() -> Bool{
        var errorMessage : AlertConstant = .none
        if self.txtSelectDate.text!.isEmpty{
            errorMessage = .SelectDate
        }
        if (errorMessage != .none) {
            self.showAlert(msg: errorMessage.rawValue.localiz())
        }
        self.view.endEditing(true)
        return errorMessage == .none
    }
    
    func setUpData(){
        self.imgGym.sd_setImage(with: URL(string: cartData?.gymId?.addressDetails?.gymLogo ?? ""), placeholderImage: nil)
        self.lblGymName.text = cartData?.gymId?.name
        self.lblPackageName.text = cartData?.packageId?.name
        self.imgPackage.sd_setImage(with: URL(string: cartData?.packageId?.image ?? ""), placeholderImage: nil)
        self.lblPrice.text = "KD " + String.getString(cartData?.amount)
        self.lblDuration.text = String.getString(cartData?.duration) + " Month".localiz()
        let distance = cartData?.gymId?.distance ?? 0
        let distanceInKm = distance / 1000 // Convert to KM
        let formattedDistance = String(format: "%.2f", distanceInKm)
        self.lblAddressDistance.text = (cartData?.gymId?.addressDetails?.address ?? "") + " | " + String.getString(formattedDistance)
        self.lblTotalAmount.text = "KD " + String.getString(cartData?.amount)
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapCheckout(_ sender: UIButton) {
        if validField(){
            let vc = FoodPackagePaymentVC.instantiate(fromAppStoryboard: .FoodPackage)
            vc.paymentScreenType = 3
            vc.gymID = cartData?.gymId?._id
            vc.totalAmount = cartData?.amount
            vc.cartId = cartData?._id
            vc.dateTimeStamp = timeStamp
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}
//MARK: Api Integration
extension GymCartVC{
    private func getSingleCartGymPackageApi(cartID: String) {
        WebService.sharedInstance.getSingleCartGymPackage(cartId: cartID, lat: kSharedAppDelegate.latitude, long: kSharedAppDelegate.longitude) { list in
            self.cartData = list
            self.setUpData()
        }
    }
}
extension GymCartVC {
    func setDate() {
        if #available(iOS 13.4, *) {
            viewDate.frame = CGRect(x: 0, y: 0, width: self.view.bounds.width, height: 250)
            viewDate.preferredDatePickerStyle = .wheels
        }
        viewDate.datePickerMode = .date
        viewDate.minimumDate = Date() // Prevent past dates
        if let maxDate = Calendar(identifier: .gregorian).date(byAdding: .init(year: 100), to: Date()) {
            viewDate.maximumDate = maxDate
        }
        txtSelectDate.inputView = viewDate
        txtSelectDate.inputAccessoryView = getToolbar()
    }
    
    func getToolbar() -> UIToolbar {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        toolbar.tintColor = UIColor(red: 2/255, green: 14/255, blue: 70/255, alpha: 1.0)
        toolbar.setItems([
            UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(cancelClick)),
            UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
            UIBarButtonItem(title: "Done", style: .plain, target: self, action: #selector(doneClick))
        ], animated: false)
        return toolbar
    }
    
    @objc func doneClick() {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd/MM/yyyy" // Ensure correct format
        txtSelectDate.text = dateFormatter.string(from: viewDate.date)
        timeStamp = Int(viewDate.date.timeIntervalSince1970) * 1000
        date = txtSelectDate.text ?? ""
        txtSelectDate.resignFirstResponder() // Dismiss the picker
        
    }
    
    @objc func cancelClick() {
        view.endEditing(true)
    }
}
