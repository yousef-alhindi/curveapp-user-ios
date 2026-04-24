//
//  PhysicalActivityTableCell.swift
//  CurveUserApp


import UIKit

class PhysicalActivityTableCell: UITableViewCell {

    @IBOutlet weak var physicalActivityImage: UIImageView!
    @IBOutlet weak var physicalActivityLabel: UILabel!
    @IBOutlet weak var physicalActivityView: CustomView!
    
    override func awakeFromNib() {
        super.awakeFromNib()

    }
}
