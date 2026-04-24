//
//  AKHelper.swift
//  Tangoride
//
//  Created by fluper on 19/02/19.
//  Copyright © 2019 Fluper. All rights reserved.
//

import UIKit
import CoreLocation
import GoogleMaps
import GooglePlaces



class AKHelper {
    static let polyline = GMSPolyline.init()
    
    /**
     / Strictly use with google Places. Fetches Current GMSPlace
     /
     */
    
    
    static func fetchCurrentPlace(completion :  ((_ place: GMSPlace?) -> ())?) {
        let fields: GMSPlaceField = GMSPlaceField(rawValue: UInt64(UInt(GMSPlaceField.all.rawValue)) )
        GMSPlacesClient.shared().findPlaceLikelihoodsFromCurrentLocation(withPlaceFields: fields, callback: {
            (placeLikelihoodList: Array<GMSPlaceLikelihood>?, error: Error?) in
            if let error = error {
                print("An error occurred: \(error.localizedDescription)")
                return
            }
            
            if let placeLikelihoodList = placeLikelihoodList {
                
                let maxLikelihood = placeLikelihoodList.max(by: { (first, second) -> Bool in
                    return first.likelihood < second.likelihood
                })
                let place = maxLikelihood?.place
                completion?(place)
            }
        })
    }
    
    static func putMarkerAt(coordinate:CLLocationCoordinate2D  , on map : GMSMapView? ,withIcon: UIImage?, withZoom : Float) {
        if let map  = map {
            map.clear()
            let camera = GMSCameraPosition.init(target: coordinate, zoom: withZoom)
            
            map.camera = camera
            let marker = GMSMarker.init(position: coordinate)
            if let withIcon = withIcon {
                marker.icon = withIcon
            } else {
                marker.icon = UIImage.init(named: "current")
            }
            
            //        marker.title = place.name
            marker.map = map
        }
        
    }
    
    static func putMarkerAt1(coordinate:CLLocationCoordinate2D  , on map : GMSMapView? ,withIcon: UIImage?, withZoom : Float) {
        if let map  = map {
            let camera = GMSCameraPosition.init(target: coordinate, zoom: withZoom)
            
            map.camera = camera
            let marker = GMSMarker.init(position: coordinate)
            if let withIcon = withIcon {
                marker.icon = withIcon
            } else {
                marker.icon = UIImage.init(named: "current")
            }
            
            //        marker.title = place.name
            marker.map = map
        }
        
    }
    
    
    
    static func showPath(polyStr:String ,in map: GMSMapView) {
        
        let path = GMSPath(fromEncodedPath: polyStr)
        self.polyline.path = path
        polyline.strokeWidth = 3.0
        polyline.strokeColor = UIColor(hexString: "#58B847")
        polyline.map = map
        let bounds = GMSCoordinateBounds(path: path!)
        map.animate(with: GMSCameraUpdate.fit(bounds, withPadding:40.0))
    }
    
    static func clearMap() {
        self.polyline.map = nil
    }
    
    
    
