//
//  RestaurantPackageModel.swift
//  CurveUserApp
//
//  Created by fluper on 24/10/24.
//

import Foundation
struct RestaurantPackageDataModel :Decodable{
    var _id:String?
    var packageId:String?
    var restId:String?
    var name:String?
    var goal:Int?
    var categories: [CategoriesDataModel] = []
    var durations:[DurationsDataModel]?
    var description:String?
    var termsAndCondition:String?
    var status:Bool?
    var isWeeklyEnable: Bool? = false
    var isMonthlyEnable: Bool? = false
}

struct CategoriesDataModel :Decodable{
    var _id:String?
    var category:String?
    var totalItems: [TotalItemsDataModel]?
}

struct TotalItemsDataModel :Decodable{
    var itemName:String?
    var calories:String?
    var carbs: String?
    var fat: String?
    var protein: String?
    var price: Double?
    var description: String?
    var type: Int?
    var image: String?
    var _id: String?
    
}

struct DurationsDataModel :Decodable{
    var duration:Int?
    var packagePrice:Double?
    var _id:String?
}

struct AddToCartRestroPackageModel :Decodable{
    var userId:String?
    var restId:String?
    var packageId:String?
    var duration:Int?
    var amount:Double?
    var status:Int?
    var _id:String?
    var __v:Int?
    var adminPackageId:String?
}

struct RestroPackageCartListModel :Decodable{
    var _id:String?
    var userId:String?
    var restaurant:RestaurantListModel?
    var packageId:String?
    var amount:Double?
    var status:Int?
    var adminPackageId:String?
    var packageName:String?
}

struct caloryModel: Decodable{
    var caloricIntake:Double?
    var goal:String?
    var totalPackages:Int?
}
