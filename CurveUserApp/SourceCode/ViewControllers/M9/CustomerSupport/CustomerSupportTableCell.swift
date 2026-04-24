//
//  CustomerSupportTableCell.swift
//  CurveUserApp
//
//  Created by Mohd Faizan on 14/11/25.
//

import UIKit

class CustomerSupportTableCell: UITableViewCell {
    @IBOutlet weak var lblTicketID: UILabel!
    @IBOutlet weak var lblStatus: UILabel!
    @IBOutlet weak var lblDate: UILabel!
    @IBOutlet weak var lblServiceType: UILabel!
    @IBOutlet weak var lblDiscription: UILabel!
    @IBOutlet weak var viewStatus: CustomView!
    @IBOutlet weak var viewTicket: CustomView!{
        didSet{
            viewTicket.layer.cornerRadius = 14
            viewTicket.layer.maskedCorners = [.layerMinXMinYCorner,.layerMaxXMinYCorner]
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
   
}
