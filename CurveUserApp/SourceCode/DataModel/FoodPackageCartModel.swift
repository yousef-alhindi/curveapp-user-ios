//
//  FoodPackageCartModel.swift
//  CurveUserApp
//
//  Created by fluper on 26/11/24.
//

import Foundation

//MARK: RestaurantPackage
struct RestroPackageCartModel :Decodable{
    var userId:String?
    var restId:RestIDModel?
    var packageId:PackageIdModel?
    var duration:Int?
    var amount:Double?
    var status:Int?
    var _id:String?
    var __v:Int?
    var adminPackageId:String?
}

struct RestIDModel :Decodable{
    var _id:String?
    var resName:String?
    var addressDetails:addressDetailsModel?
    var location:Location?
    var active:Bool?
    var documents:documentModel?
}

struct RestroPackageOrderModel :Decodable{
    var userId:String?
    var restaurentCartId:String?
    var addressId:String?
    var orderId:String?
    var packageType:Int?
    var deliveryAmount:Double?
    var totalAmount:Double?
    var discountedAmount:Double?
    var promoCodeId:String?
    var paymentMethod:Int?
    var paymentId:String?
    var startDate:Int?
    var time:Int?
    var expired:Bool?
    var _id:String?
}


struct FoodPackageOrderListModel :Decodable{
    var _id:String?
    var orderId:String?
    var packageType:Int?
    var totalAmount:Double?
    var startDate:Int?
    var time:Int?
    var category:String?
    var daysLeft:Int?
    var restaurentCartId:packageRestaurentCartIdModel?
    var cartId:cartIDModel?
    var restaurants:[RestaurentAdminModel]?
    var rating:[ratingFoodPackageModel]?
    var isMigrate:Bool?
    var suspended:Bool? = false
}

struct RestaurentAdminModel :Decodable{
    var _id:String?
    var startDate:Int?
    var time:Int?
    var restData:restIDModel?
    var resName:String?
    var isMigrate:Bool?
    var suspended:Bool? = false
    var suspendReason:String?
}

struct packageRestaurentCartIdModel :Decodable{
    var _id:String?
    var duration:Int?
    var packageId:packageIdModel?
    var restId:restIDModel?
}


struct restIDModel :Decodable{
    var _id:String?
    var resName:String?
    var addressDetails:addressDetailsModel?
}
struct packageIdModel :Decodable{
    var _id:String?
    var duration:Int?
    var name:String?
    var description:String?
    var termAndCond:String?
}

struct restroIdModel :Decodable{
    var location:Location?
    var resName:String?
    var _id:String?
    var profileImage:String?
}

struct cartIDModel :Decodable{
    var _id:String?
    var packageId:packageIdModel?
}

struct ratingFoodPackageModel :Decodable{
    var _id:String?
    var star:Double?
    var review:String?
}

//MARK: Admin Packages
struct AdminPackageCartListModel: Codable {
    let id, userID: String?
        let restaurants: [Restaurant]
        let packageID: PackageID?
        let totalAmount: Double?
      
        enum CodingKeys: String, CodingKey {
            case id = "_id"
            case userID = "userId"
            case restaurants
            case packageID = "packageId"
            case totalAmount
        }
}

struct PackageID: Codable {
    let id, packageID: String?
    let goal, duration, price: Int?
    let termAndCondition, name, description, image: String?
    let upTo: Int?

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case packageID = "packageId"
        case goal, duration, price, termAndCondition, name, description, image, upTo
    }
}

// MARK: - Restaurant
struct Restaurant: Codable {
    let id: ID?
    let amount: Int?

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case amount
    }
}
// MARK: - ID
struct ID: Codable {
    let id: String?
    let resName: String?
    let active:Bool?
    var documents: documentsModel?

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case  resName
        case active
        case documents
    }
}

struct documentsModel : Codable{
    var openingTime:String?
    var closingTime:String?
    var workingDays: [String]?
}

struct adminPackageOrderRestaurantsModel :Decodable{
    var _id:String?
    var restaurants:[RestaurentAdminModel] = []
}

//MARK: Order Detail Page
struct FoodPackageOrderDetailsModel :Decodable{
    var _id:String?
    var restId:String?
    var orderId:String?
    var restImage:String?
    var restName:String?
    var restAddress:addressDetailsModel?
    var totalCalories:Int?
    var totalProtein:Int?
    var totalcarbs:Int?
    var totalfat:Int?
    var carbsPercentage:String?
    var fatPercentage:String?
    var proteinPercentage:String?
    var totalKm:Int?
    var ratingStar:Double?
    var ratingByUsers:Int?
    var isMigrate:Bool?
    var suspended:Bool? = false
    var suspendReason:String?
}

//MARK: RateOrder Model
struct RateFoodPackageModel :Decodable{
    var _id:String?
    var userId:String?
    var restId:String?
    var star:Int?
    var orderId:String?
    var review:String?
    var status:Bool?
}

//MARK: Renew Order Model
struct RenewFoodPackageModel :Decodable{
    var _id:String?
    var userId:String?
    var packageId:String?
    var totalAmount:Double?
}

//MARK: Calender Model
struct CalenderDatesModel :Decodable{
    var _id:String?
    var startDate:Int?
    var dates:[DateModel] = []
    var endDate:Int?
}

//MARK: Date Model
struct DateModel :Codable{
    var date:Int?
    var status:Int?
    
    enum CodingKeys: String, CodingKey {
        case date
        case status
    }
    
    mutating func updateStatus(status:Int){
        self.status = status
    }
    
    func getDate() -> Date?{
        if let date{
            return Date(timeIntervalSince1970: TimeInterval(date / 1000))
        }else{
            return nil
        }
    }
}

//MARK: MenuList Model
struct MenuListModel :Decodable{
    var packageDetails:PackageDetailModel?
}

struct PackageDetailModel :Decodable{
    var categories:[MenuCategoryModel]?
}

struct MenuCategoryModel :Decodable{
    var _id:String?
    var category:String?
    var totalItems:[TotalItemsModel]?
    var substituteItems:[TotalItemsModel]?
}

struct TotalItemsModel :Decodable{
    var itemName:String?
    var calories:String?
    var carbs:String?
    var fat:String?
    var protein:String?
    var price:Double?
    var description:String?
    var image:String?
    var _id:String?
}

struct SubstituteItemsModel :Decodable{
    var itemName:String?
    var calories:String?
    var carbs:String?
    var fat:String?
    var protein:String?
    var price:Double?
    var description:String?
    var image:String?
    var _id:String?
}



