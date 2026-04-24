//  BasicSetupProject
//
//  Created by Navanindra Vats on 02/12/23.
//

import UIKit
import Foundation

extension UIView {
    /// This is the function to get superViews of a view of a particular type
    func superview<T>(of type: T.Type) -> T? {
        return superview as? T ?? superview.flatMap { $0.superview(of: T.self) }
    }
    
    /// This is the function to get subViews of a view of a particular type
    func subViews<T : UIView>(type : T.Type) -> [T] {
        var all = [T]()
        for view in self.subviews {
            if let aView = view as? T {
                all.append(aView)
            }
        }
        return all
    }
    
    /// This is a function to get subViews of a particular type from view recursively. It would look recursively in all subviews and return back the subviews of the type T
    func allSubViewsOf<T : UIView>(type : T.Type) -> [T] {
        var all = [T]()
        
        func getSubview(view: UIView) {
            if let aView = view as? T {
                all.append(aView)
            }
            guard view.subviews.count > 0 else {
                return
            }
            view.subviews.forEach { getSubview ( view: $0 ) }
        }
        getSubview( view: self )
        return all
    }
    
    func addDashedBorder(color: UIColor, lineWidth: CGFloat, dashPattern: [NSNumber]) {
        if let sub = self.layer.sublayers {
            if let index = sub.firstIndex(where: {$0.name == "DashedBorder"}) {
                sub[index].removeFromSuperlayer()
                insert()
            } else {
                insert()
            }
        } else {
            insert()
        }
        
        func insert() {
            self.layoutIfNeeded()
            let borderLayer = CAShapeLayer()
            borderLayer.name = "DashedBorder"
            borderLayer.strokeColor = color.cgColor
            borderLayer.fillColor = nil
            borderLayer.lineWidth = lineWidth
            borderLayer.lineDashPattern = dashPattern

            let path = UIBezierPath(roundedRect: self.bounds, cornerRadius: self.layer.cornerRadius)
            borderLayer.path = path.cgPath
            
            self.layer.addSublayer(borderLayer)
        }
    }
}
