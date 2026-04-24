//
//  RatingDataModel.swift
//  CurveUserApp
//
//  Created by fluper on 01/10/24.
//

import Foundation
struct RatingModel :Decodable{
    var restId:String?
    var userId:String?
    var star:Double?
    var orderId:String?
    var items:[ratingItemsModel]?
    var review:String?
    var _id:String?
}

struct ratingItemsModel :Decodable{
    var rating:String?
    var _id:String?
    var name:String?
    var itemId:String?
    var review:String?
}

struct ratingItemsIdModel :Decodable{
    var _id:String?
    var name:String?
}

struct RatingSupplementModel :Decodable{
    var supplementSellerId:String?
    var userId:String?
    var orderId:String?
    var sellerRating:Double?
    var sellerReview:String?
    var deliveryRating:Double?
    var deliveryReview:String?
    var itemRatings:[ratingSupplementItemsModel]?
    var _id:String?
}

struct ratingSupplementItemsModel :Decodable{
    var rating:Double?
    var _id:String?
    var itemId:String?
    var review:String?
    var userId:String?
}

struct ratingSupplementItemsDetailModel :Decodable{
    var rating:Double?
    var _id:String?
    var itemId:itemIdDetailModel?
    var review:String?
    var userId:String?
}

struct itemIdDetailModel :Decodable{
    var _id:String?
    var name:String?
}

struct RatingSupplementDetailModel :Decodable{
    var supplementSellerId:String?
    var userId:String?
    var orderId:String?
    var sellerRating:Double?
    var sellerReview:String?
    var deliveryRating:Double?
    var deliveryReview:String?
    var itemRatings:[ratingSupplementItemsDetailModel]?
    var _id:String?
}






