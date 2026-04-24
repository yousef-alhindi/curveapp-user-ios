//
//  BannerDataModel.swift
//  CurveUserApp
//
//  Created by fluper on 06/05/24.
//

import Foundation
struct Banner : Decodable {
    var _id:String?
    var name:String?
    var image:String?
    var service:String?
    var percentage:String?
    var colorCode:String?
    var offerRef: BannerOfferData?
    @DateValue<TimestampStrategy> var updatedAt:Date
}

struct BannerOfferData : Decodable {
    var percentDiscountValue:Int?
    var flatDiscountValue: Int?
    var _id, termAndCondition :String?
    var bogoValues: BuyOneGetOneValuesData?
    var eligibityCriteria:Int?
}

struct BuyOneGetOneValuesData : Decodable {
    var buy:Int?
    var get: Int?
}
