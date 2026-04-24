//
//  UIViewController.swift
//  ChorApp
//
//  Created by Navanindra Vats on 07/12/23.
//

import Foundation
import UIKit

private var initialTouchPoint: CGPoint = CGPoint(x: 0, y: 0)

extension UIViewController {
    
    
    public func showAlert(msg:String, completion:(()->())? = nil) {
        let alert = UIAlertController(title: Bundle.main.ApplicationName ?? "", message: msg, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: StringConstant.ok.value().localiz(), style: .default, handler: { _ in
           // self.logoutUser()
            completion?()
        }))
        self.present(alert, animated: true)
    }
    
    public func showSimpleAlert(msg:String, completion:(()->())? = nil) {
        let alert = UIAlertController(title: Bundle.main.ApplicationName ?? "", message: msg, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: StringConstant.ok.value().localiz(), style: .default, handler: { _ in
            self.logoutUser()
            completion?()
        }))
        self.present(alert, animated: true)
    }
    
    
    private func logoutUser() {
       // kSharedSceneDelegate.logoutUser()
    }
    
    func navigate(to controller : UIViewController) {
        self.navigationController?.pushViewController(controller, animated: true)
    }
    func presentVC(_ controller : UIViewController,withNavigation isNavigation: Bool = false,withAnimation isAnimate : Bool = true) {
        var vc = controller
        if (isNavigation) {
            let navigationController = UINavigationController(rootViewController: vc)
            navigationController.navigationBar.isHidden = true
            navigationController.modalPresentationStyle = .overCurrentContext
            vc = navigationController
        }
        self.present(vc, animated: isAnimate)
    }
    
    func formattedMinimumRate(from amount: Float?) -> String {
        let numberFormatter = NumberFormatter()
        numberFormatter.numberStyle = .decimal
        numberFormatter.usesGroupingSeparator = false
        numberFormatter.locale = Locale(identifier: "en_US")
        let value = Double(amount ?? 0)
        let hasFractionalPart = value.truncatingRemainder(dividingBy: 1) != 0
        numberFormatter.maximumFractionDigits = hasFractionalPart ? 2 : 0
        numberFormatter.minimumFractionDigits = hasFractionalPart ? 2 : 0
        let formattedString = numberFormatter.string(from: NSNumber(value: value))
        return formattedString ?? "0"
    }
    
    func twoControllerBack() {
        let viewControllers: [UIViewController] = self.navigationController!.viewControllers as [UIViewController]
        self.navigationController!.popToViewController(viewControllers[viewControllers.count - 3], animated: true)
    }
    
    func threeControllerBack() {
        let viewControllers: [UIViewController] = self.navigationController!.viewControllers as [UIViewController]
        self.navigationController!.popToViewController(viewControllers[viewControllers.count - 4], animated: true)
    }
    
    func setupGesture() {
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePanGesture(_:)))
        view.addGestureRecognizer(panGesture)
    }

    @objc private func handlePanGesture(_ sender: UIPanGestureRecognizer) {
        let touchPoint = sender.location(in: self.view?.window)
        
        switch sender.state {
        case .began:
            initialTouchPoint = touchPoint
            // You can save the original background color here if you want to restore it later
        case .changed:
            if touchPoint.y - initialTouchPoint.y > 0 { // Dragging down
                self.view.frame = CGRect(x: 0, y: touchPoint.y - initialTouchPoint.y, width: self.view.frame.width, height: self.view.frame.height)
                // Remove or change the background color while dragging
                self.view.backgroundColor = UIColor.clear // or any color you prefer
            }
        case .ended, .cancelled:
            if touchPoint.y - initialTouchPoint.y > 100 { // Threshold to dismiss
                self.dismiss(animated: true, completion: nil)
            } else {
                // Reset position if not dismissed and restore background color
                UIView.animate(withDuration: 0.3) {
                    self.view.frame = CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height)
                    // Restore the original background color here if needed
                    self.view.backgroundColor = UIColor(hexString: "1F1F1F").withAlphaComponent(0.25) // Or restore original color
                }
            }
        default:
            break
        }
    }

    
}
