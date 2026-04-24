//
//  AdminPackageRestroVC.swift
//  CurveUserApp
//
//  Created by fluper on 27/11/24.
//

import UIKit

class AdminPackageRestroVC: UIViewController {

    @IBOutlet weak var restaurantTableView: UITableView!
    
    var restroList:adminPackageOrderRestaurantsModel?
    var orderId:String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUpTableView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.getRestroListApi(orderId: orderId ?? "")
    }
    
    //MARK: setUp tableView
    func setUpTableView(){
        self.restaurantTableView.showsVerticalScrollIndicator = false
        restaurantTableView.register(UINib(nibName: AdminPackageRestroTableCell.identifier, bundle: nil), forCellReuseIdentifier: AdminPackageRestroTableCell.identifier)
    }

    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
}
extension AdminPackageRestroVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return restroList?.restaurants.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let obj = restroList?.restaurants[indexPath.row]
        let cell = restaurantTableView.dequeueReusableCell(withIdentifier: "AdminPackageRestroTableCell", for: indexPath) as! AdminPackageRestroTableCell
        cell.lblRestroName.text = obj?.restData?.resName
        cell.lblMigrate.isHidden = !(obj?.isMigrate ?? false)
        if obj?.suspended == true{
            cell.lblSuspended.isHidden = false
            cell.verticalSpaceDottedLine.constant = 16
        }else{
            cell.lblSuspended.isHidden = true
            cell.verticalSpaceDottedLine.constant = -25
        }
        if let timestamp = obj?.startDate {
            let date = Date(timeIntervalSince1970: TimeInterval(timestamp) / 1000) // Convert to seconds
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "dd MMM, yyyy" // Desired format
            dateFormatter.locale = Locale(identifier: "en_US_POSIX") // Use a consistent locale for formatting
            let formattedDate = dateFormatter.string(from: date)
            cell.lblStartDate.text = formattedDate
        }
        cell.viewDetailCallBack = {
            let vc = ViewOrderDetailVC.instantiate(fromAppStoryboard: .FoodPackage)
            vc.orderId = self.orderId
            vc.restroId = obj?._id
            self.navigationController?.pushViewController(vc, animated: true)
        }
        return cell
    }
}

//MARK: API Integration
extension AdminPackageRestroVC{
    private func getRestroListApi(orderId: String) {
        WebService.sharedInstance.getadminPackageOrderRestaurantsList(orderId: orderId){ list in
            self.restroList = list
            self.restaurantTableView.reloadData()
        }
    }
}
