//
//  ViewOrderDetailVC.swift
//  CurveUserApp
//
//  Created by fluper on 18/11/24.
//

import UIKit

class ViewOrderDetailVC: UIViewController {

    @IBOutlet weak var tblMenuList: TableViewDynamicHeight!
    @IBOutlet weak var viewCaloryDesign: CustomView!
    @IBOutlet weak var viewProtein: UIView!
    @IBOutlet weak var viewCarbs: UIView!{
        didSet{
            self.viewCarbs.layer.cornerRadius = 3
            self.viewCarbs.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMaxXMaxYCorner]
        }
    }
    @IBOutlet weak var viewFat: UIView!
    {
        didSet{
            self.viewFat.layer.cornerRadius = 3
            self.viewFat.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMaxXMaxYCorner]
        }
    }
    @IBOutlet weak var imgCalender: UIImageView!
    @IBOutlet weak var proteinWidth: NSLayoutConstraint!
    @IBOutlet weak var carbsWidth: NSLayoutConstraint!
    @IBOutlet weak var fatWidth: NSLayoutConstraint!
    @IBOutlet weak var dateCollectionView: UICollectionView!
    @IBOutlet weak var lblMonth: UILabel!
    @IBOutlet weak var viewMigrate: CustomView!
    @IBOutlet weak var btnCalender: UIButton!
    @IBOutlet weak var lblRestroName: UILabel!
    @IBOutlet weak var lblLocation: UILabel!
    @IBOutlet weak var lblRating: UILabel!
    @IBOutlet weak var lblCalory: UILabel!
    @IBOutlet weak var lblProtineGm: UILabel!
    @IBOutlet weak var lblPreotinePercentage: UILabel!
    @IBOutlet weak var lblCarbsGm: UILabel!
    @IBOutlet weak var lblCarbsPercentage: UILabel!
    @IBOutlet weak var lblFatGm: UILabel!
    @IBOutlet weak var lblFatPercentage: UILabel!
    @IBOutlet weak var imgRestaurant: UIImageView!
    
    struct CalendarDate {
        let day: String
        let date: Int
        let month: Int  // Add the month property
        let year: Int   // Add the year property
        var isSelected: Bool
    }
    
    var currentMonth: Int = 0
    var currentYear: Int = 0
    var calendarDates: [CalendarDate] = []
    var ViewOrderScreenType = 0
    var orderId:String?
    var restroId:String?
    var orderDetail:FoodPackageOrderDetailsModel?
    var selectedCalenderdate:CalenderDatesModel?
    var menuDetais:MenuListModel?

    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUpTableView()
        let calendar = Calendar.current
           let today = Date()
           currentMonth = calendar.component(.month, from: today)
           currentYear = calendar.component(.year, from: today)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1, execute: {
            self.generateMonthDates()
        })
          
        self.updateMonthYearLabel()
        self.dateCollectionView.reloadData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.setUpUI()
        self.getOrderDetailApi(orderID: orderId ?? "", restroID: restroId ?? "")
    }
    
    func setUPData(){
        self.lblRestroName.text = orderDetail?.restName
        self.lblRating.text = String.getString(orderDetail?.ratingStar) + "  |  " + String.getString(orderDetail?.ratingByUsers) + " Ratings".localiz()
        self.lblLocation.text = (orderDetail?.restAddress?.address ?? "") + "  |  " + String.getString(orderDetail?.totalKm)
        self.imgRestaurant.sd_setImage(with: URL(string: String.getString(orderDetail?.restImage)), placeholderImage: UIImage(named: "food_package"), options: .highPriority, completed: nil)
        self.lblProtineGm.text = "(" + String.getString(orderDetail?.totalProtein) + "g)"
        self.lblPreotinePercentage.text = String.getString(orderDetail?.proteinPercentage) + "%"
        self.lblCarbsGm.text = "(" + String.getString(orderDetail?.totalcarbs) + "g)"
        self.lblCarbsPercentage.text = String.getString(orderDetail?.carbsPercentage) + "%"
        self.lblFatGm.text = "(" + String.getString(orderDetail?.totalfat) + "g)"
        self.lblFatPercentage.text = String.getString(orderDetail?.fatPercentage) + "%"
        self.lblCalory.text = String.getString(orderDetail?.totalCalories)
        
        //MARK: setUpCalory
        let fatPercentage = Double(orderDetail?.fatPercentage ?? "") ?? 0
        let carbsPercentage = Double(orderDetail?.carbsPercentage ?? "") ?? 0
        let proteinPercentage = Double(orderDetail?.proteinPercentage ?? "") ?? 0
        
        let totalWidth = 300.0
        let protein = totalWidth * proteinPercentage / 100
        self.proteinWidth.constant = CGFloat(protein)
        let carbs = totalWidth * carbsPercentage / 100
        self.carbsWidth.constant = CGFloat(carbs)
        let fat = totalWidth * fatPercentage / 100
        self.fatWidth.constant = CGFloat(fat)
        
        if orderDetail?.isMigrate == true || orderDetail?.suspended == true{
            viewMigrate.isHidden = true
            btnCalender.isHidden = true
        }else{
            viewMigrate.isHidden = false
            btnCalender.isHidden = false
        }
    }
    
    func setUpUI(){
        if ViewOrderScreenType == 0{
            viewMigrate.isHidden = false
            btnCalender.isHidden = false
        }else if ViewOrderScreenType == 1{
            viewMigrate.isHidden = true
            btnCalender.isHidden = true
        }
    }
    
    func setUpTableView(){
        tblMenuList.register(UINib(nibName: "CustomHeaderView", bundle: nil), forHeaderFooterViewReuseIdentifier: "CustomHeaderView")
        tblMenuList.register(UINib(nibName: FullMenuTableCell.identifier, bundle: nil), forCellReuseIdentifier: FullMenuTableCell.identifier)
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapMigrate(_ sender: UIButton) {
        let vc = MigratePackageVC.instantiate(fromAppStoryboard: .FoodPackage)
        vc.migrateScreenType = 0
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapCalender(_ sender: UIButton) {
        let vc = CalenderVC.instantiate(fromAppStoryboard: .FoodPackage)
        vc.orderId = orderId
        vc.restroId = restroId
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTapPreviousMonth(_ sender: UIButton) {
            if currentMonth == 1 {
                currentMonth = 12
                currentYear -= 1
            } else {
                currentMonth -= 1
            }
            generateMonthDates()
            updateMonthYearLabel()
    }
    
    @IBAction func btnTapNextMonth(_ sender: UIButton) {
           if currentMonth == 12 {
               currentMonth = 1
               currentYear += 1
           } else {
               currentMonth += 1
           }
           generateMonthDates()
           updateMonthYearLabel()
    }
}

extension ViewOrderDetailVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
            return calendarDates.count
        }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "SelectDateCollectionViewCell", for: indexPath) as! SelectDateCollectionViewCell
        
        let dateInfo = calendarDates[indexPath.row]
        cell.lblDays.text = dateInfo.day // Weekday
        cell.lblDate.text = "\(dateInfo.date)" // Date number
        // Get the current date and month
        let calendar = Calendar.current
        let today = Date()
        let currentDay = calendar.component(.day, from: today) // Today's day number
        let currentMonth = calendar.component(.month, from: today) // Current month
        let currentYear = calendar.component(.year, from: today) // Current year
        // Check if the date is in the current month and year
        let dateComponents = DateComponents(year: dateInfo.year, month: dateInfo.month, day: dateInfo.date)
        guard let date = calendar.date(from: dateComponents) else {
            return cell // Return the cell if the date couldn't be created
        }
        // Set default background before checking conditions
        cell.viewDate.backgroundColor = .lightGray
        cell.lblDate.textColor = .black
        // First, check if the date is today's date and always set it to green
        if dateInfo.month == currentMonth && dateInfo.year == currentYear && dateInfo.date == currentDay {
            cell.viewDate.backgroundColor = .systemGreen
            cell.lblDate.textColor = .white
        } else {
            // Check if the date is in the past (for non-today dates)
            if date < today {
                // Past date, show in light grey
                cell.viewDate.backgroundColor = UIColor(hexString: "0B0B0B").withAlphaComponent(0.1)
                cell.lblDate.textColor = .black
            }
            // Check if the date matches the selected dates from API
            if let selectedDates = selectedCalenderdate?.dates {
                for selectedDate in selectedDates {
                    let selectedDateTimestamp = selectedDate.date
                    let selectedDateDate = Date(timeIntervalSince1970: TimeInterval(selectedDateTimestamp! / 1000)) // Convert to Date object
                    // Ensure the status is 1 before highlighting the date
                    if selectedDate.status == 1 && calendar.isDate(date, inSameDayAs: selectedDateDate) {
                        // If the date matches and status is 1, highlight it
                        cell.viewDate.backgroundColor = UIColor(hexString: "#E8F8F2")
                        cell.lblDate.textColor = UIColor(hexString: "#33BD8C")
                    }
                }
            }
        }
        return cell
    }
}

