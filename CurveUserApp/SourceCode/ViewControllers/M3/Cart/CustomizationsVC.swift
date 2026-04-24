//
//  CustomizationsVC.swift
//  CurveUserApp
//
//  Created by fluper on 22/05/24.
//

import UIKit
import IQKeyboardManagerSwift

class CustomizationsVC: UIViewController {
    
    //MARK: outlets
    @IBOutlet weak var imgDish: UIImageView!{
        didSet{
            self.imgDish.layer.cornerRadius = 30
            self.imgDish.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        }
    }
    @IBOutlet weak var CustomizationTableView: UITableView!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var lblCal: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var lblDescription: UILabel!
    @IBOutlet weak var lblLikePrecentage: UILabel!
    @IBOutlet weak var lblQuantity: UILabel!
    @IBOutlet weak var textViewInstruction: IQTextView!
    @IBOutlet weak var topAddInstr: NSLayoutConstraint!
    @IBOutlet var dismissView: UIView!
    @IBOutlet weak var lblMostLiked: UILabel!
    @IBOutlet weak var btnAddToCart: CustomButton!
    
    
    //MARK: variables
    var addToCart: addToCartDataModel?
    var dishCustomizationList: MenuModel?
    var selectedDish:Int?
    var itemId = ""
    var addToCartCallBack:((String?, [String], String)->())?
    var customItemIdArray: [String] = []
    var customItemIdArray1: [String] = []
    var selectedCustomizationIndices: [Int] = []
    var instruction = ""
    var allItemId:[String] = []
    var colorCode: String?
    
    //MARK: lifeCycle
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupGesture()
        self.CustomizationTableView.showsVerticalScrollIndicator = false
       let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissViewTapped))
                dismissView.addGestureRecognizer(tapGesture)
        lblMostLiked.setTextColor(hex: colorCode ?? "")
        btnAddToCart.backgroundColor = UIColor(hexString: colorCode ?? "")
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.getMenuCustomizationList(itemId: itemId)
        self.textViewInstruction.text = instruction
    }

    
    //MARK: functions
    func setUpUI(){
        self.imgDish.sd_setImage(with: URL(string: String.getString(dishCustomizationList?.image)), placeholderImage: nil, options: .highPriority, completed: nil)
        self.lblName.text = dishCustomizationList?.name
        self.lblPrice.text = "KD " + String.getString(dishCustomizationList?.price)
        self.lblDescription.text = dishCustomizationList?.description
        let cal = dishCustomizationList?.nutrition?.calories ?? 0
        if cal >= 1000{
            let calKg = cal / 1000
            self.lblCal.text = String.getString(calKg) + " kcal."
        }else{
            self.lblCal.text = String.getString(dishCustomizationList?.nutrition?.calories) + " Cal."
        }
    }
    
    //MARK: Actions
    @objc func dismissViewTapped() {
            self.dismiss(animated: true, completion: nil)
        }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
    
    @IBAction func btnTapDecreaseQuantity(_ sender: UIButton) {
        guard let presentValue = Int(lblQuantity.text ?? "") else { return }
        if presentValue > 1 {
            let newValue = presentValue - 1
            lblQuantity.text = String(newValue)
            self.selectedDish = newValue
        }
    }
    
    @IBAction func btnTapIncreaseQuantity(_ sender: UIButton) {
        guard let presentValue = Int(lblQuantity.text ?? "") else { return }
        let newValue = presentValue + 1
        lblQuantity.text = String(newValue)
        self.selectedDish = newValue
    }
    
    @IBAction func btnTapAddItem(_ sender: UIButton) {
        self.dismiss(animated: true) {
            self.addToCartCallBack?(self.itemId, self.customItemIdArray1, self.textViewInstruction.text)
        }
    }
}

//MARK: tableView Extension
extension CustomizationsVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dishCustomizationList?.customizeItems?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let obj = dishCustomizationList?.customizeItems?[indexPath.row]
        let item = dishCustomizationList
        let cell = CustomizationTableView.dequeueReusableCell(withIdentifier: "CustomizationsTableCell", for: indexPath) as!
        CustomizationsTableCell
        cell.lblName.text = obj?.name
        cell.lblPrice.text = "KD " + String.getString(obj?.price)
        
        if customItemIdArray1.contains(dishCustomizationList?.customizeItems?[indexPath.row]._id ?? ""){
            cell.imgCheck.image = UIImage(named: "check_box")
        }else{
            cell.imgCheck.image = UIImage(named: "uncheked")
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard let obj = dishCustomizationList?.customizeItems?[indexPath.row], let itemId = obj._id else { return }
        
        if customItemIdArray1.contains(itemId) {
            
            if let index1 = customItemIdArray1.firstIndex(of: itemId) {
                customItemIdArray1.remove(at: index1) // Remove from customItemIdArray1
            }
            
            if let index2 = customItemIdArray.firstIndex(of: itemId) {
                customItemIdArray.remove(at: index2) // Remove from customItemIdArray
            }
            
            print("Removed from customItemIdArray:", customItemIdArray1)
        } else {
            customItemIdArray.append(itemId)
            customItemIdArray1.append(itemId)
            print("Added to customItemIdArray:", customItemIdArray1)
        }
        
        tableView.reloadRows(at: [indexPath], with: .automatic)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}

//MARK: Api Integration
extension CustomizationsVC{
    
    private func getMenuCustomizationList(itemId: String) {
        WebService.sharedInstance.getCustomizationMenuList(itemID: itemId) { list in
            self.dishCustomizationList = list
            self.allItemId = self.dishCustomizationList?.customizeItems?.compactMap { $0._id } ?? [] // Adjusted this line
            
            if list.customizeItems?.count == 0{
                self.CustomizationTableView.isHidden = true
                self.topAddInstr.constant = -30
            }else{
                self.CustomizationTableView.isHidden = false
                self.topAddInstr.constant = 10
            }
            self.setUpUI()
            self.CustomizationTableView.reloadData()
        }
    }
    
}
//MARK: tableCell Class
class CustomizationsTableCell: UITableViewCell{
    
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var btnCheckBox: UIButton!
    @IBOutlet weak var imgCheck: UIImageView!
    
    var addCustomItemCallBack:(()->())?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    @IBAction func btnTapCheckBox(_ sender: UIButton) {
        self.addCustomItemCallBack?()
    }
}
