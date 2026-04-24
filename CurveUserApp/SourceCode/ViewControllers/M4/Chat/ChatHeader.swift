//
//  ChatHeader.swift
//  LicoTexUserApp
//
//  Created by fluper on 24/07/24.
//

import Foundation
//
//  ChatSectionHeader.swift
//  OnRoadsUser
//
//  Created by Meet Goti on 09/04/24.
//

import UIKit

class ChatSectionHeader: UIView {
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.setUpUi()
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        self.setUpUi()
    }
    
    weak var lblHeaderTitle:UILabel?
    
    private func setUpUi() {
        let headerLabel = UILabel()
       // headerLabel.font = AppFonts.Segoe UI.withSize(14.0)
        headerLabel.textColor = UIColor(hexString: "#3B3B3B")
        self.addSubview(headerLabel)
        headerLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            headerLabel.centerXAnchor.constraint(equalTo: self.centerXAnchor),
            headerLabel.centerYAnchor.constraint(equalTo: self.centerYAnchor),
        ])
        self.lblHeaderTitle = headerLabel
    
    }
    
    func setUpTitle(_ title:String) {
        self.lblHeaderTitle?.text = ""
    }
}
