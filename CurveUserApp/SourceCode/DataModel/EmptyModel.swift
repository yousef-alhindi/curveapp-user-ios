//
//  EmptyModel.swift
//  CurveUserApp
//
//  Created by fluper on 22/04/24.
//

import Foundation

struct EmptyModel: Codable {
    
}

struct CustomerSupportModel: Codable {
    let total:Int?
    let list:[CustomerSupportList]?
}

struct CustomerSupportList:Codable{
    let id: String?
    let createdAt: Int?
    let updatedAt:Int?
    let image: String?
    let isDeleted: Bool?
    let item: Int?
    let query: String?
    let service: Int?
    let status: Bool?
    let supportStatus: Int?
    let ticketId: String?
    let userId: String?

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case createdAt
        case updatedAt
        case image
        case isDeleted
        case item
        case query
        case service
        case status
        case supportStatus
        case ticketId
        case userId
    }
}
