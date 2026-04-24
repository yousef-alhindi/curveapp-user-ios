//
//  LocationVC.swift
//  CurveUserApp
//
//  Created by fluper on 23/04/24.
//

import UIKit
import GooglePlaces
import GoogleMaps
import CoreLocation

class LocationVC: UIViewController, UITextFieldDelegate {
    
    @IBOutlet weak var viewMap: GMSMapView!
    @IBOutlet weak var lblLocationTitle: UILabel!
    @IBOutlet weak var lblLocationBody: UILabel!
    @IBOutlet weak var txtSearchLocation: UITextField!{
        didSet{
            txtSearchLocation.delegate = self
        }
    }
    
    var currentLocation:String?
    var latitude:Double?
    var longitude:Double?
    let ZOOM_LEVEL_HIGH:Float = 16.0
    var locationManager = CLLocationManager()
    var currentLatLong = CLLocationCoordinate2D(latitude: 0.0, longitude: 0.0)
    var isLocationScreen = 0
    var locationScreenType = 0
    
    var fullAddress = ""
    var houseNum = ""
    var buildingBlockNo = ""
    var landmark = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        LocationManager.sharedInstance.startUpdatingLocation()
        googleMapSetup()
    }
    override func viewWillAppear(_ animated: Bool) {
        LocationManager.sharedInstance.startUpdatingLocation()
    }
   
    func googleMapSetup() {
        self.latitude = LocationManager.sharedInstance.location?.latitude
        self.longitude = LocationManager.sharedInstance.location?.longitude
        self.currentLocation =  LocationManager.sharedInstance.currentLocation
        viewMap.isMyLocationEnabled = false
        let logoSize: CGFloat = 50
        let bottomPadding = logoSize - 150
        
        viewMap.padding = UIEdgeInsets(top: 0, left: 20, bottom: bottomPadding, right: 0)
        
        let camera = GMSCameraPosition.camera(withLatitude: latitude ?? 0.0, longitude: longitude ?? 0.0, zoom: 12)
        self.viewMap.camera = camera
        self.viewMap.delegate = self
    }
    
    func backTwo() {
        let viewControllers: [UIViewController] = self.navigationController!.viewControllers as [UIViewController]
        self.navigationController!.popToViewController(viewControllers[viewControllers.count - 3], animated: true)
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapRefreshLocation(_ sender: UIButton) {
        self.latitude = LocationManager.sharedInstance.location?.latitude
        self.longitude = LocationManager.sharedInstance.location?.longitude
        let camera = GMSCameraPosition.camera(withLatitude: latitude ?? 0.0, longitude: longitude ?? 0.0, zoom: 20)
        self.viewMap.camera = camera
    }
    
    @IBAction func btnTapConfirmLocation(_ sender: UIButton) {
        if locationScreenType == 0{
            backTwo()
        }else if self.locationScreenType == 1{
            let vc = NewAddressVC.instantiate(fromAppStoryboard: .Checkout)
            vc.delegate = .addAddress
            vc.fullAddress = fullAddress
//            vc.landmark = landmark
//            vc.houseNum = houseNum
//            vc.buildingBlockNo = buildingBlockNo
            self.navigationController?.pushViewController(vc, animated: true)
        }else if self.locationScreenType == 2{
            let vc = NewAddressVC.instantiate(fromAppStoryboard: .Checkout)
            vc.delegate = .updateAddress
            vc.fullAddress = fullAddress
            self.navigationController?.pushViewController(vc, animated: true)
        }else if self.locationScreenType == 3{
            let vc = NewAddressVC.instantiate(fromAppStoryboard: .Checkout)
            vc.delegate = .migrateAddress
            vc.fullAddress = fullAddress
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}

extension  LocationVC:CLLocationManagerDelegate,GMSMapViewDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let location = locations.last
        let camera = GMSCameraPosition.camera(withLatitude: (location?.coordinate.latitude)!, longitude: (location?.coordinate.longitude)!, zoom: 12.0)
        self.viewMap?.animate(to: camera)
        self.locationManager.stopUpdatingLocation()
    }
}

