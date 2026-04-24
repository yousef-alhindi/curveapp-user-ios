//
//  RepeatItemVC.swift
//  CurveUserApp
//
//  Created by fluper on 10/08/24.
//

import UIKit

class RepeatItemVC: UIViewController {
    //MARK: outlets
    @IBOutlet weak var imgVeg: UIImageView!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var viewTop: UIView!{
        didSet{
            self.viewTop.layer.cornerRadius = 30
            self.viewTop.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        }
    }
    @IBOutlet weak var viewDismiss: UIView!
    
    //MARK: variables
    var itemName:String?
    var itemPrice:Double?
    var itemTypeImage:Int?
    var repeatCallBack: (() -> ())?
    var chooseCallBack: (() -> ())?
    var selectedCustomizationItemId: [String] = []
    
    //MARK: life Cycle
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupGesture()
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissViewTapped))
        viewDismiss.addGestureRecognizer(tapGesture)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        lblName.text = itemName
        lblPrice.text = "KD " + String.getString(itemPrice)
        if itemTypeImage == 1{
            self.imgVeg.image = UIImage(named: "veg")
        }else{
            self.imgVeg.image = UIImage(named: "non_veg")
        }
    }
    
    //MARK: Actions
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
    
    @IBAction func btnTapRepeatLast(_ sender: UIButton) {
        self.dismiss(animated: true, completion: {
            self.repeatCallBack?()
        })
    }
    
    @IBAction func btnTapChoose(_ sender: UIButton) {
        self.dismiss(animated: true, completion: {
            self.chooseCallBack?()
        })
    }
    
    @objc func dismissViewTapped() {
            self.dismiss(animated: true, completion: nil)
        }
}
