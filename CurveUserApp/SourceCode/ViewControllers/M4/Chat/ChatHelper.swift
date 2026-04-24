//
//  ChatHelper.swift
//  LicoTexUserApp
//
//  Created by fluper on 25/06/24.
//

import Foundation
import FirebaseDatabase

struct ChatFirebasePathConfiguration {
    var orderId:String
    init(orderId: String) {
        self.orderId = orderId
    }
    
    func makePath(endPoint:String = "") -> String {
        var path = "\(self.orderId)/chat"
        if (!endPoint.isEmpty) {
            path += "/\(endPoint)"
        }
        return path
    }
}
class ChatHelper {
    
    let dataBaseRef = Database.database().reference()
   
    func addListener(for path:String,callBack:@escaping HandleFirebaseData) {
        dataBaseRef.child(path).observe(.value) { snapshot, error in
            callBack(snapshot)
        }
    }
    
    func updatePathValue(for path:String, data:[String:Any]) {
        dataBaseRef.child(path).updateChildValues(data)
    }
    
    func sendMessage(path:String,data:NSDictionary) {
        let messageRef =  dataBaseRef.child(path).childByAutoId()
        messageRef.setValue(data)
    }
    
    func removeAllListener(for path:String) {
        dataBaseRef.child(path).removeAllObservers()
    }

}
