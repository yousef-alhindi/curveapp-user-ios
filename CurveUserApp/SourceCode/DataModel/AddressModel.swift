//
//  AddressModel.swift
//  CurveUserApp
//
//  Created by fluper on 25/09/24.
//

import Foundation
struct AddressDataModel : Decodable {
    var userId:String?
    var location: Location?
    var address:String?
    var houseNo:String?
    var buildingName:String?
    var landmarkName:String?
    var addressLabel: Int?
    var remark:String?
    var isDeleted:Bool?
    var _id:String?
    var __v:Int?
}


struct PromoCodeDataModel : Decodable {
    var _id:String?
    var offerDetails:PromoCodeOfferDataModel?
}


struct PromoCodeOfferDataModel : Decodable {
    var _id:String?
    var name: String?
    var promoCode:String?
    var isPromoCodeRequired:Bool?
    var joinFee:Int?
    var flatDiscountValue:Int?
    var percentDiscountValue: Int?
    var minimumOrderValue:Int?
    var discountType:Int?
    var bogoValues:BuyOneGetOneValuesData?
    var discountUpto:Int?
    var startDate:String?
    var endDate:String?
    var eligibityCriteria:Int?
    var termAndCondition:String?
}

struct OrderModel : Decodable {
    var userId:String?
    var restaurentCartId:String?
    var supplementCartId:String?
    var addressId: String?
    var scheduledDate:String?
    var orderType:String?
    var deliveryAmount:Double?
    var totalAmount:Double?
    var paymentMethod: String?
    var paymentId:String?
    var anySuggestion:String?
    var status:Int?
    var orderId:String?
}

struct deliveryAmountModel : Decodable {
    var deliveryAmount:Double?
    var estimatedDeliveryTimeInMintutes:Double?
}

struct DiscountAmountModel : Decodable {
    var discount:Double?
}
