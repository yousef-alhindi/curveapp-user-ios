//
//  SubstitutePopupVC.swift
//  CurveUserApp
//
//  Created by fluper on 18/11/24.
//

import UIKit

class SubstitutePopupVC: UIViewController {
    
    @IBOutlet weak var viewTop: UIView!{
        didSet{
            viewTop.layer.cornerRadius = 30
            self.viewTop.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        }
    }
    
    @IBOutlet weak var tblSubstitute: UITableView!
    @IBOutlet var dismissView: UIView!
    
    var saveCallBack:((String)->())?
    var substituteItems:[TotalItemsModel] = []
    var substituteItemId:String?
    var selectedIndex = -1
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupGesture()
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissViewTapped))
                dismissView.addGestureRecognizer(tapGesture)
    }
    
    @objc func dismissViewTapped() {
            self.dismiss(animated: true, completion: nil)
        }

    @IBAction func btnTapDismiss(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
    
    @IBAction func btnTapSave(_ sender: UIButton) {
        if selectedIndex == -1{
            showAlert(msg: "Please Select any one".localiz())
        }else{
            self.dismiss(animated: true, completion: {
                self.saveCallBack?(self.substituteItemId ?? "")
            })
        }
    }
}

extension SubstitutePopupVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return substituteItems.count
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
            let obj = substituteItems[indexPath.row]
            let cell = tblSubstitute.dequeueReusableCell(withIdentifier: "SubstituteTableCell", for: indexPath) as! SubstituteTableCell
            cell.lblItemName.text = obj.itemName
            cell.imgItem.sd_setImage(with: URL(string: obj.image ?? ""), placeholderImage: UIImage(named: "food_package"), options: .highPriority, completed: nil)

            // Set checkbox state based on whether this row is selected
            cell.btnCheckBox.isSelected = (selectedIndex == indexPath.row)

            // Handle checkbox selection
            cell.checkBoxCallBack = {
                // Toggle selection based on the current state
                self.selectedIndex = (self.selectedIndex == indexPath.row) ? -1 : indexPath.row
                self.substituteItemId = self.selectedIndex != -1 ? self.substituteItems[self.selectedIndex]._id : nil
                print("===========",self.substituteItemId ?? "")
                tableView.reloadData() // Refresh table to update checkbox states
            }

            return cell
        }
}

class SubstituteTableCell: UITableViewCell{
    
    @IBOutlet weak var imgItem: CustomImageView!
    @IBOutlet weak var lblItemName: UILabel!
    @IBOutlet weak var btnCheckBox: UIButton!
    
    var checkBoxCallBack:(()->())?
    
    @IBAction func btnTapCheckBox(_ sender: UIButton) {
        sender.isSelected = !sender.isSelected
        self.checkBoxCallBack?()
    }
}
