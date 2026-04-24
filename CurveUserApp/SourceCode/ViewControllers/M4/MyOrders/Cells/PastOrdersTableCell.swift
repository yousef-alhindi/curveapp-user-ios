//
//  PastOrdersTableCell.swift
//  CurveUserApp
//
//  Created by fluper on 16/09/24.
//

import UIKit
import Cosmos

class PastOrdersTableCell: UITableViewCell {

    @IBOutlet weak var btnRateOrder: UIButton!
    @IBOutlet weak var btnViewOrder: UIButton!
    @IBOutlet weak var lblOrderStauts: UILabel!
    @IBOutlet weak var lblRestroName: UILabel!
    @IBOutlet weak var lblTotalItems: UILabel!
    @IBOutlet weak var lblDateTime: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var viewRating: CosmosView!
    @IBOutlet weak var lblOrderId: UILabel!
    
    var rateOrderCallBack:(() -> ())?
    var viewOrderCallBack:(() -> ())?
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }
    
    @IBAction func btnTapRateOrder(_ sender: UIButton) {
        self.rateOrderCallBack?()
    }
    
    @IBAction func btnTapViewOrder(_ sender: UIButton) {
        self.viewOrderCallBack?()
    }
}
