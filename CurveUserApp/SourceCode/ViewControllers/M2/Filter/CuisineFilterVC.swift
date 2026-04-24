//
//  CuisineFilterVC.swift
//  CurveUserApp
//
//  Created by fluper on 10/06/24.
//

import UIKit

class CuisineFilterVC: UIViewController {
    @IBOutlet weak var viewTop: UIView!{
        didSet{
            viewTop.layer.cornerRadius = 30
            self.viewTop.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        }
    }
    
    @IBOutlet weak var cuisineCollectionView: UICollectionView!
    @IBOutlet var dismissView: UIView!
    
    var arrCuisionList: [cuisineListModel] = []
    var selectedCategoryIndices: [Int] = []
    var cuisineArrayName = String()
    var resetCallBack:(()->())?
    var applyCallBack: ((String) -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupGesture()
        self.restoreSelectedIndices()
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissViewTapped))
               dismissView.addGestureRecognizer(tapGesture)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.getCuisineApi()
    }
    
    func saveSelectedIndices() {
        UserDefaults.standard.set(selectedCategoryIndices, forKey: "selectedCategoryIndices")
    }
    
    func restoreSelectedIndices() {
            if let selectedCategoryIndices = UserDefaults.standard.array(forKey: "selectedCategoryIndices") as? [Int] {
                self.selectedCategoryIndices = selectedCategoryIndices
            }
        }
    
    @objc func dismissViewTapped() {
           self.dismiss(animated: true, completion: nil)
       }
    
    @IBAction func btnTapback(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
    
    @IBAction func btnTapApply(_ sender: UIButton) {
        self.dismiss(animated: true)
        self.applyCallBack?(cuisineArrayName)
        saveSelectedIndices()
    }
    
    @IBAction func btnTapReset(_ sender: UIButton) {
        self.dismiss(animated: true)
        self.resetCallBack?()
    }
}

extension CuisineFilterVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return arrCuisionList.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let obj = arrCuisionList[indexPath.item]
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CuisineCollectionCell", for: indexPath) as! CuisineCollectionCell
        cell.lblCuisine.text = obj.cuisineName
        
        guard let resCategory = obj.cuisineName else { return cell }
        
        if selectedCategoryIndices.contains(indexPath.row) {
            cell.imgCheck.image = UIImage(named: "check_box")
            
            if !cuisineArrayName.contains(resCategory) {
                if !cuisineArrayName.isEmpty {
                    cuisineArrayName += ", \(resCategory)"
                } else {
                    cuisineArrayName = resCategory
                }
            }
        } else {
            cell.imgCheck.image = UIImage(named: "uncheck_box")
            
            if let range = cuisineArrayName.range(of: resCategory) {
                cuisineArrayName.removeSubrange(range)
                cleanCuisineArrayName()
            }
        }
        return cell
    }

    private func cleanCuisineArrayName() {
        cuisineArrayName = cuisineArrayName
            .replacingOccurrences(of: ", ,", with: ",")      // Handle consecutive commas
            .replacingOccurrences(of: ", ", with: ",")       // Remove space after comma
            .replacingOccurrences(of: ",$", with: "", options: .regularExpression)  // Remove trailing comma
            .replacingOccurrences(of: "^,", with: "", options: .regularExpression)  // Remove leading comma
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if let index = selectedCategoryIndices.firstIndex(of: indexPath.row) {
            selectedCategoryIndices.remove(at: index)
        } else {
            selectedCategoryIndices.append(indexPath.row)
        }
        collectionView.reloadItems(at: [indexPath])
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: cuisineCollectionView.layer.frame.width / 2 - 15, height: 32)
    }
}
extension CuisineFilterVC{
    private func getCuisineApi() {
        WebService.sharedInstance.Cuisine { list in
            self.arrCuisionList = list
            self.cuisineCollectionView.reloadData()
        }
    }
}

class CuisineCollectionCell: UICollectionViewCell{
    @IBOutlet weak var lblCuisine: UILabel!
    @IBOutlet weak var imgCheck: UIImageView!
    
}
