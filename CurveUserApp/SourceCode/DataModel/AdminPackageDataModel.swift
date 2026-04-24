//
//  AdminPackageDataModel.swift
//  CurveUserApp
//
//  Created by fluper on 25/10/24.
//

import Foundation
struct AdminPackageDataModel :Decodable{
    var _id:String?
    var goal:Int?
    var duration:Int?
    var price:Double?
    var termAndCondition:String?
    var name:String?
    var description:String?
    var isDeleted:Bool?
    var upTo:Int?
    var packageId:String?
    var image:String?
    var totalRestaurants:Int?
}


struct AdminPackageCategoryModel :Decodable{
    var _id:String?
    var packageId:String?
    var goal:Int?
    var duration:Int?
    var price:Double?
    var termAndCondition:String?
    var restaurants:restaurantsModel?
    var name:String?
    var description:String?
    var isDeleted:Bool?
    var upTo:Int?
    var image:String?
    var totalRestaurants:Int?
}

struct restaurantsModel : Decodable{
    var _id:String
    var categories:[CategoriesDataModel] = []
}

struct AdminPackageAddToCartModel : Decodable{
    var userId:String?
   // var restaurants: [AdminAddrestaurantsModel] = []
    var packageId:String?
    var totalAmount:Double?
    var _id:String?
    var status:Int?
}

struct AdminAddrestaurantsModel : Decodable{
    var _id:String?
    var amount:Double?
    var startDate:Int?
}
