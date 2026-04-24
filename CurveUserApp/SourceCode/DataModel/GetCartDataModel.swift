//
//  GetCartDataModel.swift
//  CurveUserApp
//
//  Created by fluper on 02/09/24.
//

import Foundation

struct GetCartRestaurantModel : Decodable {
    var _id:String?
    var restId: String?
    var restName:String?
    var totalAmount:Double?
    var totalItems:Int?
}

struct GetAllCartListModel: Decodable {
    let id, userID: String?
    let restaurant: RestaurantListModel?
    var items: [Item] = []
    let amount:Double?
    let status: Int?
    let colorCode: String?

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case userID = "userId"
        case restaurant, items, amount, status, colorCode
    }
}

struct Item: Decodable {
    let _id: String?
    let itemID: String?
    let quantity: Int?
    let instructions: String?
    let amount:Double?
    let itemDetails: MenuModel?
    let customize: [String]
    let customizeDetails: [CustomizationListModel]?

    enum CodingKeys: String, CodingKey {
        case itemID = "itemId"
        case _id = "_id"
        case instructions = "instructions"
        case amount
        case quantity, itemDetails, customize, customizeDetails
    }
}
