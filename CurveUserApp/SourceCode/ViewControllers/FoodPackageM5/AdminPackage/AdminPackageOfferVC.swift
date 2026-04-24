//
//  AdminPackageOfferVC.swift
//  CurveUserApp
//
//  Created by shweta singh on 05/11/24.
//

import UIKit

class AdminPackageOfferVC: UIViewController {
    
    @IBOutlet weak var tblPackage: TableViewDynamicHeight!
    
    var offerId:String?
    var arrAdminPackageList: [AdminPackageDataModel] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tblPackage.register(UINib(nibName: AdminPackageTableCell.identifier, bundle: nil), forCellReuseIdentifier: AdminPackageTableCell.identifier)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.getAdminPackageApi(long: kSharedAppDelegate.longitude, lat: kSharedAppDelegate.latitude, search: "", duration: 0, offerId: offerId ?? "")
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension AdminPackageOfferVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return arrAdminPackageList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let obj = arrAdminPackageList[indexPath.row]
        let cell = tblPackage.dequeueReusableCell(withIdentifier: "AdminPackageTableCell", for: indexPath) as!
        AdminPackageTableCell
        cell.lblName.text = obj.name
        cell.lblDescription.text = obj.description
        cell.lblPrice.text = "KD " + String.getString(obj.price)
        cell.lblRestCount.text = String.getString(obj.totalRestaurants)
        cell.imgPackage.sd_setImage(with: URL(string: String.getString(obj.image)), placeholderImage: UIImage(named: "food_package"), options: .highPriority, completed: nil)
        if obj.duration == 1{
            cell.lblPackageType.text = "Weekly".localiz()
        }else if obj.duration == 2{
            cell.lblPackageType.text = "Monthly".localiz()
        }
        let attributedText = NSMutableAttributedString(
            string: "T & C    ",
            attributes: [.font: UIFont(name: "Montserrat-SemiBold", size: 11) ?? .systemFont(ofSize: 11, weight: .semibold), .foregroundColor: UIColor.black]
        )
        attributedText.append(NSAttributedString(
            string: obj.termAndCondition ?? "",
            attributes: [.font: UIFont(name: "Montserrat-Regular", size: 12) ?? ""]
        ))
        cell.lblTermAndCondition.attributedText = attributedText
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let obj = arrAdminPackageList[indexPath.row]
        
        let vc = RestaurantsVC.instantiate(fromAppStoryboard: .FoodPackage)
        vc.packageId = obj._id ?? ""
        vc.upToValue = obj.upTo
        vc.offerId = offerId
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

extension AdminPackageOfferVC{
    private func getAdminPackageApi(long:Double, lat:Double, search:String, duration:Int, offerId:String) {
        WebService.sharedInstance.getAdminPackage(long: long, lat: lat, search: search, duration: duration, offerId: offerId) { list in
            self.arrAdminPackageList = list
            self.tblPackage.reloadData()
        }
    }
}
