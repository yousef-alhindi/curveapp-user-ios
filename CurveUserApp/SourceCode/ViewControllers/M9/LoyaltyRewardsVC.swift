//
//  LoyaltyRewardsVC.swift
//  CurveUserApp
//
//  Created by fluper on 14/11/25.
//

import UIKit

class LoyaltyRewardsVC: UIViewController {

    @IBOutlet weak var lblPoints: UILabel!
    @IBOutlet weak var rewardsTableView: TableViewDynamicHeight!
    
    lazy private var viewModel = LoyaltyRewardVM(hostVC: self)
    var loyaltyData: LoyaltyModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        registerXib()
        viewModel.getLoyalty()
    }
    
    func registerXib() {
        rewardsTableView.delegate = self
        rewardsTableView.dataSource = self
        rewardsTableView.register(UINib(nibName: "LoyaltyRewardsTableCell", bundle: nil), forCellReuseIdentifier: "LoyaltyRewardsTableCell")
    }
    
    func setData() {
        lblPoints.text = "\(loyaltyData?.totalCreditSum ?? 0.0) Points"
        rewardsTableView.reloadData()
    }
    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
}

extension LoyaltyRewardsVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return loyaltyData?.orders?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "LoyaltyRewardsTableCell", for: indexPath) as! LoyaltyRewardsTableCell
        if let data = loyaltyData?.orders?[indexPath.row] {
            
            cell.lblOrderId.text = "#\(data.orderID ?? "-")"
            
            if let credit = data.creditValue {
                cell.viewCredit.backgroundColor = UIColor(hex: "#E7FFE5")
                cell.lblCredit.textColor = UIColor(hex: "#0C8D02")
                cell.lblCredit.text = "\(credit)"
                cell.lblCreditPoints.text = "\(credit)"
            } else if let debit = data.debitValue {
                cell.viewCredit.backgroundColor = UIColor(hex: "#FFE8E6")
                cell.lblCredit.textColor = UIColor(hex: "#EA4335")
                cell.lblCredit.text = "\(debit)"
                cell.lblCreditPoints.text = "\(debit)"
            }
            
            if let timestamp = data.createdAt {
                let date = Date(timeIntervalSince1970: TimeInterval(timestamp))
                let formatter = DateFormatter()
                formatter.dateFormat = "dd MMM yyyy, hh a"
                formatter.amSymbol = "AM"
                formatter.pmSymbol = "PM"
                cell.lblDateTime.text = formatter.string(from: date)
            }
        }
        return cell
    }
    
    
    
}
