//
//  OngoingOrderTableCell.swift
//  CurveUserApp
//
//  Created by fluper on 16/09/24.
//

import UIKit
import GoogleMaps
import CoreLocation
import GooglePlaces

class OngoingOrderTableCell: UITableViewCell, GMSMapViewDelegate {

    @IBOutlet weak var mapView: GMSMapView!{
        didSet{
            mapView.layer.cornerRadius = 10
            self.mapView.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        }
    }
    
    @IBOutlet weak var lblRestroName: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var lblDateTime: UILabel!
    @IBOutlet weak var imgOrderStatus: UIImageView!
    @IBOutlet weak var lblOrderID: UILabel!
    
    var trackOrderCallBack:(() -> ())?
    var cancelOrderCallBack:(() -> ())?
    var viewOrderCallBack:(() -> ())?
    var restroLat:Double?
    var restroLong: Double?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        let camera = GMSCameraPosition.camera(withLatitude: kSharedAppDelegate.latitude , longitude: kSharedAppDelegate.longitude , zoom: 12)
        self.mapView.camera = camera
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    func draw(){
        let lat = kSharedAppDelegate.latitude
        let long = kSharedAppDelegate.longitude
        AKHelper.getPolylineRoute1(fromSourceLat: String(restroLat ?? 0.0), fromSourceLon: String(restroLong ?? 0.0), toDestinationLat: (String(lat)), toDestinationLon: String(long ), map: mapView)
    }
    
    @IBAction func btnTapTrack(_ sender: UIButton) {
        self.trackOrderCallBack?()
    }
    
    
    @IBAction func btnTapCancel(_ sender: UIButton) {
        self.cancelOrderCallBack?()
    }
    
    @IBAction func btnTapViewOrder(_ sender: UIButton) {
        self.viewOrderCallBack?()
    }
    
}