extension ViewOrderDetailVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if  menuDetais?.packageDetails?.categories?[section].totalItems?.count == 0{
           return 0
        }else{
            return 1
        }
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return menuDetais?.packageDetails?.categories?.count ?? 0
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 34
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let obj = menuDetais?.packageDetails?.categories?[indexPath.row].totalItems?[indexPath.row]
        let obj1 = menuDetais?.packageDetails?.categories?[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "FullMenuTableCell", for: indexPath) as! FullMenuTableCell
        cell.lblName.text = obj?.itemName
        cell.lblDesc.text = (obj?.description ?? "") + " ...More"
        cell.imgItem.sd_setImage(with: URL(string:obj?.image ?? ""), placeholderImage: UIImage(named: "food_package"), options: .highPriority, completed: nil)
        cell.lblCalories.text = (obj?.calories ?? "") + " cal"
        cell.lblProtein.text = (obj?.protein ?? "") + "g"
        cell.lblFat.text = (obj?.fat ?? "") + "g"
        cell.lblCarbs.text = (obj?.carbs ?? "") + "g"
        if orderDetail?.isMigrate == true || orderDetail?.suspended == true{
            cell.btnSubstitute.isUserInteractionEnabled = false
            cell.btnShuffle.isUserInteractionEnabled = false
        }else{
            cell.btnSubstitute.isUserInteractionEnabled = true
            cell.btnShuffle.isUserInteractionEnabled = true
        }
        cell.moreCallBack = {
            let vc = ItemDetailVC.instantiate(fromAppStoryboard: .FoodPackage)
            vc.cal = obj?.calories ?? ""
            vc.protine = obj?.protein ?? ""
            vc.carbs = obj?.carbs ?? ""
            vc.fat = obj?.fat ?? ""
            vc.desc = obj?.description ?? ""
            self.navigationController?.present(vc, animated: true)
        }
        cell.substituteCallBack = {
            let vc = SubstitutePopupVC.instantiate(fromAppStoryboard: .FoodPackage)
            vc.substituteItems = obj1?.substituteItems ?? []
            vc.saveCallBack = { substituteItemId in
                self.selectSubstituteItemApi(packageOrderID: self.orderId ?? "", categoryId: obj1?._id ?? "", mainItemId: obj?._id ?? "", substituteItemId: substituteItemId, restID: self.restroId ?? "")
            }
            self.navigationController?.present(vc, animated: true)
        }
        
        cell.shuffleCallBack = {
            self.shuffleItemApi(orderID: self.orderId ?? "", restroID: self.restroId ?? "", categoryID: obj1?._id ?? "")
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
            let headerView = tableView.dequeueReusableHeaderFooterView(withIdentifier: "CustomHeaderView") as! CustomHeaderView
        headerView.sectionHeaderLabel.text = menuDetais?.packageDetails?.categories?[section].category
        headerView.viewHeader.backgroundColor = UIColor(hexString: "#F8F8F8")
            return headerView
       
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}
//MARK: API Integration
extension ViewOrderDetailVC{
    private func getCalenderDatesApi(packageOrderId: String, restId: String) {
        WebService.sharedInstance.getCalenderDates(packageOrderId: packageOrderId, restId: restId) { list in
            self.selectedCalenderdate = list
            self.dateCollectionView.reloadData()
        }
    }
    
