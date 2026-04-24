//
//  SurveyFifthStepVC.swift
//  CurveUserApp


import UIKit

class SurveyFifthStepVC: UIViewController {

    @IBOutlet weak var physicalActivityTable: UITableView!
    
    var selectedIndex = 0
    var titleArr = ["I barely exercise or don't at all", "I exercise 1 to 3 times a week", "I exercise 4 to 6 times a week", "I do daily intense workouts"]
    var calValue: caloryModel?
    var calory:Double?
    
    var gender:String?
    var age:String?
    var height:Int?
    var presentWeight:Int?
    var activityLevel = "lightlyActive"
    var goal:String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        physicalActivityTable.dataSource = self
        physicalActivityTable.delegate = self
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapNext(_ sender: Any) {
        self.getCaloriInTakeApi(gender: gender ?? "", age: Int.getInt(age), height: height ?? 0, presentWeight: presentWeight ?? 0, activityLevel: activityLevel, goal: goal ?? "", lat: kSharedAppDelegate.latitude, long: kSharedAppDelegate.longitude)
    }
    
    @IBAction func btnTapBottomBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension SurveyFifthStepVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 4
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "PhysicalActivityTableCell", for: indexPath) as! PhysicalActivityTableCell
        cell.physicalActivityLabel.text = titleArr[indexPath.row]
        
        if selectedIndex == 0{
            activityLevel = "lightlyActive"
        }else if selectedIndex == 1{
            activityLevel = "moderatelyActive"
        }else if selectedIndex == 2{
            activityLevel = "veryActive"
        }else if selectedIndex == 3{
            activityLevel = "superActive"
        }
        
        if selectedIndex == indexPath.row {
            cell.physicalActivityView.backgroundColor = UIColor(hexString: "#E8F8F2")
            cell.physicalActivityLabel.textColor = UIColor(hexString: "#33BD8C")
        } else {
            cell.physicalActivityView.backgroundColor = UIColor(hexString: "#F8F8F8")
            cell.physicalActivityLabel.textColor = UIColor(hexString: "#9D9D9D")
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedIndex = indexPath.row
        self.physicalActivityTable.reloadData()
    }
}
extension SurveyFifthStepVC{
    private func getCaloriInTakeApi(gender:String, age:Int, height:Int, presentWeight:Int, activityLevel:String, goal:String, lat:Double, long:Double) {
        WebService.sharedInstance.getCaloriTnTake(gender: gender, age: age, height: height, presentWeight: presentWeight, activityLevel: activityLevel, goal: goal, lat: lat, long: long) { list in
            self.calValue = list
            self.calory = list.caloricIntake
            kSharedAppDelegate.caloryInTake = String.getString(self.calory)
            kSharedAppDelegate.goal = list.goal
            let vc = SurveyPopUpVC.instantiate(fromAppStoryboard: .FoodPackage)
            vc.calory = self.calory
            vc.totalPackagesCount = list.totalPackages
            vc.showAllRestCallBack = {
                let vc = AllSevicesVC.instantiate(fromAppStoryboard: .Home)
                vc.serviceScreenType = 1
                self.navigationController?.pushViewController(vc, animated: true)
            }
            self.navigationController?.present(vc, animated: true)
        }
    }
}
