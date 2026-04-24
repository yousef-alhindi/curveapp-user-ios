//
//  AllSevicesVC.swift
//  CurveUserApp
//
//  Created by fluper on 11/10/24.
//

import UIKit

class AllSevicesVC: UIViewController {
    
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var viewOrderBottom: UIView!
    @IBOutlet weak var viewSupplementBottom: UIView!
    @IBOutlet weak var viewGymBottom: UIView!
    @IBOutlet weak var viewFoodBottom: UIView!
    @IBOutlet weak var lblLocation: UILabel!
    @IBOutlet weak var viewRedDot:UIView!
    @IBOutlet weak var lblOrderFood: UILabel!
    @IBOutlet weak var lblSupplemebts: UILabel!
    @IBOutlet weak var lblGymPackage: UILabel!
    @IBOutlet weak var lblFoodPackage: UILabel!
    
    var serviceScreenType = 0
    
    let childOne = OrderFoodVC.instantiate(fromAppStoryboard: .Home)
    let childTwo = FoodPackageVC()
    let childThree = SupplementsVC.instantiate(fromAppStoryboard: .Supplement)
    let childFour = GymPackageVC.instantiate(fromAppStoryboard: .GymPackage)
    var serviceScreenCallBack:((Int)->())?
    var colorCode: String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUpUI()
        childTwo.callBackValueSend = { screenValue in
            self.serviceScreenType = screenValue
            self.serviceScreenCallBack?(self.serviceScreenType )
        }
        childOne.colorCodeCallback = { color in
            self.colorCode = color
            print("self.colorCode:\(self.colorCode ?? "")")
        }
        
        self.colorCode = childOne.colorCode
        print("self.colorCode:\(self.colorCode ?? "")")
    }
    
