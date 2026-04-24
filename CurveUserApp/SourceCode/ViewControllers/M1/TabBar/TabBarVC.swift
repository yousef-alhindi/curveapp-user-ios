//
//  TabBarVC.swift
//  CurveUserApp
//
//  Created by fluper on 23/04/24.
//

//import UIKit
//
//class TabBarVC: UITabBarController {
//    
//    var customTabBarView = UIView(frame: .zero)
//    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        self.setUpImageOnTaBar()
//        self.setTitleColor()
//        self.addCustomTabBarView()
//    }
//    
//    override func viewDidLayoutSubviews() {
//        super.viewDidLayoutSubviews()
//        self.setupCustomTabBarFrame()
//    }
//    
//    private func setUpImageOnTaBar() {
//        let homeSelectImage: UIImage! = UIImage(named: "btm_bar_home_active")?.withRenderingMode(.alwaysOriginal)
//        let packageImage: UIImage! = UIImage(named: "btm_bar_package_active")?.withRenderingMode(.alwaysOriginal)
//        let searchImage: UIImage! = UIImage(named: "btm_bar_search_active")?.withRenderingMode(.alwaysOriginal)
//        let myOrdersImage: UIImage! = UIImage(named: "btm_bar_my_order_active")?.withRenderingMode(.alwaysOriginal)
//        let accountImage: UIImage! = UIImage(named: "btm_bar_account_active")?.withRenderingMode(.alwaysOriginal)
//        ( self.tabBar.items![0]).selectedImage = homeSelectImage
//        ( self.tabBar.items![1]).selectedImage = packageImage
//        ( self.tabBar.items![2]).selectedImage = searchImage
//        ( self.tabBar.items![3]).selectedImage = myOrdersImage
//        ( self.tabBar.items![4]).selectedImage = accountImage
//    }
//    
//    private func setTitleColor() {
//        let normalAttributes: [NSAttributedString.Key: Any] = [
//            .foregroundColor: UIColor(hexString: "#9D9D9D"),
//            .font: UIFont(name: "Montserrat-Regular", size: CGFloat(12.0))!
//        ]
//        let selectedAttributes: [NSAttributedString.Key: Any] = [
//            .foregroundColor: UIColor(hexString: "33BD8C"),
//            .font: UIFont(name: "Montserrat-Regular", size: CGFloat(15.0))!
//        ]
//        UITabBarItem.appearance().setTitleTextAttributes(normalAttributes, for: .normal)
//        UITabBarItem.appearance().setTitleTextAttributes(selectedAttributes, for: .selected)
//    }
//    
//    private func addCustomTabBarView() {
//        self.customTabBarView.backgroundColor = .white
//        self.customTabBarView.frame = tabBar.frame
//        self.customTabBarView.alpha = 0.70
//        self.customTabBarView.layer.masksToBounds = false
//        self.customTabBarView.layer.shadowColor = UIColor.black.cgColor
//        self.customTabBarView.layer.shadowOffset = CGSize(width: 1, height: 1)
//        self.customTabBarView.layer.shadowOpacity = 0.25
//        self.customTabBarView.layer.shadowRadius = 3
//        self.view.addSubview(customTabBarView)
//        self.view.bringSubviewToFront(self.tabBar)
//    }
//    
//    private func setupCustomTabBarFrame() {
//        let height = self.view.safeAreaInsets.bottom + 50
//        var tabFrame = self.tabBar.frame
//        tabFrame.size.height = height
//        tabFrame.origin.y = self.view.frame.size.height - height
//        self.tabBar.frame = tabFrame
//        self.tabBar.setNeedsLayout()
//        self.tabBar.layoutIfNeeded()
//        customTabBarView.frame = tabBar.frame
//    }
//}


import UIKit

class TabBarVC: UITabBarController {
    
    var customTabBarView = UIView(frame: .zero)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUpImageOnTaBar()
        self.setTitleColor()
        self.addCustomTabBarView()
        self.setLocalizedTabTitles()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        self.setupCustomTabBarFrame()
    }
    
    // MARK: - Localization
    private func setLocalizedTabTitles() {
        if let items = self.tabBar.items {
            items[0].title = "Home".localiz()
            items[1].title = "Package".localiz()
//            items[2].title = "Search".localiz()
            items[2].title = "My Orders".localiz()
            items[3].title = "Account".localiz()
        }
    }

    // MARK: - Tab Images
    private func setUpImageOnTaBar() {
        let homeSelectImage = UIImage(named: "btm_bar_home_active")?.withRenderingMode(.alwaysOriginal)
        let packageImage = UIImage(named: "btm_bar_package_active")?.withRenderingMode(.alwaysOriginal)
//        let searchImage = UIImage(named: "btm_bar_search_active")?.withRenderingMode(.alwaysOriginal)
        let myOrdersImage = UIImage(named: "btm_bar_my_order_active")?.withRenderingMode(.alwaysOriginal)
        let accountImage = UIImage(named: "btm_bar_account_active")?.withRenderingMode(.alwaysOriginal)
        
        self.tabBar.items?[0].selectedImage = homeSelectImage
        self.tabBar.items?[1].selectedImage = packageImage
//        self.tabBar.items?[2].selectedImage = searchImage
        self.tabBar.items?[2].selectedImage = myOrdersImage
        self.tabBar.items?[3].selectedImage = accountImage
    }
    
    // MARK: - Title Colors
    private func setTitleColor() {
        let normalAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor(hexString: "#9D9D9D"),
            .font: UIFont(name: "Montserrat-Regular", size: 12)!
        ]
        let selectedAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor(hexString: "#33BD8C"), // ensure you include the #
            .font: UIFont(name: "Montserrat-Regular", size: 15)!
        ]
        
        // Apply per item (not globally, avoids localization conflict)
        self.tabBar.items?.forEach { item in
            item.setTitleTextAttributes(normalAttributes, for: .normal)
            item.setTitleTextAttributes(selectedAttributes, for: .selected)
        }
    }

    // MARK: - Custom TabBar Background
    private func addCustomTabBarView() {
        self.customTabBarView.backgroundColor = .white
        self.customTabBarView.frame = tabBar.frame
        self.customTabBarView.alpha = 0.70
        self.customTabBarView.layer.masksToBounds = false
        self.customTabBarView.layer.shadowColor = UIColor.black.cgColor
        self.customTabBarView.layer.shadowOffset = CGSize(width: 1, height: 1)
        self.customTabBarView.layer.shadowOpacity = 0.25
        self.customTabBarView.layer.shadowRadius = 3
        self.view.addSubview(customTabBarView)
        self.view.bringSubviewToFront(self.tabBar)
    }
    
    // MARK: - TabBar Layout
    private func setupCustomTabBarFrame() {
        let height = self.view.safeAreaInsets.bottom + 50
        var tabFrame = self.tabBar.frame
        tabFrame.size.height = height
        tabFrame.origin.y = self.view.frame.size.height - height
        self.tabBar.frame = tabFrame
        customTabBarView.frame = tabBar.frame
    }
}
