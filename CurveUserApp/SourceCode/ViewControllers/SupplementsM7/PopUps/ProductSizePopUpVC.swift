//
//  ProductSizePopUpVC.swift
//  CurveUserApp
//
//  Created by fluper on 27/12/24.
//

import UIKit

class ProductSizePopUpVC: UIViewController {

    @IBOutlet weak var tblProductSizes: UITableView!
    @IBOutlet weak var viewTop: UIView!{
        didSet{
            viewTop.layer.cornerRadius = 30
            self.viewTop.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        }
    }
    
    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet var dismissView: UIView!
    
    var selectedIndex = -1
    var stockList:[stockModel] = []
    var image:[String]?
    var name:String?
    var addToCartProductCallBack:((String)->())?
    var itemId = ""
    var stockId = ""
    var titleHeader:String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupGesture()
        self.setUpTableView()
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissViewTapped))
               dismissView.addGestureRecognizer(tapGesture)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.lblTitle.text = titleHeader
    }
    
    //MARK: setUp tableView
    func setUpTableView(){
        tblProductSizes.delegate = self
        tblProductSizes.dataSource = self
        tblProductSizes.showsVerticalScrollIndicator = false
        tblProductSizes.register(UINib(nibName: ProductSizeTableCell.identifier, bundle: nil), forCellReuseIdentifier: ProductSizeTableCell.identifier)
    }
    
    @objc func dismissViewTapped() {
            self.dismiss(animated: true, completion: nil)
        }
   
    @IBAction func btnTapDismiss(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
    
    @IBAction func btnTapAddtoCart(_ sender: UIButton) {
        if selectedIndex == -1 {
            showSimpleAlert(msg: "Please choose Quantity")
        }else{
            self.dismiss(animated: true, completion: {
                self.addToCartProductCallBack?(self.stockId)
            })
        }
    }
}

//MARK: Table view Extension
extension ProductSizePopUpVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return stockList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let obj = stockList[indexPath.row]
        let cell = tblProductSizes.dequeueReusableCell(withIdentifier: "ProductSizeTableCell", for: indexPath) as! ProductSizeTableCell
        cell.lblSize.text = String.getString(obj.size) + " kg"
        cell.lblProductName.text = name
        cell.lblPrice.text = "KD " + String.getString(obj.sellingPrice)
        cell.imgProduct.sd_setImage(with: URL(string: image?.first ?? ""), placeholderImage: UIImage(named: "supplementsnew"))
        if selectedIndex == indexPath.row{
            cell.imgCheckBox.image = UIImage(named: "checked")
        }else{
            cell.imgCheckBox.image = UIImage(named: "unchecked_one")
        }
        return cell
    }
   
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let obj = stockList[indexPath.row]
        self.stockId = obj._id ?? ""
        self.selectedIndex = indexPath.row
        self.tblProductSizes.reloadData()
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
}
