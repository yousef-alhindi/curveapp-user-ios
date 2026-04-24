//
//  Bundle.swift
//  ChorApp
//
//  Created by Navanindra Vats on 07/12/23.
//

import Foundation

extension Bundle {
    ///Application Name
    var ApplicationName: String? {
        return infoDictionary?["CBBundleDisplayName"] as? String
    }
    
    ///Release Version Number
    var releaseVersionNumber: String? {
        return infoDictionary?["CFBundleShortVersionString"] as? String
    }
    
    ///Build Version Number
    var buildVersionNumber: String? {
        return infoDictionary?["CFBundleVersion"] as? String
    }
}
