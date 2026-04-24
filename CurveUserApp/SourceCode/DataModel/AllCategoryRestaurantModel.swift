//
//  AllCategoryRestaurantModel.swift
//  CurveUserApp
//
//  Created by fluper on 31/07/24.
//

import Foundation

struct AllCategoryRestaurantModel : Decodable {
    var _id:String?
    var categoryName:String?
    var description: String?
    var status: Int?
    var service:String?
    var sectionType:Int?
    var logicType:Int?
    var joiningFeeType:Int?
    var joinFee: Int?
    var position: Int?
    var restaurants: [RestaurantListModel]?
    var banners: [BannerListModel]?
}

struct RestaurantListModel : Decodable {
    var _id:String?
    var resName:String?
    var isDelivery: Bool?
    var isPickUp: Bool?
    var addressDetails: addressDetailsModel?
    var resCategory: [RestauranCategorytListModel]?
    var distanceInKm: Double?
    var isWishlist: Bool?
    var deliveryAmount:Double?
    var deliveryEstimatedTime:String?
    var freeDeliveryAmount:Double?
    var location:Location?
    var active:Bool?
    var colorCode: String?
    var documents:documentModel?
}

struct RestauranCategorytListModel : Decodable {
    var _id:String?
    var resCategory:String?
    var status: Bool?
    var isDeleted: Bool?
    var cuisineName:String?
}

struct BannerListModel : Decodable {
    var _id:String?
    var name:String?
    var bannerType: Int?
    var offerRef: BannerOfferData?
    var service: String?
    var image: String?
    var colorCode:String?
}
