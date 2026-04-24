//
//  SupplementDataModel.swift
//  CurveUserApp
//
//  Created by fluper on 31/12/24.
//

import Foundation

struct AllSupplementCategoryDataModel: Decodable{
    var _id:String?
    var categoryName:String?
    var description:String?
    var status:Int?
    var position:Int?
    var supplementSellers:[supplementSellersModel]?
    var banners:[BannerListModel]?
}

struct supplementSellersModel: Decodable{
    var _id:String?
    var name:String?
    var location:Location?
    var addressDetails:addressDetailsModel?
    var active:Bool?
    var supplementStatus:Int?
    var distance:Double?
    var distanceInKm:Double?
    var deliveryAmount:Double?
    var deliveryEstimatedTime:String?
    var freeDeliveryAmount:Double?
    var isWishlist:Bool?
    var documents:documentModel?
}

struct supplementBundleModel: Decodable{
    var _id:String?
    var supplementSeller:String?
    var name:String?
    var price:Double?
    var gender:String?
    var type:String?
    var description:String?
    var image:String?
    var products:[productsModel]?
    var quantity:Int?
    var bundleCartId:String?
}

struct productsModel: Decodable{
    var _id:String?
    var stockId:String?
    var data:bundleDataModel?
}

struct supplementProductModel: Decodable{
    var _id:String?
    var supplementSeller:String?
    var type:String?
    var name:String?
    var brandName:String?
    var stock:[stockModel]?
    var description:String?
    var images: [String]?   // ✅ change to images
        var quantity: Int?
        
        enum CodingKeys: String, CodingKey {
            case _id
            case supplementSeller
            case type
            case name
            case brandName
            case stock
            case description
            case images      // ✅ map correctly
            case quantity
        }
}

struct stockModel: Decodable{
    var _id:String?
    var size:Int?
    var quantity:Int?
    var mrp:Double?
    var sellingPrice:Double?
    var addedQuantity:Int?
    var cartStockId:String?
}

struct supplementBundleDetailModel: Decodable{
    var _id:String?
    var name:String?
    var price:Double?
    var products:[productsModel]?
    var description:String?
    var image:String?
    var quantity:Int?
}

struct bundleDataModel: Decodable{
    var _id:String?
    var name:String?
    var brandName:String?
    var stock:stockModel?
    var description:String?
    var images:[String]?
}


struct AddToCartSupplementProductModel: Decodable{
    var _id:String?
    var userId:String?
    var supplementSeller:String?
    var stock:[itemModel]?
    var status:Int?
    var amount:Double?
    var deliveryOption:Int?
    var __v:Int?
}

struct itemModel: Decodable{
    var _id:String?
    var itemId:String?
    var stockId:String?
    var quantity:Int?
    var amount:Double?
}

struct summarySellerCartViewModel: Decodable{
    var _id:String?
    var supplementSellerId:String?
    var totalItems:Int?
    var totalAmount:Double?
}

struct multiCartListModel: Decodable{
    var _id:String?
    var supplementSeller:supplementSellersModel?
    var items:[itemModel]?
    var amount:Double?
    var quantity:Int?
}

struct supplementSingleCartListModel: Decodable{
    var _id:String?
    var supplementSeller:supplementSellersModel?
    var supplements:[supplementsModel]?
    var bundles:[bundlesCartDataModel]?
    var totalAmount:Double?
}

struct bundlesCartDataModel:Decodable{
    var _id:String?
    var bundleId:String?
    var quantity:Int?
    var amount:Double?
    var data:supplementBundleModel?
}

struct supplementsModel: Decodable{
    var _id:String?
    var itemId:String?
    var stockId:String?
    var quantity:Int?
    var amount:Double?
    var data:bundleDataModel?
}


struct supplementsOrderedItemModel: Decodable{
    var _id:String?
    var name:String?
    var isSelected:Bool? = false
    var rating:Double? = 0
    var review:String? = ""
}