extension  LocationVC {
    func mapView(_ mapView: GMSMapView, idleAt cameraPosition: GMSCameraPosition) {
        self.latitude = cameraPosition.target.latitude
        self.longitude = cameraPosition.target.longitude
        kSharedAppDelegate.latitude = cameraPosition.target.latitude
        kSharedAppDelegate.longitude = cameraPosition.target.longitude
        
        reverseGeocodeCoordinate(cameraPosition.target)
    }
    private func reverseGeocodeCoordinate(_ coordinate: CLLocationCoordinate2D) {
        currentLatLong = coordinate
        let ceo: CLGeocoder = CLGeocoder()
        let loc: CLLocation = CLLocation(latitude:coordinate.latitude, longitude: coordinate.longitude)
        ceo.reverseGeocodeLocation(loc, completionHandler:
                                    {(placemarks, error) in
            if (error != nil) {
                print("reverse geodcode fail: \(error!.localizedDescription)")
            }
            let pm = placemarks! as [CLPlacemark]
            if pm.count > 0 {
                let pm = placemarks![0]
                var addressString : String = ""
                var addressGlobal : String = ""
                var addressCity : String = ""
                
                if pm.subThoroughfare != nil {
                    addressString = addressString + pm.subThoroughfare! + ", "
                    addressGlobal = addressGlobal + pm.subThoroughfare! + ", "
                }
                if pm.thoroughfare != nil {
                    addressString = addressString + pm.thoroughfare! + ", "
                    addressGlobal = addressGlobal + pm.thoroughfare! + ", "
                }
                if pm.subLocality != nil {
                    addressString = addressString + pm.subLocality! + ", "
                    addressGlobal = addressGlobal + pm.subLocality! + ", "
                }
                
                if pm.locality != nil {
                    addressCity = addressCity + pm.locality!
                    addressString = addressString + pm.locality! + " "
                }
                if pm.country != nil {
                    addressString = addressString + pm.country! + ", "
                    addressGlobal = addressGlobal + pm.country! + ", "
                }
                if pm.postalCode != nil {
                    addressString = addressString + pm.postalCode! + " "
                    addressGlobal = addressGlobal + pm.postalCode! + " "
                    // self.currentPinCode = pm.postalCode ?? ""
                }
                self.lblLocationBody.text = addressString
                self.lblLocationTitle.text = addressCity
                kSharedAppDelegate.getLocation = addressString
                
                self.fullAddress = addressString
                self.landmark = (pm.subLocality ?? "")  + " " + (pm.locality ?? "")
                self.buildingBlockNo = pm.thoroughfare ?? ""
                self.houseNum = pm.subThoroughfare ?? ""
                //self.txtSearchLocation.text = addressString
            }
        })
    }
}
extension LocationVC: GMSAutocompleteViewControllerDelegate {
    
    func viewController(_ viewController: GMSAutocompleteViewController, didAutocompleteWith place: GMSPlace) {
        viewMap.moveCamera(GMSCameraUpdate.setTarget(CLLocationCoordinate2D(latitude: place.coordinate.latitude, longitude: place.coordinate.longitude), zoom: ZOOM_LEVEL_HIGH))
        dismiss(animated: true, completion: nil)
        self.txtSearchLocation.text = place.formattedAddress
        // self.pickUpLat = self.latitude
        // self.pickUpLon = self.longitude
        dismiss(animated: true, completion: nil)
    }
    
    func viewController(_ viewController: GMSAutocompleteViewController, didFailAutocompleteWithError error: Error) {
        print("Error: ", error.localizedDescription)
    }
    
    func wasCancelled(_ viewController: GMSAutocompleteViewController) {
        dismiss(animated: true, completion: nil)
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        self.txtSearchLocation.resignFirstResponder()
        let acController = GMSAutocompleteViewController()
        acController.delegate = self as GMSAutocompleteViewControllerDelegate
        present(acController, animated: true, completion: nil)
        return
    }
}
