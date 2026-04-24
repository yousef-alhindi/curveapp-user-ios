import UIKit
import SDWebImage

class BaseViewC: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
    }
}
extension UINavigationController {

    override public func viewDidLoad() {
        super.viewDidLoad()
        interactivePopGestureRecognizer?.delegate = nil
    }

}
