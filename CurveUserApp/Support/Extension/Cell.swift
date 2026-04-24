//
//  Cell.swift
//  OnRoadsUser
//
//  Created by Meet Goti on 26/12/23.
//

import Foundation
import UIKit
extension UITableViewCell {
    static var identifier:String {
        return String(describing:self)
    }
    
    static var nib:UINib {
        return UINib(nibName: self.identifier, bundle: nil)
    }
}


extension UICollectionViewCell {
    static var identifier:String {
        return String(describing:self)
    }
    
    static var nib:UINib {
        return UINib(nibName: self.identifier, bundle: nil)
    }
}
