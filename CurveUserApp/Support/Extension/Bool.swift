//
//  Bool.swift
//  Sharekni
//
//  Created by Meet Goti on 28/12/23.
//

import Foundation

extension Bool {
    static func getBool(_ value: Any?) -> Bool {
        guard let boolValue = value as? Bool else {
            let strBool = String.getString(value)
            guard let boolValueOfString = Bool(strBool) else { return false }
            
            return boolValueOfString
        }
        return boolValue
    }
}

