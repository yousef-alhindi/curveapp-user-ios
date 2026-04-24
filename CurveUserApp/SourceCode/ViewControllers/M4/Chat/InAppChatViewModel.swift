//
//  InAppChatViewModel.swift
//  LicoTexUserApp
//
//  Created by fluper on 25/06/24.
//

import Foundation
import AVFAudio
import UIKit
import FirebaseDatabase
enum MessageType:Int {
    case none = 0, text,image
}
struct MessageSectionData {
    var data:[MessageData]
    var titleSection:String
    init(data: [MessageData], titleSection: String) {
        self.data = data
        self.titleSection = titleSection
    }
}
struct MessageData {
    var message:String
    var senderId:String
    var receiverId:String
    var messageType:MessageType
    var timeStamp:Int64
    var isMine:Bool
    init(message: String, senderId: String, receiverId: String, messageType: MessageType,isMine:Bool = false, timeStamp: Int64 = Date().millisecondsSince1970) {
        self.message = message
        self.senderId = senderId
        self.receiverId = receiverId
        self.messageType = messageType
        self.timeStamp = timeStamp
        self.isMine = isMine
    }
    static func getMessage(data:[String:Any]) -> Self {
        let senderId = String.getString(data[APIKeys.senderId])
        let userId = String.getString(Global.shared.user?.Id)
        return MessageData(message: String.getString(data[APIKeys.message]), senderId: senderId, receiverId: String.getString(data[APIKeys.receiverId]), messageType: MessageType(rawValue: Int.getInt(data[APIKeys.messageType])) ?? .none,isMine: userId == senderId,timeStamp: (data[APIKeys.timeStamp] as? Int64) ?? Date().millisecondsSince1970)
    }
    
    func getMessageDictionary() -> NSDictionary {
        [
            APIKeys.message:message,
            APIKeys.senderId:self.senderId,
            APIKeys.receiverId:self.receiverId,
            APIKeys.messageType:self.messageType.rawValue,
            APIKeys.timeStamp:self.timeStamp
        ]
    }
}
class InAppChatViewModel {
    weak var viewController:ChatVC?
    var chatHelper : ChatHelper = ChatHelper()
    var myImageURL:String = ""
    var driverImageURL:String = ""
    var orderInfo:GetOrderDetailModel
   // var deliveryDetail: GetOrderDetailModel?
    init(orderInfo:GetOrderDetailModel, viewController: ChatVC?) {
        self.orderInfo = orderInfo
        self.viewController = viewController
        self.chatListenerPath = ChatFirebasePathConfiguration(orderId: orderInfo._id ?? "")
        //self.driverImageURL = String.getString(orderInfo.profileImage)
        self.driverImageURL = String.getString(orderInfo.deliveryData?.deliveryBoyId?.profileImage)
        self.myImageURL = String.getString(Global.shared.user?.profileImage)
    }
    var message:String = ""
    var chatListenerPath:ChatFirebasePathConfiguration
    var arrayMessages:[MessageSectionData] = []
    func setUpInitials() {
        self.viewController?.setUpData(orderInfo: orderInfo)
        self.setUpKeyBoardObserver()
        self.setUpChatListener()
    }
    
