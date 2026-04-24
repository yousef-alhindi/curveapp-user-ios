//
//  ViewMenuListVC.swift
//  CurveUserApp
//
//  Created by fluper on 14/10/24.
//

import UIKit

class ViewMenuListVC: UIViewController {

    @IBOutlet weak var tblMenuList: TableViewDynamicHeight!
    @IBOutlet weak var viewTop: UIView!{
        didSet{
            viewTop.layer.cornerRadius = 30
            self.viewTop.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        }
    }
    @IBOutlet weak var lblNoDataFound: UILabel!
    @IBOutlet var dismissView: UIView!
    
    var categoeyList: [CategoriesDataModel] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupGesture()
        tblMenuList.register(UINib(nibName: "CustomHeaderView", bundle: nil), forHeaderFooterViewReuseIdentifier: "CustomHeaderView")
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissViewTapped))
                dismissView.addGestureRecognizer(tapGesture)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        if categoeyList.first?.totalItems?.count == 0{
            lblNoDataFound.isHidden = false
        }else{
            lblNoDataFound.isHidden = true
        }
    }
    
    @objc func dismissViewTapped() {
            self.dismiss(animated: true, completion: nil)
        }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
    
}
extension ViewMenuListVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return categoeyList[section].totalItems?.count ?? 0
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return categoeyList.count
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 43
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tblMenuList.dequeueReusableCell(withIdentifier: "ViewMenuTableCell", for: indexPath) as! ViewMenuTableCell
        if let menuItems = categoeyList[indexPath.section].totalItems {
            let menuItem = menuItems[indexPath.row]
            cell.lblDishName.text = menuItem.itemName
            cell.lblDescription.text = menuItem.description
            cell.imgDish.sd_setImage(with: URL(string: String.getString(menuItem.image)), placeholderImage: nil, options: .highPriority, completed: nil)
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
            let headerView = tableView.dequeueReusableHeaderFooterView(withIdentifier: "CustomHeaderView") as! CustomHeaderView
        headerView.sectionHeaderLabel.text = categoeyList[section].category
        headerView.viewHeader.backgroundColor = UIColor(hexString: "#F6F6F6")
            return headerView
       
    }
}

class ViewMenuTableCell: UITableViewCell{

    @IBOutlet weak var lblDishName: UILabel!
    @IBOutlet weak var lblDescription: UILabel!
    @IBOutlet weak var imgDish: UIImageView!
    
}
