//
//  LoyaltyRewardVM.swift
//  CurveUserApp
//
//  Created by fluper on 14/11/25.
//

import UIKit

class LoyaltyRewardVM: NSObject {
    private var hostVC: LoyaltyRewardsVC
    
    init(hostVC: LoyaltyRewardsVC) {
        self.hostVC = hostVC
    }
    
    func getLoyalty() {
        let userId = Global.shared.user?.Id ?? ""
        
        WebService.sharedInstance.getLoyaltyReward(userId: userId) { data in
            self.hostVC.loyaltyData = data
            self.hostVC.setData()
            //self.hostVC.rewardsTableView.reloadData()
        }
    }
}
