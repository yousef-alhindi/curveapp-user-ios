//
//  DeliveryTakeawayModel.swift
//  CurveUserApp
//
//  Created by fluper on 06/05/24.
//

import Foundation
struct DeliveryTakeawayDataModel : Decodable {
    var _id:String?
    var resName:String?
    var location: Location?
    var addressDetails: addressDetailsModel?
    var isBlocked: Bool?
    var restaurantStatus: Int?
    var isTakeAway: Bool?
    var isDelivery: Bool?
}


struct addressDetailsModel : Decodable {
    var address:String?
    var street:String?
    var building: String?
    var postalCode: String?
    var resLogo: String?
    var supLogo:String?
    var gymLogo:String?
}

struct cuisineListModel: Decodable{
    var _id:String?
    var cuisineName:String?
    var status: Bool?
    var isDeleted: Bool?
}
