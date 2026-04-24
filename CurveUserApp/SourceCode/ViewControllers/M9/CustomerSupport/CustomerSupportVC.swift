//
//  CustomerSupportVC.swift
//  CurveUserApp
//
//  Created by Mohd Faizan on 14/11/25.
//

import UIKit

class CustomerSupportVC: UIViewController {
    @IBOutlet weak var customerSupportTableView: UITableView!
    var customerSupportList:[CustomerSupportList] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setDelegates()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        getCustomerSupportApi()
    }
    
    func setDelegates(){
        customerSupportTableView.delegate = self
        customerSupportTableView.dataSource = self
        customerSupportTableView.register(UINib(nibName:CustomerSupportTableCell.identifier, bundle:nil), forCellReuseIdentifier:CustomerSupportTableCell.identifier)
        customerSupportTableView.showsVerticalScrollIndicator = false
    }

    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated:true)
    }
    
    @IBAction func btnTapAddTicket(_ sender: UIButton) {
        let vc = RaiseComplaintVC.instantiate(fromAppStoryboard:.Home)
        self.navigationController?.pushViewController(vc, animated:true)
    }
    
}

extension CustomerSupportVC:UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return  customerSupportList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let obj = customerSupportList[indexPath.row]
        let cell = customerSupportTableView.dequeueReusableCell(withIdentifier:"CustomerSupportTableCell", for:indexPath) as!CustomerSupportTableCell
        cell.lblTicketID.text = obj.ticketId
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM yyyy, hh:mm a"
        formatter.timeZone = TimeZone.current

        let timestamp: Double = Double(obj.createdAt ?? 0)
        let date = Date(timeIntervalSince1970: timestamp / 1000)

        let dateString = formatter.string(from: date)
        print(dateString)
        cell.lblDate.text = "\(dateString)"
        cell.lblDiscription.text = obj.query
        
        if obj.supportStatus == 1{
            cell.lblStatus.text = "Pending"
            cell.lblStatus.textColor = UIColor(hexString:"#FFCC00")
            cell.viewStatus.backgroundColor = UIColor(hexString:"#FFF8DE")
        }else if obj.supportStatus == 2{
            cell.lblStatus.text = "Resolved"
            cell.lblStatus.textColor = UIColor(hexString:"#0C8D02")
            cell.viewStatus.backgroundColor = UIColor(hexString:"#E7FFE5")
        }else{
            cell.lblStatus.text = "Rejected"
            cell.lblStatus.textColor = .red
            cell.viewStatus.backgroundColor = #colorLiteral(red: 1, green: 0.1491314173, blue: 0, alpha: 0.5252539866)
        }
       
        if obj.item == 1{
            cell.lblServiceType.text = "Food Order"
        }else if obj.item  == 2{
            cell.lblServiceType.text = "Food Package"
        }else if obj.item == 3{
            cell.lblServiceType.text = "Gym Package"
        }else{
            cell.lblServiceType.text = "Supplement Order"
        }
        
        return cell
        
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
}

extension CustomerSupportVC{
    func getCustomerSupportApi(){
        WebService.sharedInstance.getCustomerSupportList(service:1) { user in
            self.customerSupportList = user.list ?? []
            self.customerSupportTableView.reloadData()
        }
    }
}
