//
//  GetOrderDataModel.swift
//  CurveUserApp
//
//  Created by fluper on 30/09/24.
//

import Foundation
struct GetOrderModel : Decodable {
    var _id:String?
    var userId:String?
    var restaurentCartId:restaurentCartIdModel?
    var addressId:addressIdModel?
    var orderId: String?
    var orderType:Int?
    var scheduledDate:String?
    var totalItemAmount:Double?
    var deliveryAmount:Int?
    var totalAmount: Double?
    var discountedAmount:Double?
    var promoCodeId:String?
    var paymentMethod:Int?
    var paymentId:String?
    var anySuggestion:String?
    var status:Int?
    var cancellationReason:String?
    var createdAt:Int?
    var __v:Int?
    var restaurant:RestaurantListModel?
    var rating:RatingModel?
    
    var supplementCartId:supplementCartIdModel?
    var SupplementSeller:supplementSellersModel?
    var orderRating:RatingSupplementModel?
}

struct restaurentCartIdModel : Decodable {
    var _id:String?
    var userId:String?
    var restId:String?
    var items:[GetItemModel]?
    var amount:Double?
    var status:Int?
}

struct restaurentCartIdModel1 : Decodable {
    var _id:String?
    var userId:String?
    var restId:restIdModel?
    var items:[itemOrderDetailModel]?
    var amount:Double?
    var status:Int?
}


struct GetItemModel : Decodable {
    var _id:String?
    var itemId:String?
    var quantity:Int?
    var amount:Double?
    var instructions:String?
    var isCustomize:Bool?
    var customize:[String]?
}

struct addressIdModel : Decodable {
    var _id:String?
    var itemId:String?
    var location:Location?
    var address:String?
    var houseNo:String?
    var buildingName:String?
    var landmarkName:String?
    var addressLabel:Int?
    var remark:String?
    var isDeleted:Bool?
    var createdAt:Int?
    var updatedAt:Int?
    var __v:Int?
}


struct GetOrderDetailModel : Decodable {
    var _id:String?
    var userId:userIdModel?
    var restaurentCartId:restaurentCartIdModel1?
    var addressId:addressIdModel1?
    var orderId: String?
    var orderType:Int?
    var scheduledDate:String?
    var totalItemAmount:Double?
    var deliveryAmount:Int?
    var totalAmount: Double?
    var discountedAmount:Double?
    var promoCodeId:String?
    var paymentMethod:Int?
    var paymentId:String?
    var anySuggestion:String?
    var status:Int?
    var cancellationReason:String?
    var __v:Int?
    var createdAt:Int?
    var rating:RatingModel?
    var deliveryData:deliveryDataModel?
    
    var supplementCartId:supplementCartIdOrderDetailModel?
    var orderRating:RatingSupplementDetailModel?
}

struct deliveryDataModel : Decodable{
    var _id:String?
    var orderId:String?
    var deliveryBoyId:deliveryBoyData?
    var pickupTime:Int?
    var deliveryBoyRating:Double?
}

struct deliveryBoyData : Decodable{
    var location:Location?
    var rating:Double?
    var _id:String?
    var countryCode:String?
    var mobileNumber:String?
    var profileImage:String?
    var name:String?
}

struct userIdModel : Decodable{
    var location:Location?
    var _id:String?
}

struct addressIdModel1 : Decodable {
    var location:Location?
    var _id:String?
    var userId:String?
    var address:String?
    var houseNo:String?
    var buildingName:String?
    var landmarkName:String?
    var addressLabel:Int?
    var remark:String?
    var isDeleted:Bool?
}

struct restaurentCartId1 : Decodable{
    var deliveryOption:Int?
    var _id:String?
    var userId:String?
    var items:[itemOrderDetailModel]?
    var amount:Double?
    var isDeleted:Bool?
    var status:Int?
}

struct restIdModel :Decodable{
    var location:Location?
    var addressDetails:addressDetailsModel?
    var resName:String?
    var _id:String?
}

struct itemOrderDetailModel :Decodable{
    var quantity:Int?
    var amount:Double?
    var instructions:String?
    var _id:String?
    var itemId:itemIdModel?
}

struct itemIdModel :Decodable{
    var _id:String?
    var name:String?
    var images:[String]?
    var stock:stockModel?
}

struct supplementCartIdModel : Decodable {
    var _id:String?
    var userId:String?
    var supplementSeller:String?
    var bundles:[GetBundlesModel]?
    var amount:Double?
    var status:Int?
    var deliveryOption:Int?
    var items:[itemModel]?
}

struct GetBundlesModel : Decodable {
    var _id:String?
    var bundleId:String?
    var quantity:Int?
    var amount:Double?
}

struct supplementCartIdOrderDetailModel : Decodable {
    var _id:String?
    var userId:String?
    var supplementSeller:supplementSellersModel?
    var bundles:[bundlesModel]?
    var amount:Double?
    var status:Int?
    var deliveryOption:Int?
    var items:[itemOrderDetailModel]?
}

struct bundlesModel : Decodable {
    var _id:String?
    var bundleId:GetBundlesIdModel?
    var quantity:Int?
    var amount:Double?
}

struct GetBundlesIdModel : Decodable {
    var _id:String?
    var supplementSeller:String?
    var name:String?
    var price:Double?
    var gender:String?
    var type:String?
    var products:[productsModel]?
    var description:String?
    var image:String?
}