    static func getPolylineRoute(fromSourceLat: String?, fromSourceLon :String? ,toDestinationLat: String?,toDestinationLon: String?, map viewMap: GMSMapView? , fromIcon : UIImage = #imageLiteral(resourceName: "track"), toIcon :UIImage = #imageLiteral(resourceName: "track") ) {
        if let viewMap = viewMap {
            viewMap.clear()
            let fromCoordinate = getCoordinate(lat: fromSourceLat, lon: fromSourceLon)
            let toCoordinate = getCoordinate(lat: toDestinationLat, lon: toDestinationLon)
            
            let fromMarker = GMSMarker.init(position: fromCoordinate)
            fromMarker.icon = fromIcon
            fromMarker.map = viewMap
            
            let toMarker = GMSMarker.init(position: toCoordinate)
            toMarker.icon = toIcon
            toMarker.map = viewMap
            
            let serverKey = "AIzaSyBz-rTWg0OHg5Xb4OBdqn93G8kiVwfllWI"
            let origin = "\(fromCoordinate.latitude),\(fromCoordinate.longitude)"
            let destination = "\(toCoordinate.latitude),\(toCoordinate.longitude)"
            
            
            let config = URLSessionConfiguration.default
            let session = URLSession(configuration: config)
            
            let url = URL(string: "https://maps.googleapis.com/maps/api/directions/json?origin=\(origin)&destination=\(destination)&mode=driving&key=\(serverKey)")!
            
            let task = session.dataTask(with: url, completionHandler: {
                (data, response, error) in
                if error != nil {
                    print(error!.localizedDescription)
                }else{
                    
                    do {
                        if let json : [String:Any] = try JSONSerialization.jsonObject(with: data!, options: .allowFragments) as? [String : Any] {
                            guard let routes = json["routes"] as? NSArray else {
                                return
                            }
                            
                            //  let routes = json["routes"] as! [Any]
                            if let routes = json["routes"] as? [Dictionary<String, AnyObject>] {
                                if routes.count > 0 {
                                    if let distance = routes[0]["legs"] as? [Dictionary<String, AnyObject>] {
                                        
                                        if let time = distance[0]["duration"]?["text"] as? String {
                                            
                                        }
                                        
                                    }
                                }
                            }
                            
                            //                            OperationQueue.main.addOperation({
                            //                                for route in routes {
                            //
                            //                                    let routeOverviewPolyline:NSDictionary = (route as! NSDictionary).value(forKey: "overview_polyline") as! NSDictionary
                            //                                    let points = routeOverviewPolyline.object(forKey: "points")
                            //                                    self.showPath(polyStr: points as! String, in: viewMap)
                            //
                            //                                }
                            //                            })
                            OperationQueue.main.addOperation({
                                for i in (0..<routes.count) {
                                    let routeOverviewPolyline:NSDictionary = (routes[i] as! NSDictionary).value(forKey: "overview_polyline") as! NSDictionary
                                    let points = routeOverviewPolyline.object(forKey: "points")
                                    
                                    if i == 0 {
                                        var path = GMSMutablePath(fromEncodedPath: points as! String)
                                        path?.insert(fromCoordinate, at: 0)
                                        path?.insert(toCoordinate, at: path!.count())
                                        let rectangle = GMSPolyline(path: path)
                                        let styles = [ GMSStrokeStyle.solidColor(UIColor.green), GMSStrokeStyle.solidColor(UIColor.clear) ]
                                        rectangle.spans = GMSStyleSpans(path!, styles, [1], GMSLengthKind.rhumb)
                                        rectangle.map = viewMap
                                        self.showPath(polyStr: points as! String, in: viewMap)
                                    } else if i == routes.count - 1 {
                                        var path = GMSMutablePath(fromEncodedPath: points as! String)
                                        path?.insert(fromCoordinate, at: 0)
                                        path?.insert(toCoordinate, at: path!.count())
                                        let rectangle = GMSPolyline(path: path)
                                        let styles = [ GMSStrokeStyle.solidColor(UIColor.green), GMSStrokeStyle.solidColor(UIColor.clear) ]
                                        rectangle.spans = GMSStyleSpans(path!, styles, [1], GMSLengthKind.rhumb)
                                        rectangle.map = viewMap
                                        self.showPath(polyStr: points as! String, in: viewMap)
                                    } else {
                                        self.showPath(polyStr: points as! String, in: viewMap)
                                    }
                                }
                            })
                        }
                    }catch{
                        print("error in JSONSerialization")
                    }
                }
            })
            task.resume()
        }
    }
    
    
    static func getPolylineRoute1(fromSourceLat: String?, fromSourceLon :String? ,toDestinationLat: String?,toDestinationLon: String?, map viewMap: GMSMapView? , fromIcon : UIImage = #imageLiteral(resourceName: "track"), toIcon :UIImage = #imageLiteral(resourceName: "track") ) {
        if let viewMap = viewMap {
            viewMap.clear()
            let fromCoordinate = getCoordinate(lat: fromSourceLat, lon: fromSourceLon)
            let toCoordinate = getCoordinate(lat: toDestinationLat, lon: toDestinationLon)
            
            let fromMarker = GMSMarker.init(position: fromCoordinate)
            fromMarker.icon = fromIcon
            fromMarker.map = viewMap
            
            let toMarker = GMSMarker.init(position: toCoordinate)
            toMarker.icon = toIcon
            toMarker.map = viewMap
            
            let serverKey = "AIzaSyBz-rTWg0OHg5Xb4OBdqn93G8kiVwfllWI"
            let origin = "\(fromCoordinate.latitude),\(fromCoordinate.longitude)"
            let destination = "\(toCoordinate.latitude),\(toCoordinate.longitude)"
            
            
            let config = URLSessionConfiguration.default
            let session = URLSession(configuration: config)
            
            let url = URL(string: "https://maps.googleapis.com/maps/api/directions/json?origin=\(origin)&destination=\(destination)&mode=driving&key=\(serverKey)")!
            
            let task = session.dataTask(with: url, completionHandler: {
                (data, response, error) in
                if error != nil {
                    print(error!.localizedDescription)
                }else{
                    
                    do {
                        if let json : [String:Any] = try JSONSerialization.jsonObject(with: data!, options: .allowFragments) as? [String : Any] {
                            guard let routes = json["routes"] as? NSArray else {
                                return
                            }
                            
                            //  let routes = json["routes"] as! [Any]
                            if let routes = json["routes"] as? [Dictionary<String, AnyObject>] {
                                if routes.count > 0 {
                                    if let distance = routes[0]["legs"] as? [Dictionary<String, AnyObject>] {
                                        
                                        if let time = distance[0]["duration"]?["text"] as? String {
                                            
                                        }
                                        
                                    }
                                }
                            }
                            
                                                        OperationQueue.main.addOperation({
                                                            for route in routes {
                            
                                                                let routeOverviewPolyline:NSDictionary = (route as! NSDictionary).value(forKey: "overview_polyline") as! NSDictionary
                                                                let points = routeOverviewPolyline.object(forKey: "points")
                                                                self.showPath(polyStr: points as! String, in: viewMap)
                            
                                                            }
                                                        })
                       
                        }
                    }catch{
                        print("error in JSONSerialization")
                    }
                }
            })
            task.resume()
        }
    }
    
    
    static func getCoordinate(lat:String? , lon:String?)-> CLLocationCoordinate2D {
        let doubleLat = Double(lat ?? "")
        let doubleLon = Double(lon ?? "")
        let coordinate =  CLLocationCoordinate2D.init(latitude: doubleLat ?? 0, longitude: doubleLon ?? 0)
        return coordinate
    }
    
