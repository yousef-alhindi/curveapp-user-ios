//
//  AddToCartModel.swift
//  CurveUserApp
//
//  Created by LoveKush Yadav on 25/05/24.
//

import Foundation

struct addToCartDataModel : Decodable {
    var _id:String?
    var restId:String?
    var userId: String?
    var status: Int?
    var amount: Double?
    var items: [itemsDataModel] = []
}

struct itemsDataModel : Decodable {
    var _id:String?
    var itemId:String?
    var quantity: Int?
    var customize:[String]?
    var instructions:String?
}

struct GetCartListModel : Decodable {
    var cart: cartDataModel?
    var Total: totalDetailModel?
}

struct cartDataModel : Decodable {
    var _id:String?
    var resName:String?
    var products: [productListModel] = []
}

struct productListModel : Decodable {
    var itemId:String?
    var price:Double?
    var quantity: Int?
    var name:String?
    var image:String?
}

struct totalDetailModel : Decodable {
    var totalAmount:Double?
    var minOrderToFree: Double?
    var deliveryCharge:Double?
    var amountToPay:Double?
}
