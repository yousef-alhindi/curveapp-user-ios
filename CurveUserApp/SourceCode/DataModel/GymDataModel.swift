//
//  GymDataModel.swift
//  CurveUserApp
//
//  Created by fluper on 27/01/25.
//

import Foundation
struct AllGymCategoryDataModel: Decodable{
    var _id:String?
    var categoryName:String?
    var description:String?
    var status:Int?
    var position:Int?
    var gyms:[gymDataModel]?
    var banners:[BannerListModel]?
}
struct gymDataModel: Decodable{
    var _id:String?
    var name:String?
    var location:Location?
    var addressDetails:addressDetailsModel?
    var active:Bool?
    var gymStatus:Int?
    var gymType:String?
    var colorCode:String?
    var isPickUp:Bool?
    var distance:Double?
    var distanceInKm:Double?
    var deliveryAmount:Double?
    var isWishlist:Bool?
    var packages:[GymPackageModel]?
}

struct CMSDataModel: Decodable {
    let _id: String?
    let service: Int?
    let type: Int?
    let description:String?
    let contactDetail: contactDetailModel?
    let status:Bool?
}
struct contactDetailModel: Decodable {
    let phoneNumber: String?
    let email:String?
}

struct FaqDataModel: Decodable {
    let _id: String?
    let service: Int?
    let question:String?
    let answer: String?
    var type:String?
}

struct wishlistGymModel: Decodable{
    var _id:String?
    var gymId:gymDataModel?
    var isWishlist:Bool?
    var distanceInKm:Double?
}

struct GymPackageModel: Decodable{
    var _id:String?
    var gymId:String?
    var name:String?
    var durations:[durationsModel]?
    var gender:String?
    var description:String?
    var termAndCond:String?
    var image:String?
}
struct durationsModel: Decodable{
    var duration:Int?
    var price:Double?
    var _id:String?
}

struct GymPackageAddToCartModel: Decodable{
    var userId:String?
    var gymId:String?
    var packageId:GymPackageModel?
    var duration:Int?
    var amount:Double?
    var status:Int?
    var _id:String?
}

struct GymPackageSingleCartModel: Decodable{
    var _id:String?
    var userId:String?
    var gymId:gymDataModel?
    var packageId:GymPackageModel?
    var duration:Int?
    var amount:Double?
    var status:Int?
}

struct GymPackagePromoCodeModel: Decodable{
    var _id:String?
    var packageExpired:Int?
    var name:String?
    var promoCode:String?
    var termAndCondition:String?
    var eligibityCriteria:Int?
    var discountUpto:Int?
    var discountType:Int?
    var startDate:String?
    var endDate:String?
    var flatDiscountValue:Double?
    var percentDiscountValue:Double?
    var bogoValues:BuyOneGetOneValuesData?
    var bannerType:Int?
}

struct ApplyGymPromocodeModel: Decodable{
    var itemTotal:Double?
    var discount:Double?
    var amountToPay:Double?
}

struct checkoutGymModel: Decodable{
    var userId:String?
    var gymCartId:String?
    var gymId:String?
    var amountPaid:Double?
    var discount:Double?
    var paymentMethod:Int?
    var paymentId:String?
    var startDate:Int?
    var endDate:Int?
    var active:Bool?
    var _id:String?
    var subscriptionId:String?
}

struct getSubscriptionsModel: Decodable{
    var _id:String?
    var userId:String?
    var gymCartId:gymCartIdModel?
    var gymId:gymIdModel?
    var amountPaid:Double?
    var discount:Double?
    var paymentMethod:Int?
    var paymentId:String?
    var startDate:Int?
    var createdAt:Int?
    var endDate:Int?
    var active:Bool?
    var subscriptionId:String?
}

struct gymCartIdModel: Decodable{
    var _id:String?
    var userId:String?
    var gymId:String?
    var packageId:packageIdModel?
    var duration:Int?
    var amount:Double?
}

struct gymIdModel: Decodable{
    var _id:String?
    var name:String?
    var location:Location?
    var averageRating:Double?
    var reviews:[ratingGymModel]?
}

struct ratingGymModel: Decodable{
    var gymId:String?
    var subscriptionId:String?
    var userId:String?
    var star:Double?
    var review:String?
    var _id:String?
}

struct upgradeGymModel: Decodable{
    var gymId:String?
    var packageId:String?
    var userId:String?
    var duration:Int?
    var amount:Double?
    var _id:String?
}

// MARK: - DataClass
struct LoyaltyModel: Codable {
    let orders: [Order]?
    let totalCreditSum: Double?
    let totalDebitSum: Int?
}

// MARK: - Order
struct Order: Codable {
    let orderID: String?
    let totalAmount, cashbackPercentage: Int?
    let creditValue: Double?
    let debitValue: Int?
    let cashbackAmount: Double?
    let createdAt: Int?

    enum CodingKeys: String, CodingKey {
        case orderID = "orderId"
        case totalAmount, cashbackPercentage, creditValue, debitValue, cashbackAmount, createdAt
    }
}