//    func setUpUI(){
//        if serviceScreenType == 0{
//            self.containerView.addSubview(self.childOne.view)
//            self.addChild(self.childOne)
//            self.childOne.didMove(toParent: self)
//            self.childOne.view.frame = self.containerView.bounds
//            self.viewOrderBottom.isHidden = false
//            self.viewSupplementBottom.isHidden = true
//            self.viewGymBottom.isHidden = true
//            self.viewFoodBottom.isHidden = true
//            self.lblOrderFood.textColor = UIColor(hexString: "#333333")
//            self.lblSupplemebts.textColor = UIColor(hexString: "9D9D9D")
//            self.lblGymPackage.textColor = UIColor(hexString: "9D9D9D")
//            self.lblFoodPackage.textColor = UIColor(hexString: "9D9D9D")
//        }else if serviceScreenType == 1{
//            containerView.addSubview(childTwo.view)
//            self.addChild(childTwo)
//            childTwo.didMove(toParent: self)
//            childTwo.view.frame = self.containerView.bounds
//            self.viewOrderBottom.isHidden = true
//            self.viewSupplementBottom.isHidden = true
//            self.viewGymBottom.isHidden = true
//            self.viewFoodBottom.isHidden = false
//            self.lblOrderFood.textColor = UIColor(hexString: "9D9D9D")
//            self.lblSupplemebts.textColor = UIColor(hexString: "9D9D9D")
//            self.lblGymPackage.textColor = UIColor(hexString: "9D9D9D")
//            self.lblFoodPackage.textColor = UIColor(hexString: "#333333")
//        }else if serviceScreenType == 3{
//            self.containerView.addSubview(self.childThree.view)
//            self.addChild(self.childThree)
//            self.childThree.didMove(toParent: self)
//            self.childThree.view.frame = self.containerView.bounds
//            self.viewSupplementBottom.isHidden = false
//            self.viewOrderBottom.isHidden = true
//            self.viewGymBottom.isHidden = true
//            self.viewFoodBottom.isHidden = true
//            self.lblSupplemebts.textColor = UIColor(hexString: "#333333")
//            self.lblOrderFood.textColor = UIColor(hexString: "9D9D9D")
//            self.lblGymPackage.textColor = UIColor(hexString: "9D9D9D")
//            self.lblFoodPackage.textColor = UIColor(hexString: "9D9D9D")
//        }else if serviceScreenType == 4{
//            self.containerView.addSubview(self.childFour.view)
//            self.addChild(self.childFour)
//            self.childFour.didMove(toParent: self)
//            self.childFour.view.frame = self.containerView.bounds
//            self.viewSupplementBottom.isHidden = true
//            self.viewOrderBottom.isHidden = true
//            self.viewGymBottom.isHidden = false
//            self.viewFoodBottom.isHidden = true
//            self.lblSupplemebts.textColor = UIColor(hexString: "9D9D9D")
//            self.lblOrderFood.textColor = UIColor(hexString: "9D9D9D")
//            self.lblGymPackage.textColor = UIColor(hexString: "#333333")
//            self.lblFoodPackage.textColor = UIColor(hexString: "9D9D9D")
//        }
//        
//    }
    
    func setUpUI() {
        func setActiveChild(_ child: UIViewController, hiddenViews: [UIView], activeLabel: UILabel, inactiveLabels: [UILabel]) {
            self.containerView.addSubview(child.view)
            self.addChild(child)
            child.didMove(toParent: self)
            child.view.frame = self.containerView.bounds
            
            hiddenViews.forEach { $0.isHidden = true }
            activeLabel.textColor = UIColor(hexString: "#333333")
            inactiveLabels.forEach { $0.textColor = UIColor(hexString: "9D9D9D") }
        }

        switch serviceScreenType {
        case 0:
            setActiveChild(childOne, hiddenViews: [viewSupplementBottom, viewGymBottom, viewFoodBottom],
                           activeLabel: lblOrderFood, inactiveLabels: [lblSupplemebts, lblGymPackage, lblFoodPackage])
            viewOrderBottom.isHidden = false
        case 1:
            setActiveChild(childTwo, hiddenViews: [viewOrderBottom, viewSupplementBottom, viewGymBottom],
                           activeLabel: lblFoodPackage, inactiveLabels: [lblOrderFood, lblSupplemebts, lblGymPackage])
            viewFoodBottom.isHidden = false
        case 3:
            setActiveChild(childThree, hiddenViews: [viewOrderBottom, viewGymBottom, viewFoodBottom],
                           activeLabel: lblSupplemebts, inactiveLabels: [lblOrderFood, lblGymPackage, lblFoodPackage])
            viewSupplementBottom.isHidden = false
        case 4:
            setActiveChild(childFour, hiddenViews: [viewOrderBottom, viewSupplementBottom, viewFoodBottom],
                           activeLabel: lblGymPackage, inactiveLabels: [lblOrderFood, lblSupplemebts, lblFoodPackage])
            viewGymBottom.isHidden = false
        default:
            break
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        if kSharedAppDelegate.getLocation == ""{
            lblLocation.text = LocationManager.sharedInstance.currentLocation
        }else{
            lblLocation.text = kSharedAppDelegate.getLocation
        }
        if Global.shared.user?.mobileNumber != nil{
            getAllCartApi()
        }else{
            viewRedDot.isHidden = true
        }
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
       // self.navigationController?.popViewController(animated: true)
        kSharedSceneDelegate.navigateToHomeVc()
    }
    
    @IBAction func btnTapLocation(_ sender: UIButton) {
        let vc = SearchLocationVC.instantiate(fromAppStoryboard: .Home)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    @IBAction func btnTapCart(_ sender: UIButton) {
        if serviceScreenType == 0{
            if Global.shared.user?.mobileNumber != nil{
                let vc = ItemsAddedVC.instantiate(fromAppStoryboard: .Home)
                vc.restroListScreenType = 0
                vc.colorCode = self.colorCode
                self.navigationController?.pushViewController(vc, animated: true)
            }else{
                CommonUtils.showToast(message: "Please Login!".localiz())
            }
        }else if serviceScreenType == 1 || serviceScreenType == 2{
            if serviceScreenType == 1{
                if Global.shared.user?.mobileNumber != nil{
                    let vc = ItemsAddedVC.instantiate(fromAppStoryboard: .Home)
                    vc.restroListScreenType = 1
                    vc.colorCode = self.colorCode
                    self.navigationController?.pushViewController(vc, animated: true)
                }else{
                    CommonUtils.showToast(message: "Please Login!".localiz())
                }
            }else if serviceScreenType == 2{
                if Global.shared.user?.mobileNumber != nil{
                    let vc = ItemsAddedVC.instantiate(fromAppStoryboard: .Home)
                    vc.restroListScreenType = 2
                    vc.colorCode = self.colorCode
                    self.navigationController?.pushViewController(vc, animated: true)
                }else{
                    CommonUtils.showToast(message: "Please Login!".localiz())
                }
            }
         }else if serviceScreenType == 3{
            if Global.shared.user?.mobileNumber != nil{
                let vc = ItemsAddedVC.instantiate(fromAppStoryboard: .Home)
                vc.restroListScreenType = 3
                vc.colorCode = self.colorCode
                self.navigationController?.pushViewController(vc, animated: true)
            }else{
                CommonUtils.showToast(message: "Please Login!".localiz())
            }
        }else if serviceScreenType == 4{
            if Global.shared.user?.mobileNumber != nil{
                let vc = ItemsAddedVC.instantiate(fromAppStoryboard: .Home)
                vc.restroListScreenType = 4
                vc.colorCode = self.colorCode
                self.navigationController?.pushViewController(vc, animated: true)
            }else{
                CommonUtils.showToast(message: "Please Login!".localiz())
            }
        }
    }
    
    
    @IBAction func btnSelectServiceType(_ sender: UIButton) {
        switch sender.tag {
        case 0:
            self.viewOrderBottom.isHidden = false
            self.viewSupplementBottom.isHidden = true
            self.viewGymBottom.isHidden = true
            self.viewFoodBottom.isHidden = true
            self.lblOrderFood.textColor = UIColor(hexString: "#333333")
            self.lblSupplemebts.textColor = UIColor(hexString: "9D9D9D")
            self.lblGymPackage.textColor = UIColor(hexString: "9D9D9D")
            self.lblFoodPackage.textColor = UIColor(hexString: "9D9D9D")
            containerView.addSubview(childOne.view)
            self.addChild(childOne)
            childOne.didMove(toParent: self)
            childOne.view.frame = self.containerView.bounds
            self.serviceScreenType = 0
        case 1:
            self.containerView.addSubview(self.childThree.view)
            self.addChild(self.childThree)
            self.childThree.didMove(toParent: self)
            self.childThree.view.frame = self.containerView.bounds
            self.viewSupplementBottom.isHidden = false
            self.viewOrderBottom.isHidden = true
            self.viewGymBottom.isHidden = true
            self.viewFoodBottom.isHidden = true
            self.lblSupplemebts.textColor = UIColor(hexString: "#333333")
            self.lblOrderFood.textColor = UIColor(hexString: "9D9D9D")
            self.lblGymPackage.textColor = UIColor(hexString: "9D9D9D")
            self.lblFoodPackage.textColor = UIColor(hexString: "9D9D9D")
            self.serviceScreenType = 3
        case 2:
            self.containerView.addSubview(self.childFour.view)
            self.addChild(self.childFour)
            self.childFour.didMove(toParent: self)
            self.childFour.view.frame = self.containerView.bounds
            self.viewOrderBottom.isHidden = true
            self.viewSupplementBottom.isHidden = true
            self.viewGymBottom.isHidden = false
            self.viewFoodBottom.isHidden = true
            self.lblOrderFood.textColor = UIColor(hexString: "9D9D9D")
            self.lblSupplemebts.textColor = UIColor(hexString: "9D9D9D")
            self.lblGymPackage.textColor = UIColor(hexString: "#333333")
            self.lblFoodPackage.textColor = UIColor(hexString: "9D9D9D")
            self.serviceScreenType = 4
        case 3:
            self.viewOrderBottom.isHidden = true
            self.viewSupplementBottom.isHidden = true
            self.viewGymBottom.isHidden = true
            self.viewFoodBottom.isHidden = false
            containerView.addSubview(childTwo.view)
            self.addChild(childTwo)
            childTwo.didMove(toParent: self)
            childTwo.view.frame = self.containerView.bounds
            self.lblOrderFood.textColor = UIColor(hexString: "9D9D9D")
            self.lblSupplemebts.textColor = UIColor(hexString: "9D9D9D")
            self.lblGymPackage.textColor = UIColor(hexString: "9D9D9D")
            self.lblFoodPackage.textColor = UIColor(hexString: "#333333")
            self.serviceScreenType = 1
        default:
            break
        }
        
    }
}

extension AllSevicesVC{
    private func getAllCartApi() {
        WebService.sharedInstance.getAllCartList { list in
            if list.count == 0{
                self.viewRedDot.isHidden = true
            }else{
                self.viewRedDot.isHidden = false
            }
        }
    }
}
