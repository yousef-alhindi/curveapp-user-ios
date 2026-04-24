//
//  MenuListModel.swift
//  CurveUserApp
//
//  Created by fluper on 24/05/24.
//

import Foundation

struct MenuListDataModel : Decodable {
    var _id:String?
    var resCategory: String?
    var menu: [MenuModel]?
}

struct MenuModel : Decodable {
    var _id:String?
    var name:String?
    var nutrition: nutritionModel?
    var itemType: Int?
    var description: String?
    var price: Double?
    var image:String?
    var quantity:Int?
    var itemId:String?
    var customizeItems: [CustomizationListModel]?
}

struct nutritionModel : Decodable {
    var carbs:Int?
    var calories:Int?
    var protein: Int?
    var fat: Int?
}

struct menuCountListModel : Decodable {
    var _id:String?
    var resCategory:String?
    var menuCount: Int?
}

struct CustomizationListModel : Decodable, Equatable {
    var _id:String?
    var menuId:String?
    var name: String?
    var price: Double?
    var status: Bool?
    var isDeleted: Bool?
}
