//
//  OrderTrackingHelper.swift
//  LicoTexUserApp
//
//  Created by fluper on 25/06/24.
//

import Foundation
import Firebase
import FirebaseDatabase

//protocol MakePathProtocol {
//    func makePath() -> String
//}
typealias HandleFirebaseData = ((_ snapshot:DataSnapshot) -> Void)
typealias OrderPathFirebaseConfiguration = OrderTrackingHelper.OrderPathFirebaseConfiguration

class OrderTrackingHelper {
    struct OrderPathFirebaseConfiguration {
        var orderID:String
        var user_id:String
        init(orderID: String, user_id: String,handler:HandleFirebaseData? = nil) {
            self.orderID = orderID
            self.user_id = user_id
        }
        
        func makePath(endPoint:String = "") -> String {
            var path = "\(orderID)"
            if (!endPoint.isEmpty) {
                path += "/\(endPoint)"
            }
            return path
        }
    }
    
    let dataBaseRef = Database.database().reference()
   
    func addListener(for path:String,callBack:@escaping HandleFirebaseData) {
        dataBaseRef.child(path).observe(.value) { snapshot, error in
            callBack(snapshot)
        }
    }
    
    func updatePathValue(for path:String, data:[String:Any]) {
        dataBaseRef.child(path).updateChildValues(data)
    }
    
    func removeAllListener(for path:String) {
        dataBaseRef.child(path).removeAllObservers()
    }
}