    /**
     * This function takes timeStamp and returns the date.
     */
    
    static func convertToDate(timeStamp : String) -> Date {
        let floatTimeStamp = Double(timeStamp) ?? 0
        
        let date = Date.init(timeIntervalSince1970: floatTimeStamp)
        
        return date
        
    }
    
    
    static func makeCall(on number : String?) {
        if let number = number {
            if let url = URL(string: "tel://\(number)"), UIApplication.shared.canOpenURL(url) {
                if #available(iOS 10, *) {
                    if UIApplication.shared.canOpenURL(url) {
                        UIApplication.shared.open(url)
                    } else {
                        
                        //CommonUtils.showNotification(message:"Call is Unavailable")
                        CommonUtils.showToast(message: "Call is Unavailable".localiz())
                    }
                } else {
                    if UIApplication.shared.canOpenURL(url) {
                        UIApplication.shared.openURL(url)
                    } else {
                        // CommonUtils.showNotification(message:"Call is Unavailable")
                        CommonUtils.showToast(message: "Call is Unavailable".localiz())
                        
                    }
                    
                }
            }
        }
    }
    
    
    
    static func getDirection(fromSourceLat: String?, fromSourceLon :String? ,toDestinationLat: String?,toDestinationLon: String?) -> CLLocationDirection {
        
        let fromLocation = self.getCoordinate(lat: fromSourceLat, lon: fromSourceLon)
        let toLocation = self.getCoordinate(lat: toDestinationLat, lon: toDestinationLon)
        
        func degreesToRadians(_ degrees: Double) -> Double { return degrees * Double.pi / 180.0 }
        func radiansToDegrees(_ radians: Double) -> Double { return radians * 180.0 / Double.pi }
        
        let lat1 = degreesToRadians(fromLocation.latitude)
        let lon1 = degreesToRadians(fromLocation.longitude)
        
        let lat2 = degreesToRadians(toLocation.latitude);
        let lon2 = degreesToRadians(toLocation.longitude);
        
        let dLon = lon2 - lon1;
        
        let y = sin(dLon) * cos(lat2);
        let x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon);
        let radiansBearing = atan2(y, x);
        
        return radiansToDegrees(radiansBearing)
    }
    
    
    
    static func fillStarUpto(rating rate : String , toArrayOf arr: [Any]) -> Void {
        
        let doubleRate = Double.getDouble(rate)
        let floorRate = doubleRate.rounded(FloatingPointRoundingRule.down)
        
        for (index, object) in arr.enumerated() {
            var actualImageView : UIImageView?
            var actualButton : UIButton?
            
            if let imageView  = object as? UIImageView {
                actualImageView = imageView
            } else {
                if let button  = object as? UIButton {
                    actualButton = button
                }
            }
            
            if (index + 1) <= Int(floorRate) {
                //                        FULL RATING CASE
                if actualImageView != nil {
                    actualImageView?.image = #imageLiteral(resourceName: "ratingfill")
                } else if actualButton != nil {
                    actualButton?.setImage(#imageLiteral(resourceName: "ratingfill"), for: .normal)
                }
            } else if Double(index + 1) >= doubleRate && doubleRate > Double(index) {
                //                        HALF RATING CASE
                if actualImageView != nil {
                    actualImageView?.image = #imageLiteral(resourceName: "ratingavrgfill")
                } else if actualButton != nil {
                    actualButton?.setImage(#imageLiteral(resourceName: "ratingavrgfill"), for: .normal)
                }
            } else {
                //                        NON RATING CASE
                if actualImageView != nil {
                    actualImageView?.image = #imageLiteral(resourceName: "ratingunfill")
                } else if actualButton != nil {
                    actualButton?.setImage(#imageLiteral(resourceName: "ratingunfill"), for: .normal)
                }
            }
        }
    }
    
    static func runInBackGround(code:@escaping ()->()){
        DispatchQueue.global(qos: .background).async {
            code()
        }
    }
    
    static func getStringDate(_ date: Date? , format:String?) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = format ?? "dd-MM-yyyy"
        if let date = date {
            return dateFormatter.string(from: date)
        } else {
            return ""
        }
    }
    
    static func getDecimalTill(_ decimalPoint : Int = 6, latlon: String?) -> String {
        let dblVal = Double(latlon ?? "") ?? 0
        let strValue = String(format: "%.\(decimalPoint)f", dblVal)
        return strValue
    }
}


extension AKHelper {
    
    
    static func openGoogleMap(fromSourceLat: String?, fromSourceLon :String? ,toDestinationLat: String?,toDestinationLon: String?) {
        if (UIApplication.shared.canOpenURL(NSURL(string:"comgooglemaps://")! as URL)) {
            UIApplication.shared.open(NSURL(string:
                                                "comgooglemaps://?saddr=\(fromSourceLat ?? ""),\(fromSourceLon ?? "")&daddr=\(toDestinationLat ?? ""),\(toDestinationLon ?? "")&directionsmode=driving")! as URL, options: [:], completionHandler: nil)
        } else {
            let url = "http://maps.apple.com/maps?saddr=\(fromSourceLat ?? ""),\(fromSourceLon ?? "")&daddr=\(toDestinationLat ?? ""),\(toDestinationLon ?? "")"
            if let directionUrl = URL.init(string: url) {
                if UIApplication.shared.canOpenURL(directionUrl) {
                    UIApplication.shared.open(directionUrl, options: [:], completionHandler: nil)
                } else {
                    // CommonUtils.showNotification(message: "Map not available.")
                    CommonUtils.showToast(message: "Map not available".localiz())
                }
            }
            
        }
    }
    
    static func calculateDistanceAndTime(
        sourceLatitude: Double,
        sourceLongitude: Double,
        destinationLatitude: Double,
        destinationLongitude: Double,
        callBack: @escaping ((String) -> Void)
    ) {
        let serverKey = "AIzaSyBz-rTWg0OHg5Xb4OBdqn93G8kiVwfllWI"
        let origin = "\(sourceLatitude),\(sourceLongitude)"
        let destination = "\(destinationLatitude),\(destinationLongitude)"
        let urlString = "https://maps.googleapis.com/maps/api/directions/json?origin=\(origin)&destination=\(destination)&mode=driving&key=\(serverKey)"
        
        guard let url = URL(string: urlString) else {
            print("Invalid URL")
            return
        }
        
        let session = URLSession(configuration: .default)
        let task = session.dataTask(with: url) { data, response, error in
            if let error = error {
                print("Error fetching route: \(error.localizedDescription)")
                return
            }
            
            guard
                let data = data,
                let json = try? JSONSerialization.jsonObject(with: data, options: .allowFragments) as? [String: Any],
                let routes = json["routes"] as? [[String: Any]],
                !routes.isEmpty,
                let legs = routes[0]["legs"] as? [[String: Any]],
                let duration = legs[0]["duration"] as? [String: Any],
                let distance = legs[0]["distance"] as? [String: Any],
                let time = duration["text"] as? String,
                //let dist = distance["text"] as? String,
                let distValue = distance["value"] as? Double
            else {
                print("Error parsing JSON or no routes found")
                return
            }
            
            DispatchQueue.main.async {
                // Localize the duration string
                let localizedTime = time
                let localizedDistance = (distValue)
                print(localizedTime)
                callBack(time)
            }
        }
        task.resume()
    }
}



