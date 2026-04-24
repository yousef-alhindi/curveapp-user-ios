//
//  GymPackageTableCell.swift
//  CurveUserApp
//
//  Created by Shweta Singh on 17/05/25.
//

import UIKit

class GymPackageTableCell: UITableViewCell {
    
    @IBOutlet weak var imgGymPackage: UIImageView!{
        didSet{
            imgGymPackage.layer.cornerRadius = 14
            self.imgGymPackage.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        }
    }
    @IBOutlet weak var lblPackageName: UILabel!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var lblDescription: UILabel!
    @IBOutlet weak var lblTermCondition: UILabel!
    @IBOutlet weak var durationCollectionView: UICollectionView!
    
    var durations:[durationsModel] = []
    var addGymPackageCallBack:((Int?, Double)->())?
    var durationId:String?
    var packageDuration:Int?
    var selectedIndex = -1
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.setUpCollectionView()
    }
    
    func setUpCollectionView(){
        self.durationCollectionView.delegate = self
        self.durationCollectionView.dataSource = self
        self.durationCollectionView.register(GymPackageDurationCollectionCell.nib, forCellWithReuseIdentifier: GymPackageDurationCollectionCell .identifier)
    }
}

extension GymPackageTableCell: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return durations.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let obj = durations[indexPath.row]
        let cell = durationCollectionView.dequeueReusableCell(withReuseIdentifier: "GymPackageDurationCollectionCell", for: indexPath) as! GymPackageDurationCollectionCell
        cell.lblMonthCount.text = String.getString(obj.duration) + " Month".localiz()
        
        if selectedIndex == indexPath.row{
            cell.viewBackground.backgroundColor = UIColor(hexString: "#33BD8C")
            cell.lblMonthCount.textColor = .white
        }else{
            cell.viewBackground.backgroundColor = UIColor(hexString: "#EEEEEE")
            cell.lblMonthCount.textColor = .black
        }
        
        if obj._id == durationId && obj.duration == packageDuration {
            cell.viewBackground.backgroundColor = UIColor(hexString: "#33BD8C") // Selected state
            cell.lblMonthCount.textColor = .white
        } else {
            cell.viewBackground.backgroundColor = UIColor(hexString: "#EEEEEE") // Default state
            cell.lblMonthCount.textColor = .black
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let obj = durations[indexPath.row]
        selectedIndex = indexPath.row
        self.durationCollectionView.reloadData()
        addGymPackageCallBack?(obj.duration, obj.price ?? 0)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 92, height: 30)
    }
}