    func setUpKeyBoardObserver() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(notification:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(notification:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    func setUpChatListener() {
        CommonUtils.showHudWithNoInteraction(show: true)
        chatHelper.addListener(for: self.chatListenerPath.makePath(endPoint: "messages")) { snapshot in
            CommonUtils.showHud(show: false)
            if let data = snapshot.value as? [String:Any] {
                //self.readMyUnReadMessages()
                if let values = data.values.filter({ $0 is [String:Any]}) as? [[String:Any]] {
                    let messages = values.map(MessageData.getMessage(data:))
                    self.makeSectionForMessages(messages.sorted(by: {Date(milliseconds: $0.timeStamp).compare(Date(milliseconds: $1.timeStamp)) == .orderedAscending}))
                }
            }
        }
    }
    
    func makeSectionForMessages(_ messageData:[MessageData])  {
        var sectionData : [String:[MessageData]] = [:]
        for message in messageData {
            let date = Date(milliseconds: message.timeStamp)
            var dateString = CommonUtils.getDateString(from: date,format: "dd/MM/YYYY")
            
            if Calendar.current.isDateInToday(date) {
                dateString = "Today"
            } else if Calendar.current.isDateInYesterday(date) {
                dateString = "Yesterday"
            }
            if (!sectionData.keys.contains(dateString)) {
                sectionData = [dateString:[message]]
            } else {
                sectionData[dateString]?.append(message)
            }
        }
        self.arrayMessages = sectionData.map({ MessageSectionData(data: $0.value, titleSection: $0.key)})
        self.viewController?.refreshMessageList()
        self.scrollToBottom()
    }
    
    private func getMessageParameter(for type:MessageType,message:String) -> MessageData? {
        
        guard let userId = Global.shared.user?.Id else { return  nil}
        let receiverId = viewController?.driverID
        return MessageData(message: message, senderId: userId, receiverId: receiverId ?? "", messageType: type)
    }
    
//    func sendImage(_ image:UIImage) {
//        WebService.shared.uploadImage(withParams: image) { [weak self] imageURL in
//            guard let self = self else { return }
//            if let message = self.getMessageParameter(for: .image, message: imageURL) {
//                self.updateMessageData(message)
//            }
//        }
//    }
    
//    func updateMessageData(_ message:MessageData)  {
//        //TODO: Need Api for sending chat notifications.
//        let parameter:[String:Any] = [
//            APIKeys.message:message.message,
//            APIKeys.messageType:message.messageType.rawValue,
//            APIKeys.driverId:message.receiverId,
//            APIKeys.orderId:self.orderInfo.trackOrderInfo.id,
//        ]
//        WebService.shared.sendMessage(parameter) { data, errorMessage in
//            self.chatHelper.sendMessage(path: self.chatListenerPath.makePath(endPoint: "messages"), data: message.getMessageDictionary() as NSDictionary)
//            self.setUnReadMessageToUser(message.receiverId)
//        }
//    }
    
    func readMyUnReadMessages(forOrderId orderId: String,hasUnreadMessages:Bool) {
        let ref = Database.database().reference().child(orderId)
        if let userId = Global.shared.user?.Id {
            ref.child("\(userId)").updateChildValues([APIKeys.hasUnreadMessages: hasUnreadMessages]) { error, _ in
                if let error = error {
                    print("Failed to update unread messages status: \(error.localizedDescription)")
                } else {
                    print("Unread messages status updated successfully for user ID: \(userId)")
                }
            }
        } else {
            print("User ID is not available")
        }
    }
    
    func setUnReadMessageToUser(_ userID: String, forOrderId orderId: String,hasUnreadMessages:Bool) {
        let ref = Database.database().reference().child(orderId)
        ref.child("\(userID)").updateChildValues([APIKeys.hasUnreadMessages: hasUnreadMessages]) { error, _ in
            if let error = error {
                print("Failed to set unread messages status to false: \(error.localizedDescription)")
            } else {
                print("Unread messages status set to false successfully for user ID: \(userID)")
            }
        }
    }
    func sendTextMessage() {
        if(message.isEmpty) {
            self.viewController?.showAlert(msg: "Please enter message.".localiz())
            return
        }
        if let message = self.getMessageParameter(for: .text, message: message) {
            self.chatHelper.sendMessage(path: self.chatListenerPath.makePath(endPoint: "messages"), data: message.getMessageDictionary() as NSDictionary)
           // self.setUnReadMessageToUser(message.receiverId)
        }
    }
    
    func removeAllListeners() {
        chatHelper.removeAllListener(for: self.chatListenerPath.makePath(endPoint: "messages"))
//        chatHelper.removeAllListener(for: self.chatListenerPath.makePath())
    }
    
    @objc func keyboardWillShow(notification: NSNotification) {
        guard let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue else {
            return
        }
        // move the root view up by the distance of keyboard height
        
        let bottomSafeArea = self.viewController?.view.safeAreaInsets.bottom
        let keyboardHeight = keyboardSize.height - (bottomSafeArea ?? 0.0)
        self.viewController?.refreshBottomView(keyboardHeight)
        self.scrollToBottom()
    }
    
    func scrollToBottom() {
        DispatchQueue.main.async {
            if Int.getInt(self.arrayMessages.count) != 0  {
                let arr = self.arrayMessages.last?.data
                let indexPath = IndexPath(row: (arr?.count ?? 0) - 1, section: (self.arrayMessages.count)-1)
                self.viewController?.chatTblView.scrollToRow(at: indexPath, at: .bottom, animated: false)
            }
        }
    }
    
    @objc func keyboardWillHide(notification: NSNotification) {
        self.viewController?.refreshBottomView(0)
    }
    
    
    func getTableViewCell(indexPath:IndexPath) -> UITableViewCell {
        let message = self.arrayMessages[indexPath.section].data[indexPath.row]
        var cell = UITableViewCell(frame: .zero)
        switch message.messageType {
        case .none:
           break
        case .text:
            if (message.isMine) {
                if let SenderTextCell = self.viewController?.chatTblView.dequeueReusableCell(withIdentifier: SenderTextCell.identifier, for: indexPath) as? SenderTextCell {
                    SenderTextCell.setUpData(message, imageURL: self.myImageURL)
                    cell = SenderTextCell
                }
            } else {
                if let ReceiverTextCell = self.viewController?.chatTblView.dequeueReusableCell(withIdentifier: ReceiverTextCell.identifier, for: indexPath) as? ReceiverTextCell {
                    ReceiverTextCell.setUpData(message, imageURL: self.driverImageURL)
                    cell = ReceiverTextCell
                }
            }
        case .image:
            print("======")
        }
        return cell
    }
}