    private func getOrderDetailApi(orderID: String, restroID:String) {
        WebService.sharedInstance.getFoodPackageOrderDetail(orderId: orderID, restroID: restroID){ list in
            self.orderDetail = list
            self.setUPData()
            kSharedAppDelegate.packageOrderId = list._id
            kSharedAppDelegate.restaurantId = list.restId
            self.getCalenderDatesApi(packageOrderId: self.orderId ?? "", restId: self.restroId ?? "" )
            self.getMenuDetailApi(orderID: self.orderId ?? "", restroID: self.restroId ?? "")
        }
    }
    
    private func getMenuDetailApi(orderID: String, restroID:String) {
        WebService.sharedInstance.getMenuDetails(orderId: orderID, restId: restroID){ list in
            self.menuDetais = list
            self.tblMenuList.reloadData()
        }
    }
    private func shuffleItemApi(orderID: String, restroID:String, categoryID:String) {
        WebService.sharedInstance.shuffleItems(orderId: orderID, restId: restroID, categoryId: categoryID){ list in
            self.menuDetais = list
            self.getMenuDetailApi(orderID: self.orderId ?? "", restroID: self.restroId ?? "")
        }
    }
    
    private func selectSubstituteItemApi(packageOrderID:String, categoryId:String, mainItemId:String, substituteItemId:String, restID:String) {
        let param:[String:Any] = [APIKeys.packageOrderId:packageOrderID,
                                  APIKeys.categoryId:categoryId,
                                  APIKeys.mainItemId:mainItemId,
                                  APIKeys.substituteItemId:substituteItemId,
                                  APIKeys.restId:restID
        ]
        WebService.sharedInstance.selectSubstituteItem(dict: param) { add in
            self.menuDetais  = add
            self.getMenuDetailApi(orderID: self.orderId ?? "", restroID: self.restroId ?? "")
        }
    }
}
extension ViewOrderDetailVC{
    func updateMonthYearLabel() {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy" // Full month and year, e.g., "November 2024"
        let dateComponents = DateComponents(year: currentYear, month: currentMonth, day: 1)
        if let date = Calendar.current.date(from: dateComponents) {
            lblMonth.text = formatter.string(from: date)
        }
    }

//    func generateMonthDates() {
//        let formatter = DateFormatter()
//        formatter.dateFormat = "EEE" // Short weekday format (e.g., "Mon", "Tue")
//        let calendar = Calendar.current
//        let today = Date()
//        // Create a date for the 1st day of the current month and year
//        let firstDayOfMonth = calendar.date(from: DateComponents(year: currentYear, month: currentMonth, day: 1))!
//        // Get the range of days in the current month
//        guard let range = calendar.range(of: .day, in: .month, for: firstDayOfMonth) else { return }
//        calendarDates.removeAll()
//        // Get the current day
//        let currentDay = calendar.component(.day, from: today)
//        // Iterate through each day in the current month
//        for day in range {
//            if let date = calendar.date(bySetting: .day, value: day, of: firstDayOfMonth) {
//                let weekday = formatter.string(from: date)
//                // Append each day as a CalendarDate with the current month and year
//                calendarDates.append(
//                    CalendarDate(
//                        day: weekday,
//                        date: day,
//                        month: currentMonth,
//                        year: currentYear,
//                        isSelected: day == currentDay
//                    )
//                )
//            }
//        }
//        dateCollectionView.reloadData()
//    }
    func generateMonthDates() {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE" // Short weekday format (e.g., "Mon", "Tue")
        let calendar = Calendar.current
        let today = Date()

        // Create a date for the 1st day of the current month and year
        let firstDayOfMonth = calendar.date(from: DateComponents(year: currentYear, month: currentMonth, day: 1))!

        // Get the range of days in the current month
        guard let range = calendar.range(of: .day, in: .month, for: firstDayOfMonth) else { return }

        // Clear previous dates
        calendarDates.removeAll()

        // Get the current day and calculate the start of the current week
        let currentDay = calendar.component(.day, from: today)

        // Find the start of the current week (Sunday or Monday, based on your needs)
        let weekday = calendar.component(.weekday, from: today)
        let daysToStartOfWeek = weekday - calendar.firstWeekday
        let currentWeekStart = calendar.date(byAdding: .day, value: -daysToStartOfWeek, to: today)!

        // Create a temporary array to hold the days of the month
        var monthDates: [CalendarDate] = []

        // Iterate through each day in the current month
        for day in range {
            if let date = calendar.date(bySetting: .day, value: day, of: firstDayOfMonth) {
                let weekday = formatter.string(from: date)

                // Append each day as a CalendarDate
                monthDates.append(
                    CalendarDate(
                        day: weekday,
                        date: day,
                        month: currentMonth,
                        year: currentYear,
                        isSelected: day == currentDay
                    )
                )
            }
        }

        // Now, calculate the first date that should be visible in the calendar
        var adjustedDates: [CalendarDate] = []

        // Find the index of the first date of the current week (or before)
        for (index, date) in monthDates.enumerated() {
            guard let dateValue = calendar.date(bySetting: .day, value: date.date, of: firstDayOfMonth) else { continue }
            if dateValue >= currentWeekStart {
                // Once we reach the current week's start, add all subsequent dates
                adjustedDates.append(contentsOf: monthDates[index...])
                break
            }
        }

        // Now, include the earlier dates before the current week
        let earlierDates = monthDates.prefix { date in
            guard let dateValue = calendar.date(bySetting: .day, value: date.date, of: firstDayOfMonth) else { return false }
            return dateValue < currentWeekStart
        }

        // Combine earlier dates and the adjusted dates to show the full month starting from the current week
        calendarDates = earlierDates + adjustedDates

        // Reload the collection view to display all the dates with the current week at the start
        dateCollectionView.reloadData()

        // Optional: Scroll to the selected date (if needed)
        if let selectedIndex = calendarDates.firstIndex(where: { $0.isSelected }) {
            dateCollectionView.scrollToItem(at: IndexPath(item: selectedIndex, section: 0), at: .centeredHorizontally, animated: true)
        }
    }

}
