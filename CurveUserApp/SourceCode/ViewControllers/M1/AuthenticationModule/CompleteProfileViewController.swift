//
//  CompleteProfileViewController.swift
//  CurveUserApp
//
//  Created by fluper on 23/04/24.
//

import UIKit
import SDWebImage
import DropDown
import IQKeyboardManagerSwift

class CompleteProfileViewController: UIViewController, UITextFieldDelegate {
    
    @IBOutlet weak var imgProfile: CustomImageView!
    @IBOutlet weak var txtFullName: UITextField!{
        didSet{
            txtFullName.delegate = self
        }
    }
    @IBOutlet weak var txtGender: UITextField!
    @IBOutlet weak var txtDOB: UITextField!{
        didSet{
            txtDOB.delegate = self
        }
    }
    @IBOutlet weak var txtHeight: UITextField!
    @IBOutlet weak var txtWeight: UITextField!
    
    var profileImage : String = ""
    var viewDate = UIDatePicker()
    var timeStamp = Double()
    var date = ""
    var countryCode : String = "+964"
    var phoneNumber : String = ""
    var gender:Int = 0
    var completeBackCallBack:(()->())?
    var isGuest = false
    override func viewDidLoad() {
        super.viewDidLoad()
        setDate()
    }
    
    func validFiled() -> Bool {
        var errorMessage : AlertConstant = .none
        if (String.getString(self.txtFullName.text).isEmpty) {
            errorMessage = .fullName
        }else if (String.getString(self.txtGender.text).isEmpty){
            errorMessage = .Gender
        }else if (String.getString(self.txtDOB.text).isEmpty){
            errorMessage = .dobRequired
        }else if (String.getString(self.txtHeight.text).isEmpty){
            errorMessage = .Height
        }else if !String.getString(self.txtHeight.text).isValidHeight() {
            errorMessage = .validHeight
        }else if (String.getString(self.txtWeight.text).isEmpty){
            errorMessage = .Weight
        }else if !String.getString(self.txtWeight.text).isValidHeight() {
            errorMessage = .validWeight
        }
        
        if (errorMessage != .none) {
            self.showAlert(msg: errorMessage.rawValue.localiz())
        }
        self.view.endEditing(true)
        return errorMessage == .none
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
        if self.isGuest == true{
                self.completeBackCallBack?()
        }else{
            self.twoControllerBack()
        }
    }
    
    @IBAction func btnTapUploadProfile(_ sender: UIButton) {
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
    
    @IBAction func btnTapSave(_ sender: UIButton) {
        if (self.validFiled()) {
            completeProfile()
        }
    }
}
extension CompleteProfileViewController {
 
    private func completeProfile() {
        let params:[String : Any] = [
            APIKeys.name:String.getString(self.txtFullName.text),
            APIKeys.countryCode:self.countryCode,
            APIKeys.mobileNumber:self.phoneNumber,
            APIKeys.gender:self.gender,
            "height":self.txtHeight.text ?? "",
            "weight": self.txtWeight.text ?? "",
            APIKeys.profileImage:self.profileImage,
            "dob": timeStamp
        ]
        WebService.sharedInstance.createAccount(withParams: params) { user in
            kSharedSceneDelegate.navigateToHomeVc()
        }
    }
}

extension CompleteProfileViewController{
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        let currentText = (textField.text! as NSString).replacingCharacters(in: range, with: string)
        
        if textField == txtFullName{
            if currentText.count >= 256{
                return false
            }
            let ACCEPTABLE_CHARACTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz "
            switch textField{
            case self.txtFullName:
                let cs = NSCharacterSet(charactersIn: ACCEPTABLE_CHARACTERS).inverted
                let filtered = string.components(separatedBy: cs).joined(separator: "")
                return (string == filtered)
            default:
                return true
            }
        }
        return true
    }
}

extension CompleteProfileViewController{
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
