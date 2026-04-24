//
//  ApplicationEnumFile.swift
//  ChorApp
//
//  Created by Navanindra Vats on 05/12/23.
//

import Foundation
import UIKit

/// Gender Enum with list and string value
enum Gender: String, Codable {
    case none = ""
    case male = "1"
    case female = "2"
    case ratherNotSay = "3"
    
    static let list = [male, female, ratherNotSay]
    
    func value() -> String? {
        switch self {
        case .none: return nil
        case .male: return StringConstant.Male.value()
        case .female: return StringConstant.Female.value()
        case .ratherNotSay: return StringConstant.ratherNotSay.value()
        }
    }
}

enum AppFonts: String {
    case Inter_Bold = "Inter-Bold"
    case Inter_Light = "Inter-Light"
    case Inter_Medium = "Inter-Medium"
    case Inter_SemiBold = "Inter-SemiBold"
    case Inter_Regular = "Inter-Regular"
    case Inter_Thin = "Inter-Thin"
    case Inter_Black = "Inter-Black"
    
}

extension AppFonts {
    func withSize(_ fontSize: CGFloat) -> UIFont {
        return UIFont(name: self.rawValue, size: fontSize) ?? UIFont.systemFont(ofSize: fontSize)
    }
    
    func defaultSize() -> UIFont {
        return UIFont(name: self.rawValue, size: 12.0) ?? UIFont.systemFont(ofSize: 12.0)
    }
}

extension AppFonts {
    static let titleFont = AppFonts.Inter_SemiBold.withSize(16.0)
    static let fieldTitleFont = AppFonts.Inter_Medium.withSize(12.0)
    static let fieldFont = AppFonts.Inter_Regular.withSize(14.0)
}
