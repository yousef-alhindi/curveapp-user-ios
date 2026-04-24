//
//  OfferRestaurantListVC.swift
//  CurveUserApp
//
//  Created by fluper on 10/06/24.
//

import UIKit

class OfferRestaurantListVC: UIViewController {

    @IBOutlet weak var viewTop: UIView!{
        didSet{
            viewTop.layer.cornerRadius = 30
            self.viewTop.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        }
    }
    
    @IBOutlet weak var tblRestaurant: UITableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupGesture()
        self.setUpTableView()
    }
    
    //MARK: setUp TableView
    func setUpTableView(){
        self.tblRestaurant.delegate = self
        self.tblRestaurant.dataSource = self
        tblRestaurant.register(UINib(nibName: OfferRestaurantTableCell.identifier, bundle: nil), forCellReuseIdentifier: OfferRestaurantTableCell.identifier)
        self.tblRestaurant.showsVerticalScrollIndicator = false
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
}
//MARK: tableView Extension
extension OfferRestaurantListVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 10
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tblRestaurant.dequeueReusableCell(withIdentifier: "OfferRestaurantTableCell", for: indexPath) as! OfferRestaurantTableCell
        return cell
    }
    
    
}
