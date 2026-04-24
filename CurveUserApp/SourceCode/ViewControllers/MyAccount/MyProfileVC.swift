//
//  MyProfileVC.swift
//  CurveUserApp
//
//  Created by fluper on 16/07/24.
//

import UIKit
import SDWebImage

class MyProfileVC: UIViewController, UITextFieldDelegate {

    @IBOutlet weak var imgProfile: UIImageView!
    @IBOutlet weak var btnCountry: UIButton!
    @IBOutlet weak var txtMobileNo: UITextField!
    @IBOutlet weak var txtFullName: UITextField!
    @IBOutlet weak var txtGender: UITextField!
    @IBOutlet weak var txtDOB: UITextField!{
        didSet{
            txtDOB.delegate = self
        }
    }
    @IBOutlet weak var txtHeight: UITextField!
    @IBOutlet weak var txtWeigth: UITextField!
    
    var data = Global.shared.user
    var gender:Int = 0
    var profileImage : String = ""
    var viewDate = UIDatePicker()
    var timeStamp = Double()
    var date = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setDate()
    }
    override func viewWillAppear(_ animated: Bool) {
        self.setUpData()
    }
    
    func validFiled() -> Bool {
        var errorMessage : AlertConstant = .none
        if (String.getString(self.txtFullName.text).isEmpty) {
            errorMessage = .fullName
        }
//        else if (String.getString(self.txtFullName.text).isFullName()) {
//            errorMessage = .validfullName
//        }
        else if (String.getString(self.txtGender.text).isEmpty){
            errorMessage = .Gender
        }else if (String.getString(self.txtDOB.text).isEmpty){
            errorMessage = .dobRequired
        }else if (String.getString(self.txtHeight.text).isEmpty){
            errorMessage = .Height
        }else if !String.getString(self.txtHeight.text).isValidHeight() {
            errorMessage = .validHeight
        }else if (String.getString(self.txtWeigth.text).isEmpty){
            errorMessage = .Weight
        }else if !String.getString(self.txtWeigth.text).isValidHeight() {
            errorMessage = .validWeight
        }
        
        if (errorMessage != .none) {
            self.showAlert(msg: errorMessage.rawValue.localiz())
        }
        self.view.endEditing(true)
        return errorMessage == .none
    }
    
    func setUpData(){
        self.imgProfile.sd_setImage(with: URL(string: String.getString(data?.profileImage)), placeholderImage: #imageLiteral(resourceName: "user_ic"), options: .highPriority, completed: nil)
        self.txtFullName.text = data?.fullName
        self.txtMobileNo.text = String.getString(data?.mobileNumber)
        self.txtHeight.text = String.getString(data?.height)
        self.txtWeigth.text = String.getString(data?.weight)
        if data?.gender == 1{
            self.txtGender.text = "Male".localiz()
        }else if data?.gender == 2{
            self.txtGender.text = "Female".localiz()
        }else  if data?.gender == 3{
            self.txtGender.text = "Other".localiz()
        }
        timeStamp = Double.getDouble(data?.dob)
    
        if let timestampString = data?.dob, let timestamp = Double(timestampString) {
            let date = Date(timeIntervalSince1970: timestamp) // No need to divide by 1000
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "dd/MM/yyyy" // Desired format
            let formattedDate = dateFormatter.string(from: date)
            txtDOB.text = formattedDate
            print(formattedDate)
        } else {
            print("Invalid timestamp format")
            txtDOB.text = ""
        }
    }

    
    private func pickImage() {
        ImagePickerHelper.shared.showPickerController {  image , imageName in
            if let image = image {
                WebService.sharedInstance.uploadImage(withParams: image) { imageURL in
                    self.profileImage = imageURL
                    if let url = URL(string: imageURL) {
                        self.imgProfile.sd_imageIndicator = SDWebImageActivityIndicator.gray
                        // self.imgCamara.isHidden = true
                        self.imgProfile.sd_setImage(with: url,placeholderImage: UIImage(named: "user_ic")) { _, _, _, _ in
                            // self.imgCamara.isHidden = false
                        }
                    }
                }
            }
        }
    }

    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapUploadImage(_ sender: UIButton) {
        self.pickImage()
    }
    
    @IBAction func btnTapSelectGender(_ sender: UIButton) {
        kSharedAppDelegate.dropDown(dataSource: ["Male".localiz(), "Female".localiz(), "Other".localiz()], anchorView:sender) { (index, item) in
            self.txtGender.text = item.localiz()
            if index == 0{
                self.gender = 1
            }else if index == 1{
                self.gender = 2
            }else if index == 2{
                self.gender = 3
            }
        }
    }
    
    @IBAction func btnTapDeleteAccount(_ sender: UIButton) {
        let vc = DeleteAccountVC.instantiate(fromAppStoryboard: .Home)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapSave(_ sender: UIButton) {
        if validFiled(){
            updateProfileApi()
        }
       
    }
}

extension MyProfileVC{
    private func updateProfileApi() {
        let params:[String : Any] = [
            APIKeys.name:String.getString(self.txtFullName.text),
            APIKeys.gender:self.gender,
            "height":self.txtHeight.text ?? "",
            "weight": self.txtWeigth.text ?? "",
            APIKeys.profileImage:self.profileImage,
            "dob": timeStamp
        ]
        WebService.sharedInstance.UpdateAccount(withParams: params) { user in
            self.navigationController?.popViewController(animated: false)
        }
    }
}
extension MyProfileVC{
    func setDate(){
        if #available(iOS 13.4, *) {
            viewDate.frame = CGRect(x: 0, y: 0, width: self.view.bounds.width, height: 250.0)
            viewDate.frame = CGRect(x: 0, y: 0, width: self.view.bounds.width, height: 250.0)
            viewDate.preferredDatePickerStyle = .wheels
            viewDate.preferredDatePickerStyle = .wheels
        }
        
        self.viewDate.datePickerMode = .date
        let currentDate = Date()
        var dateComponents = DateComponents()
        let calendar = Calendar.init(identifier: .gregorian)
        dateComponents.year = -100
        let minDate = calendar.date(byAdding: dateComponents, to: currentDate)
        dateComponents.year = 0
        let maxDate = calendar.date(byAdding: dateComponents, to: currentDate)
        viewDate.maximumDate = maxDate
        viewDate.minimumDate = minDate
        
        self.txtDOB.inputView = self.viewDate
        self.txtDOB.inputAccessoryView = self.gettoolBar()
    }
    
    func gettoolBar() -> UIToolbar {
        let toolBar = UIToolbar()
        toolBar.barStyle = .default
        toolBar.isTranslucent = true
        let myColor : UIColor = UIColor( red: 2/255, green: 14/255, blue:70/255, alpha: 1.0 )
        toolBar.tintColor = myColor
        toolBar.sizeToFit()
        // Adding Button ToolBar
        let doneButton = UIBarButtonItem(title: "Done".localiz(), style: .plain, target: self, action: #selector(DoneClick))
        let spaceButton = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let cancelButton = UIBarButtonItem(title: "Cancel".localiz(), style: .plain, target: self, action: #selector(CancelClick))
        toolBar.setItems([cancelButton, spaceButton, doneButton], animated: false)
        toolBar.isUserInteractionEnabled = true
        return toolBar
    }
    
    @objc func DoneClick() {
        self.view.endEditing(true)
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd/MM/YYYY"
        self.txtDOB.text = dateFormatter.string(from: self.viewDate.date)
        
        self.timeStamp = (self.viewDate.date.timeIntervalSince1970)
        self.date = dateFormatter.string(from: viewDate.date)
        let datestr = dateFormatter.date(from: self.date ?? "")
        let dateStamp:TimeInterval = datestr!.timeIntervalSince1970
        
        let current = getCurrentDate()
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
