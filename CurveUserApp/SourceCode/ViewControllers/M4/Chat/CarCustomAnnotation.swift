//
//  CarCustomAnnotation.swift
//  DarbUserApp
//
//  Created by FluperMac on 15/03/24.
//

import Foundation

import UIKit
import MapKit

class CarCustomAnnotation: MKPointAnnotation {
    var pinCustomImageName:String!
    var courseDegrees : Double!  // Change The Value for Rotating Car Image Position
}

class MarkerAnnotationView: MKAnnotationView {
    override var annotation: MKAnnotation? {
        willSet {
            guard let annotation = newValue as? CarCustomAnnotation else { return }
            image = UIImage.init(named: annotation.pinCustomImageName)
        }
    }
}
