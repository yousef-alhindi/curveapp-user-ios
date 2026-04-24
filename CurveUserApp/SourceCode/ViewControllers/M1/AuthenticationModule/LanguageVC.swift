//
//  LanguageVC.swift
//  CurveUserApp
//
//  Created by fluper on 22/04/24.
//

import UIKit

class LanguageVC: UIViewController {

    @IBOutlet weak var imgEnglish: UIImageView!
    @IBOutlet weak var imgArabic: UIImageView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        print(LanguageManager.shared.currentLanguage)
        kSharedUserDefaults.setAppInstalled(installed: true)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.setupLanguage()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        self.setupLanguage()
    }
    
    @IBAction func btnTapSelectLanguage(_ sender: UIButton) {
        switch sender.tag {
        case 0:
            LanguageManager.shared.setLanguage(language: .en)
            self.imgEnglish.image = UIImage(named: "selected")
            self.imgArabic.image = UIImage(named: "unselected")
            
        case 1:
            LanguageManager.shared.setLanguage(language: .ar)
            self.imgArabic.image = UIImage(named: "selected")
            self.imgEnglish.image = UIImage(named: "unselected")
        default:
            break
        }
    }

    @IBAction func btnTapSubmit(_ sender: UIButton) {
        let vc = LoginSignUpVC.instantiate(fromAppStoryboard: .Main)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    private func setupLanguage() { //MARK: Actual is Arabic language used (hi is use only dummy)
        if LanguageManager.shared.currentLanguage == .ar {
            self.imgArabic.image = UIImage(named: "selected")
            self.imgEnglish.image = UIImage(named: "unselected")
        }else{
            self.imgEnglish.image = UIImage(named: "selected")
            self.imgArabic.image = UIImage(named: "unselected")
        }
    }
    
}
