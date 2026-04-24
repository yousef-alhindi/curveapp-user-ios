//
//  TrackOrderVC.swift
//  CurveUserApp
//
//  Created by fluper on 18/09/24.
//

import UIKit
import GooglePlaces
import CoreLocation
import GoogleMaps

class TrackOrderVC: UIViewController, GMSMapViewDelegate {

    @IBOutlet weak var viewMap: GMSMapView!
    @IBOutlet weak var lblDriverName: UILabel!
    @IBOutlet weak var imgDriver: UIImageView!
    
    var restroLat:Double?
    var restroLong:Double?
    var avgRating:Double?
    var orderID:String?
    var deliveryData: deliveryDataModel?
    
    fileprivate let application = UIApplication.shared
    
    override func viewDidLoad() {
        super.viewDidLoad()

    }
    
    override func viewWillAppear(_ animated: Bool) {
        let camera = GMSCameraPosition.camera(withLatitude: kSharedAppDelegate.latitude , longitude: kSharedAppDelegate.longitude , zoom: 12)
        self.viewMap.camera = camera
        self.draw()
        self.getDeliveryDetailApi(OrderID: orderID ?? "")
    }
    
    func setUpUI(){
        self.lblDriverName.text = deliveryData?.deliveryBoyId?.name
        imgDriver.sd_setImage(with: URL(string: String.getString(deliveryData?.deliveryBoyId?.profileImage)), placeholderImage: nil, options: .highPriority, completed: nil)
    }
    
    func draw(){
        let lat = kSharedAppDelegate.latitude
        let long = kSharedAppDelegate.longitude
//        restroLat = deliveryData?.deliveryBoyId?.location?.coordinates?[1]
//        restroLong = deliveryData?.deliveryBoyId?.location?.coordinates?[0]
        AKHelper.getPolylineRoute1(fromSourceLat: String(restroLat ?? 0.0), fromSourceLon: String(restroLong ?? 0.0), toDestinationLat: (String(lat)), toDestinationLon: String(long ), map: viewMap)
    }

    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapCall(_ sender: UIButton) {
        if let phoneURL = URL(string: "tel://" + "\(String(describing: deliveryData?.deliveryBoyId?.mobileNumber))"){
            if application.canOpenURL(phoneURL){
                application.open(phoneURL, options: [:], completionHandler: nil)
            } else {
                //alert
            }
        }
    }
}

extension TrackOrderVC{
    private func getDeliveryDetailApi(OrderID:String) {
        WebService.sharedInstance.getDeliveryDetailData(OrderId: OrderID){ list in
            self.deliveryData = list
            self.setUpUI()
        }
    }
}
