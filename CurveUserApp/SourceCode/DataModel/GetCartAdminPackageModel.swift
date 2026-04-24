//
//  GetCartAdminPackageModel.swift
//  CurveUserApp
//
//  Created by shweta singh on 04/11/24.
//

import Foundation

struct GetSingleCartAdminPackageModel : Decodable{
    var _id:String?
    var userId:String?
    var totalAmount:Double?
    var status:Int?
    var restaurants: [PackageRestaurantModel]?
    var packageId: PackageIdModel?
}

struct PackageRestaurantModel : Decodable{
    var _id:RestaurantIDModel?
    var amount:Double?
    
}
struct RestaurantIDModel : Decodable{
    var _id:String?
    var resName:String?
}

struct PackageIdModel : Decodable{
    var _id:String?
    var packageId:String?
    var goal:Int?
    var duration:Int?
    var price:Double?
    var termAndCondition:String?
    var name:String?
    var description:String?
    var image:String?
    var upTo:Int?
}

struct GetCartAdminPackageModel : Decodable{
    var _id:String?
    var userId:String?
    var totalAmount:Double?
    var status:Int?
    var restaurants: [AdminAddrestaurantsModel]?
    var totalRestaurants:Int?
    var adminPackage:AdminPackageModel?
}

struct AdminPackageModel : Decodable{
    var _id:String?
    var packageId:String?
    var name:String?
    var price:Double?
    var image:String?
}
