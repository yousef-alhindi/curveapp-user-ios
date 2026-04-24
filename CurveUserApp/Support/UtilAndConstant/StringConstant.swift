//
//  StringConstant.swift
//  ChorApp
//
//  Created by Navanindra Vats on 05/12/23.
//

import Foundation

enum StringConstant: String {
    ///Misc constant
    case ok                         = "OK"
    
    ///Authentication Flow
    case Male                       = "Male"
    case Female                     = "Female"
    case ratherNotSay               = "Prefer not to say"
    
    func value() -> String {
        return self.rawValue
    }
}

struct AlertTitle {
    static let kOk                = "OK"
    static let kCancel            = "Cancel"
    static let kDone              = "Done"
}

enum AlertConstant: String {
    case none = ""
    
    /// Network validation
    case noInternet                 = "No Internet Connection"
    case noStatusCode               = "No status code found"
    case noResponse                 = "No response data"
    case noDataFound                = "No data found"
    case unableToDecode             = "Unable to decode data"
    case wentWrong                  = "Something went wrong"
    case imageMimeNotSame           = "Mime type and file are not of same data type"
    case videoMimeNotSame           = "Video Mime type and file are not URL"
    case decodingError              = "Failed to decode response"
    case setTokenFatalErr           = "Set token expire code in network support class"
    case sessionExpired             = "Session Expired, Please Login Again"
    
    case FieldRequired              = "Field is required"
    case blockedUser                = "You have been blocked by Admin."
    case deletedUser                = "Your account has been deleted"
    case TermAndCondition           = "Please Accept Terms & Conditions"
    case SelectCountryCode          = "Please Select Country Code"
    case EnterMobileNumber          = "Please enter Mobile Number"
    case CorrectMobileNumber        = "Log in to your account to delete it"
    case EnterValidMobileNumber     = "Mobile Number should be of minimum 7 digits long"
    case ValidOTP                   = "Please Enter 6 Digit Valid OTP"
    case FirstName                  = "Please Enter Your First Name"
    case fullName                   = "Please enter Full Name"
    case validfullName              = "Please enter Valid Name"
    case LastName                   = "Please Enter Your Last Name"
    case Gender                     = "Please select Gender"
    case dobRequired                = "Please select DOB"
    case Height                     = "Please enter Height"
    case validHeight                = "Please enter valid Height"
    case Weight                     = "Please enter Weight"
    case validWeight                = "Please enter Valid Weight"
    case EnterEmailAddress          = "Please Enter Email"
    case EnterValidEmailAddress     = "Please Enter Valid Email"
    case SelectCity                 = "Please Select City"
    case TermsConditions            = "Please accept Terms & Conditions"
    case EnterCardNumber            = "Please Enter Card Number"
    case EnterCVV                   = "Please Enter CVV"
    case DriverRating               = "Please Rate Driver"
    case Restauranttrating          = "Please Rate Restaurant"
    case review                     = "Please write your Review"
    case ticketType                 = "Please Select Ticket Type"
    case order                      = "Please Select Order"
    case describeTicket             = "Please Describe Support Ticket"
    
    case selectAddress             = "Please Select Address"
    case titleAddress              = "Please Enter Address Name"
    case houseNo                   = "Please Enter House Number & Floor"
    case SelectDate                = "Please Select Start Date"
    case SelectTime                = "Please Select Time"
    case addAddress                = "Please Add Address"
    case gymRating                 = "Please Rate Gym"
    
    func value() -> String {
        return self.rawValue
    }
}

struct MatchCharacterConstant {
    static let capitalAlphabet      = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    static let smallAlphabet        = "abcdefghijklmnopqrstuvwxyz"
    static let spacialCharacter     = "@._!#$%^&*()/<>'+,:;=?[]{}|~`-\""
    static let number               = "0123456789"
    static let timing               = number + ":"
    static let cardExpiration       = number + "/"
}
