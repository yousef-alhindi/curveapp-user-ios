//
//  ChatVC.swift
//  LicoTexUserApp
//
//  Created by fluper on 17/06/24.
//

import UIKit
import IQKeyboardManagerSwift
import FirebaseDatabase
protocol HandleOrderAction {
    
    func refreshUnReadMessage(isShow:Bool)
    
}

class ChatVC: UIViewController {
    @IBOutlet weak var lblLeading: NSLayoutConstraint!
    
    @IBOutlet weak var lblStatus: UILabel!
    @IBOutlet weak var viewDot: CustomView!
    @IBOutlet weak var lblUserName: UILabel!
    @IBOutlet weak var lctBottomSendContainer: NSLayoutConstraint!
    @IBOutlet weak var lctHeightTxtViewMessage: NSLayoutConstraint!
    @IBOutlet weak var chatTblView: TableViewDynamicHeight!
    @IBOutlet weak var txtViewMessage: IQTextView!
    
    var inAppChatViewModel:InAppChatViewModel!
    var timer:Timer?
    var maxHeightForInput : CGFloat = 100.0
    var userName = ""
    var driverID = ""
    var driverImg = ""
    var actionHandler:HandleOrderAction?
    var orderId = ""
    var deliveryDetail: GetOrderDetailModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.inAppChatViewModel.readMyUnReadMessages(forOrderId: orderId, hasUnreadMessages: true)
        self.fetchDataFromFirebase(getID: orderId)
        self.lblUserName.text = self.userName
        self.setUpUi()
        self.inAppChatViewModel.setUpInitials()
    }
    
    override func viewWillAppear(_ animated: Bool) {
       // self.inAppChatViewModel.readMyUnReadMessages(forOrderId: kSharedAppDelegate.bookingID, hasUnreadMessages: true)
        self.fetchDataFromFirebase(getID: orderId)
    }
    
    func setUpViewModel(_ orderInfo:GetOrderDetailModel) {
        self.inAppChatViewModel = InAppChatViewModel(orderInfo: orderInfo, viewController: self)
    }
    
    private func setUpUi() {
        self.txtViewMessage.delegate = self
        self.txtViewMessage.showsVerticalScrollIndicator = false
        self.txtViewMessage.contentInset = UIEdgeInsets(top: 12, left: 5.5, bottom: 12, right: 5)
    }
    func refreshBottomView(_ constant:Double) {
        UIView.animate(withDuration: 0.1, animations: { () -> Void in
            self.lctBottomSendContainer.constant = constant
            self.view.layoutIfNeeded()
        })
    }
    func refreshMessageList()  {
        self.chatTblView.reloadData()
    }
    func resizeTextView() {
        let frame = self.txtViewMessage.frame
        let contentHeight = (self.txtViewMessage.contentSize.height < self.maxHeightForInput ? self.txtViewMessage.contentSize.height : self.maxHeightForInput)
        let height = contentHeight < 45.0 || self.txtViewMessage.text.isEmpty ? 45.0 : contentHeight
        txtViewMessage.frame.size.height = height
        self.lctHeightTxtViewMessage.constant = height
        self.txtViewMessage.sizeThatFits(CGSize(width: frame.size.width, height: height))
    }
    @objc func handleStopWriting(_ timer:Timer) {
        self.txtViewMessage.isScrollEnabled = true
    }
    
    func setUpData(orderInfo:GetOrderDetailModel) {
        IQKeyboardManager.shared.enable = false
        //self.lblTitle.text = orderInfo.driverInfo?.name
    }
    
    func getOrder() -> GetOrderDetailModel {
        return inAppChatViewModel.orderInfo
    }
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.inAppChatViewModel.readMyUnReadMessages(forOrderId: orderId, hasUnreadMessages: false)
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapSend(_ sender: UIButton) {
        if self.txtViewMessage.text == ""{
            self.showAlert(msg: "Please Enter Message".localiz())
        }else{
            self.inAppChatViewModel.sendTextMessage()
            self.txtViewMessage.text = ""
            
            self.resizeTextView()
        }
    }
    
    //MARK: GetStatus
    
    
    func fetchDataFromFirebase(getID: String) {
        let ref = Database.database().reference()
        ref.child(getID).observe(.value) { snapshot in
            if snapshot.exists() {
                guard let orderData = snapshot.value as? [String: Any] else {
                    return
                }
                if let userDict = orderData[Global.shared.user?.Id ?? ""] as? [String: Any] {
                    let getUserStatus = userDict["hasUnreadMessages"] as? Bool
                }
                
                if let driverDict = orderData[self.driverID] as? [String: Any] {
                    let getDriverStatus = driverDict["hasUnreadMessages"] as? Bool
                    if getDriverStatus == false{
                        self.lblStatus.text = "InActive".localiz()
                        self.viewDot.isHidden = true
                        self.lblLeading.constant = 20
                    }else{
                        self.lblStatus.text = "Active".localiz()
                        self.viewDot.isHidden = false
                        self.lblLeading.constant = 27
                    }
                }
            }
        }
    }
}
    
    extension ChatVC : UITextFieldDelegate {
        func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
            if string.isEmpty {
                return true
            }
            var newText = textField.text ?? ""
            newText = string.isEmpty ? String(newText.dropLast()) : newText + string
            return true
        }
    }
    extension ChatVC:UITextViewDelegate {
        func textViewDidChange(_ textView: UITextView) {
            self.inAppChatViewModel.message = textView.text
            //self.lblMessagePlace.isHidden = !textView.text.isEmpty
            self.resizeTextView()
        }
        
        func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
            return true
        }
    }
    extension ChatVC:UITableViewDelegate, UITableViewDataSource{
        func numberOfSections(in tableView: UITableView) -> Int {
            self.inAppChatViewModel.arrayMessages.count
        }
        func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
            if self.inAppChatViewModel.arrayMessages.count > section {
                return self.inAppChatViewModel.arrayMessages[section].data.count
            }
            return 0
        }
        
        func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
            return self.inAppChatViewModel.getTableViewCell(indexPath: indexPath)
        }
        func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
            let view = ChatSectionHeader(frame: CGRect(x: 0, y: 0, width: tableView.frame.width, height: 20))
            view.setUpTitle(self.inAppChatViewModel.arrayMessages[section].titleSection.uppercased())
            return view
        }
        func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
            return 25.0
        }
        func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
            return UITableView.automaticDimension
        }
    }
