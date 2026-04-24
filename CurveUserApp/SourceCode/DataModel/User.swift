//
//  User.swift
//  CurveUserApp
//
//  Created by fluper on 01/05/24.
//

import Foundation

struct User: Codable {
    enum ValidationView {
        case MobileNumber, Profile, Login, none
    }
    let location: Location?
    let Id: String?
    let countryCode: String?
    let fullName: String?
    let profileImage: String?
    let mobileNumber: String?
    let gender: Int?
    let height: Double?
    let weight: Double?
    let isMobileVerified: Bool?
    let isProfileCompleted: Bool?
    let otp: Int?
    let isBlocked: Bool?
    let isDeleted: Bool?
    let deviceType: Int?
    let deviceToken: String?
    let accessToken: String?
    let isLogin: Bool?
    let lastLogin: Int?
    let createdAt: Int?
    let updatedAt: Int?
    let dob: String
    
    private enum CodingKeys: String, CodingKey {
        case location = "location"
        case Id = "_id"
        case countryCode = "countryCode"
        case fullName = "fullName"
        case profileImage = "profileImage"
        case mobileNumber = "mobileNumber"
        case gender = "gender"
        case height = "height"
        case weight = "weight"
        case isMobileVerified = "isMobileVerified"
        case isProfileCompleted = "isProfileCompleted"
        case otp = "otp"
        case isLogin = "isLogin"
        case isBlocked = "isBlocked"
        case isDeleted = "isDeleted"
        case deviceType = "deviceType"
        case deviceToken = "deviceToken"
        case accessToken = "accessToken"
        case lastLogin = "lastLogin"
        case createdAt = "createdAt"
        case updatedAt = "updatedAt"
        case dob = "dob"
    }
    
    
    func validateData() -> ValidationView {
        if self.isMobileVerified == false {
            return .MobileNumber
        } else if self.isProfileCompleted == false {
            return .Profile
        }else if self.isLogin == false {
            return .Profile
        }
        else {
            return .none
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(location, forKey: .location)
        try container.encodeIfPresent(Id, forKey: .Id)
        try container.encodeIfPresent(fullName, forKey: .fullName)
        try container.encodeIfPresent(profileImage, forKey: .profileImage)
        try container.encodeIfPresent(countryCode, forKey: .countryCode)
        try container.encodeIfPresent(mobileNumber, forKey: .mobileNumber)
        try container.encodeIfPresent(gender, forKey: .gender)
        try container.encodeIfPresent(height, forKey: .height)
        try container.encodeIfPresent(weight, forKey: .weight)
        try container.encodeIfPresent(isMobileVerified, forKey: .isMobileVerified)
        try container.encodeIfPresent(isProfileCompleted, forKey: .isProfileCompleted)
        try container.encodeIfPresent(isLogin, forKey: .isLogin)
        try container.encodeIfPresent(otp, forKey: .otp)
        try container.encodeIfPresent(isBlocked, forKey: .isBlocked)
        try container.encodeIfPresent(isDeleted, forKey: .isDeleted)
        try container.encodeIfPresent(deviceType, forKey: .deviceType)
        try container.encodeIfPresent(deviceToken, forKey: .deviceToken)
        try container.encodeIfPresent(accessToken, forKey: .accessToken)
        try container.encodeIfPresent(lastLogin, forKey: .lastLogin)
        try container.encodeIfPresent(createdAt, forKey: .createdAt)
        try container.encodeIfPresent(updatedAt, forKey: .updatedAt)
        try container.encodeIfPresent(dob, forKey: .dob)
    }
    
}
struct Location: Codable {
    let type: String?
    let coordinates: [Double]?
    
    private enum CodingKeys: String, CodingKey {
        case type = "type"
        case coordinates = "coordinates"
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(type, forKey: .type)
        try container.encodeIfPresent(coordinates, forKey: .coordinates)
    }
    
}

struct LoginModel: Codable {
    
    let accessToken: String?
    let countryCode: String?
    let mobileNumber: Int?
    
    private enum CodingKeys: String, CodingKey {
        case accessToken = "accessToken"
        case countryCode = "countryCode"
        case mobileNumber = "mobileNumber"
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(accessToken, forKey: .accessToken)
        try container.encodeIfPresent(countryCode, forKey: .countryCode)
        try container.encodeIfPresent(mobileNumber, forKey: .mobileNumber)
    }
}

struct ResendOtpModel: Codable {
    
    let accessToken: String?
    
    private enum CodingKeys: String, CodingKey {
        case accessToken = "accessToken"
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(accessToken, forKey: .accessToken)
    }
    
}
