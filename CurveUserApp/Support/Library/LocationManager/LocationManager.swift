//
//  locationManager.swift
//  Kawader
//
//  Created by  on 12/03/20.
//  Copyright © 2020 . All rights reserved.

import Foundation
import CoreLocation

class LocationManager:NSObject, CLLocationManagerDelegate {
    
    private let locationManager = CLLocationManager()
    open var location:CLLocationCoordinate2D?
    open var currentLocation = ""
    open var callBackGetCurrentLoc:((_ location:CLLocationCoordinate2D, _ add:String?)->())?
    var latitude:Double = 0.0
    var longitude:Double = 0.0
    
    static var sharedInstance = LocationManager()
    
    func startUpdatingLocation() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.requestAlwaysAuthorization()
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let loc = locations.first?.coordinate {
            self.location = CLLocationCoordinate2D(latitude: loc.latitude,
                                                   longitude: loc.longitude)
        }
        printInConsole("latitude \(String(describing: locations.first)),longitude \(String(describing: locations.first))")
        if let location {
            self.reverseGeocodeCoordinate(location) { add in
                self.currentLocation = add
                self.callBackGetCurrentLoc?(location, self.currentLocation)
                let login = UserDefaults.standard.string(forKey: "isLogin")
//                if login == "Yes"{
                    NotificationCenter.default.post(name: .locationDidUpdate, object: nil)
//                }
            }
        }
        locationManager.stopUpdatingLocation()
    }
    
    func getCurrentLocationCode() -> ADCountry {
        var countryCode = (Locale.current as NSLocale).object(forKey: .countryCode) as? String ?? "US"
        
        var CallingCodes = { () -> [[String: String]] in
            let resourceBundle = Bundle(for: ADCountryPicker.classForCoder())
            guard let path = resourceBundle.path(forResource: "CallingCodes", ofType: "plist") else { return [] }
            return NSArray(contentsOfFile: path) as! [[String: String]]
        }()
        
      //  let locale = Locale.current
        let locale = Locale(identifier: "en_US")  // US English locale

        let displayName = (locale as NSLocale).displayName(forKey: NSLocale.Key.countryCode, value: countryCode)
        let countryData = CallingCodes.filter { $0["code"] == countryCode }
        let country: ADCountry
        
        if countryData.count > 0, let dialCode = countryData[0]["dial_code"] {
            return ADCountry(name: displayName!, code: countryCode, dialCode: dialCode)
        } else {
            return ADCountry(name: displayName!, code: countryCode)
        }
    }
    
    public func reverseGeocodeCoordinate(_ coordinate: CLLocationCoordinate2D, completion:@escaping(_ address:String) -> Void) {
        
        let ceo: CLGeocoder = CLGeocoder()
        let loc: CLLocation = CLLocation(latitude:coordinate.latitude, longitude: coordinate.longitude)
        ceo.reverseGeocodeLocation(loc, completionHandler:
                                    {(placemarks, error) in
            if (error != nil) {
                print("reverse geodcode fail: \(error!.localizedDescription)")
            }
            if let pm = placemarks as? [CLPlacemark] {
                if pm.count > 0 {
                    let pm = placemarks![0]
                    var addressString : String = ""
                    if pm.subLocality != nil {
                        addressString = addressString + pm.subLocality! + ", "
                    }
                    if pm.thoroughfare != nil {
                        addressString = addressString + pm.thoroughfare! + ", "
                    }
                    if pm.locality != nil {
                        addressString = addressString + pm.locality! + " "
                    }
                    if pm.country != nil {
                        addressString = addressString + pm.country! + ", "
                    }
                    if pm.postalCode != nil {
                        addressString = addressString + pm.postalCode! + " "
                    }
                    completion(addressString)
                }
            }

           
        })
    }
    
//    public func reverseGeocodeCoordinate(_ coordinate: CLLocationCoordinate2D, completion:@escaping(_ address:String) -> Void) {
//        let geocoder = CLGeocoder()
//        let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
//        
//        // 🏳️ Get selected app language (default to English)
//        let selectedLanguage = LanguageManager.shared.deviceLanguage ?? .en //UserDefaults.standard.string(forKey: "AppLanguage") ?? "en"
//        let locale = Locale(identifier: selectedLanguage.rawValue)
//        
//        geocoder.reverseGeocodeLocation(location, preferredLocale: locale) { placemarks, error in
//            if let error = error {
//                print("Reverse geocode failed: \(error.localizedDescription)")
//                completion("")
//                return
//            }
//            
//            if let placemark = placemarks?.first {
//                var addressString = ""
//                if let subLocality = placemark.subLocality {
//                    addressString += "\(subLocality), "
//                }
//                if let thoroughfare = placemark.thoroughfare {
//                    addressString += "\(thoroughfare), "
//                }
//                if let locality = placemark.locality {
//                    addressString += "\(locality), "
//                }
//                if let country = placemark.country {
//                    addressString += "\(country)"
//                }
//                completion(addressString)
//            } else {
//                completion("")
//            }
//        }
//    }

}
extension Notification.Name {
    static let locationDidUpdate = Notification.Name("locationDidUpdate")
}

