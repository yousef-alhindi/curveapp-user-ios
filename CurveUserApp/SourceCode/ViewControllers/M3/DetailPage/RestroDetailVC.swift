//
//  RestroDetailVC.swift
//  CurveUserApp
//
//  Created by fluper on 12/07/24.
//

import UIKit
import GooglePlaces
import GoogleMaps
import CoreLocation

class RestroDetailVC: UIViewController, GMSMapViewDelegate {
    
    @IBOutlet weak var lblRestroName: UILabel!
    @IBOutlet weak var foodTypeCollectionView: UICollectionView!
    @IBOutlet weak var mapView: GMSMapView!{
        didSet{
            mapView.layer.cornerRadius = 30
            self.mapView.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        }
    }
    @IBOutlet weak var lbladdress: UILabel!
    @IBOutlet weak var lblTime: UILabel!
    @IBOutlet weak var lblRating: UILabel!
    @IBOutlet weak var lblRatingCount: UILabel!
    @IBOutlet var dismissView: UIView!
    
    var restroDetail: DetailPageModel?
    var restroCateList: [RestauranCategorytListModel]?
    var restroLat:Double?
    var restroLong: Double?
    var closingTime = ""
    var supplementSellerDetail:supplementSellersModel?
    var restroDetailPage = 0
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupGesture()
        setUpCollectionView()
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissViewTapped))
                dismissView.addGestureRecognizer(tapGesture)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        if restroDetailPage == 0{
            self.lbladdress.text = restroDetail?.addressDetails?.address
        }else if restroDetailPage == 1{
            self.lbladdress.text = supplementSellerDetail?.addressDetails?.address
        }
        self.lblRestroName.text = restroDetail?.resName
        self.closingTime = restroDetail?.documents?.closingTime ?? ""
       
        
        if !self.closingTime.isEmpty {
            let timestamp = self.closingTime
            var timeInterval: TimeInterval
            // Check if the timestamp is in milliseconds (13 digits)
            if timestamp.count == 13 {
                timeInterval = (TimeInterval(timestamp) ?? 0) / 1000.0
            } else {
                timeInterval = TimeInterval(timestamp) ?? 0
            }
            let date = Date(timeIntervalSince1970: timeInterval)
            let outputTimeFormatter = DateFormatter()
            outputTimeFormatter.dateFormat = "h:mm a" // 12-hour format with AM/PM symbols
            outputTimeFormatter.locale = Locale(identifier: "en_US_POSIX") // Adjust locale as needed
            outputTimeFormatter.amSymbol = "AM"
            outputTimeFormatter.pmSymbol = "PM"
            let formattedTime = outputTimeFormatter.string(from: date)
            print("Formatted Time:", formattedTime)
            self.lblTime.text = "Open till " + formattedTime
        }
        
        let camera = GMSCameraPosition.camera(withLatitude: kSharedAppDelegate.latitude , longitude: kSharedAppDelegate.longitude , zoom: 12)
        self.mapView.camera = camera
        self.draw()
    }
    
    func draw(){
        let lat = kSharedAppDelegate.latitude
        let long = kSharedAppDelegate.longitude
        AKHelper.getPolylineRoute1(fromSourceLat: String(restroLat ?? 0.0), fromSourceLon: String(restroLong ?? 0.0), toDestinationLat: (String(lat)), toDestinationLon: String(long ), map: mapView)
    }
    
    //MARK: setUp collectionView
    func setUpCollectionView(){
        self.foodTypeCollectionView.delegate = self
        self.foodTypeCollectionView.dataSource = self
        self.foodTypeCollectionView.register(RestroCuisineCollectionCell.nib, forCellWithReuseIdentifier: RestroCuisineCollectionCell.identifier)
    }
    
    @objc func dismissViewTapped() {
           self.dismiss(animated: true, completion: nil)
       }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
}

extension RestroDetailVC: UICollectionViewDelegate, UICollectionViewDataSource{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return restroCateList?.count ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let obj = restroCateList?[indexPath.item]
        let cell = foodTypeCollectionView.dequeueReusableCell(withReuseIdentifier: "RestroCuisineCollectionCell", for: indexPath) as! RestroCuisineCollectionCell
        cell.lblCategoryName.text = obj?.cuisineName
        if indexPath.item == (restroCateList?.count ?? 0) - 1 {
            cell.viewSeperator.isHidden = true
        } else {
            cell.viewSeperator.isHidden = false
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        // return CGSize(width: foodTypeCollectionView.layer.frame.width / 2 - 15, height: 15)
        return CGSize(width: 75, height: 15)
    }
}
