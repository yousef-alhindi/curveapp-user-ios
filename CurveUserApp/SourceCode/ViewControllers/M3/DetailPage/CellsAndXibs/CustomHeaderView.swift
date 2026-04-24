//
//  CustomHeaderView.swift
//  CurveUserApp
//
//  Created by fluper on 23/05/24.
//

import UIKit
protocol CustomHeaderViewDelegate: AnyObject {
    func didTapAllRestaurants()
}
class CustomHeaderView: UITableViewHeaderFooterView {

    @IBOutlet weak var sectionHeaderLabel: UILabel!
    @IBOutlet weak var viewHeader: UIView!
    
    weak var delegate: CustomHeaderViewDelegate?
    
    
    @IBAction func BtnTapAllRestaurant(_ sender: UIButton) {
        delegate?.didTapAllRestaurants()
    }
}



