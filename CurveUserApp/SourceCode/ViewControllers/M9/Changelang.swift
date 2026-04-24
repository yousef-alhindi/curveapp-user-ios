//
//  Changelang.swift
//  CurveUserApp
//
//  Created by Himanshu Gupta on 14/11/25.
//

import UIKit

class Changelang: UIViewController {
    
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
        CommonUtils.showHud(show: true)
        // Delay 2 seconds then navigate
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            kSharedSceneDelegate.navigateToHomeVcSelecterIndex(selectedIndex: 0)
            self.navigationController?.popViewController(animated: true)
            CommonUtils.showHud(show: false)
        }
        //        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func tapBack(_ sender: Any) {
        kSharedSceneDelegate.navigateToHomeVcSelecterIndex(selectedIndex:3)
        self.navigationController?.popViewController(animated:true)
    }
    
    private func setupLanguage() {
        //MARK: Actual is Arabic language used (hi is use only dummy)
        if LanguageManager.shared.currentLanguage == .ar {
            self.imgArabic.image = UIImage(named: "selected")
            self.imgEnglish.image = UIImage(named: "unselected")
        }else{
            self.imgEnglish.image = UIImage(named: "selected")
            self.imgArabic.image = UIImage(named: "unselected")
        }
    }
}
