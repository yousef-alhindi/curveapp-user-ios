//
//  FeaturedListModel.swift
//  CurveUserApp
//
//  Created by fluper on 23/05/24.
//

import Foundation
struct FeaturedDataModel : Decodable {
    var location: Location?
    var _id:String?
    var resName:String?
    var distance: Double?
    var resCatName: String?
    var addressDetails: addressDetailsModel?
}

struct DetailPageDataModel : Decodable {
    var data: DetailPageModel?
}

struct DetailPageModel : Decodable {
    var location: Location?
    var _id:String?
    var resName:String?
    var isPickUp:Bool?
    var distance: Double?
    var resCatName: String?
    var deliveryCharge:Double?
    var minOrderToFree:Double?
    var colorCode:String?
    var isWishlist: Bool?
    var addressDetails: addressDetailsModel?
    var resCategory: [RestauranCategorytListModel]?
    var documents: documentModel?
    var deliveryAmount:Double?
    var freeDeliveryAmount:Double?
    var deliveryEstimatedTime:String?
    var isDelivery:Bool?
    var active:Bool?
}

struct documentModel : Decodable{
    var openingTime:String?
    var closingTime:String?
    var workingDays: [String]?
}

struct OfferListBannerModel : Decodable {
    var _id:String?
    var name:String?
    var code:String?
    var joinFee:Int?
    var service: String?
    var amount: Int?
}

struct suggestedItemsModel : Decodable {
    var nutrition:nutritionModel?
    var _id:String?
    var restId:String?
    var resCategoryId:String?
    var name:String?
    var itemType: Int?
    var image: String?
    var description: String?
    var price: Double?
    var quantity:Int?
    var itemId:String?
}
