//
//  BaseViewModel.swift
//  ChorApp
//
//  Created by Navanindra Vats on 05/12/23.
//

import Foundation

class BaseViewModel {
    enum LoaderEvent {
        case loading
        case stopLoading
        case dataLoaded(String?)
        case ErrorLoading(String)
    }
    
    public var brokenRules: [BrokenRule] = [BrokenRule]()
    
    public func getPrintableErrors() -> String {
        var error = ""
        brokenRules.forEach { rule in
            error += "\(rule.message)"
            error += "\n"
        }
        return error.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

//protocol ValidationViewModel {
//    var brokenRules: [BrokenRule] { get set }
//    var isValid: Bool { mutating get }
//}

struct BrokenRule {
    var propertyName: String
    var message: String
}
