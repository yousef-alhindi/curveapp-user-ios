//
//  GymNearYouVC.swift
//  CurveUserApp
//
//  Created by Shweta Singh on 18/05/25.
//

import UIKit
import GooglePlaces
import GoogleMaps
import CoreLocation

class GymNearYouVC: UIViewController, GMSMapViewDelegate {

    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var mapView: GMSMapView!
    
    var latitude:Double = 0.0
    var longtitude:Double = 0.0
    var gymList:[gymDataModel]?
    var categoryId:String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        mapView.delegate = self
    }
    
    override func viewWillAppear(_ animated: Bool) {
        let camera = GMSCameraPosition.camera(withLatitude: kSharedAppDelegate.latitude , longitude: kSharedAppDelegate.longitude , zoom: 12)
        self.mapView.camera = camera
        self.getGymByCategoryApi(categoryID: categoryId ?? "", latitude: kSharedAppDelegate.latitude, longitude: kSharedAppDelegate.longitude, search: "")
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension GymNearYouVC{
    //MARK: Gym Category List
    private func getGymByCategoryApi(categoryID:String, latitude:Double, longitude:Double, search:String) {
        WebService.sharedInstance.getGymListByCategory(categoryId: categoryID, long: longitude, lat: latitude, Search: search) { list in
            self.gymList = list.gyms
            self.lblTitle.text = list.categoryName
            self.addGymMarkers()
        }
    }
    
    private func addGymMarkers() {
            // Remove any existing markers from the map
            self.mapView.clear()
            
            // Add a marker for each gym in the list
            self.gymList?.forEach { gym in
                guard let lat = gym.location?.coordinates?[1], let long = gym.location?.coordinates?[0] else { return }
                
                let marker = GMSMarker()
                marker.position = CLLocationCoordinate2D(latitude: lat, longitude: long)
                marker.title = gym.name
                marker.snippet = gym.addressDetails?.address
                marker.map = self.mapView
            }
        }
}
