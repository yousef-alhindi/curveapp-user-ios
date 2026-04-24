//
//  CalenderVC.swift
//  CurveUserApp
//
//  Created by fluper on 20/11/24.
//

import UIKit

class CalenderVC: UIViewController {
    
    @IBOutlet weak var viewMonth: CustomView!{
        didSet{
            viewMonth.layer.cornerRadius = 12
            self.viewMonth.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        }
    }
    @IBOutlet weak var calenderCollectionView: UICollectionView!
    @IBOutlet weak var lblMothnAndYear: UILabel!
    @IBOutlet weak var btnPreviousMonth: UIButton!
    @IBOutlet weak var lblDaysLeft: UILabel!
    @IBOutlet weak var lblEndDate: UILabel!
    
    var currentMonth: Int = 0
    var currentYear: Int = 0
    var calendarDates: [CalendarDate] = []
    var arrCalenderdate: CalenderDatesModel?
    var orderId:String?
    var restroId:String?
    var selectedDates: [Date] = []
    var dateStatus: [Int] = []
    var playPauseData:CalenderDatesModel?
    var datesArray: [[String: Any]] = []
    var startDate:Int?
    var endDate:Int?
    var arrSelectedDate: [(Int, Int)] = []
    var arrCalenderDateList: [DateModel] = []
    
    struct CalendarDate {
        let day: String
        let date: Int
        let month: Int
        let year: Int
        var isSelected: Bool
        var isDisabled: Bool
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupCollectionViewLayout()
        let calendar = Calendar.current
        let today = Date()
        currentMonth = calendar.component(.month, from: today)
        currentYear = calendar.component(.year, from: today)
        generateMonthDates()
        updateMonthYearLabel()
        calenderCollectionView.reloadData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.getCalenderDatesApi(packageOrderId: orderId ?? "", restId: restroId ?? "")
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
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
    
    @IBAction func btnTapPlayPause(_ sender: UIButton) {
        self.playPausePackageApi(packageOrderID: orderId ?? "", restID: restroId ?? "")
    }
}

extension CalenderVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return calendarDates.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard indexPath.row < calendarDates.count else {
            return UICollectionViewCell()
        }
        let cell = calenderCollectionView.dequeueReusableCell(withReuseIdentifier: "CalendarCollectionCell", for: indexPath) as! CalendarCollectionCell
        let dateInfo = calendarDates[indexPath.row]
        
        cell.lblDate.text = "\(dateInfo.date)"
        cell.lblDate.textColor = dateInfo.isDisabled ? UIColor(hexString: "#DBDBDB") : UIColor.black
        
        if let date = Calendar.current.date(from: DateComponents(year: dateInfo.year, month: dateInfo.month, day: dateInfo.date)) {
            if arrCalenderDateList.contains(where: { Calendar.current.isDate($0.getDate()!, inSameDayAs: date) && $0.status == 1 }) {
                cell.imgCheckBox.image = UIImage(named: "checked_green")
            } else {
                cell.imgCheckBox.image = UIImage(named: "unchecked_two")
            }
        } else {
            cell.imgCheckBox.image = UIImage(named: "unchecked_two")
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let dateInfo = calendarDates[indexPath.row]
        guard !dateInfo.isDisabled else { return } // Prevent selection of disabled dates
        
        guard let startDate = startDate,
              let endDate = endDate,
              let currentDate = Calendar.current.date(from: DateComponents(year: dateInfo.year, month: dateInfo.month, day: dateInfo.date)) else { return }
        
        // Convert start and end dates from timestamp (milliseconds to Date)
        let startDateInDate = Date(timeIntervalSince1970: TimeInterval(startDate / 1000))
        let endDateInDate = Date(timeIntervalSince1970: TimeInterval(endDate / 1000))
        let timeStamp = currentDate.timeIntervalSince1970
        // Check if the current date is the start date
        if Calendar.current.isDate(currentDate, inSameDayAs: startDateInDate) {
            // Check if the start date is today or in the past, if so, prevent deselecting it
            if currentDate <= Date() {
                return // Do nothing, since it's today or in the past and cannot be deselected
            }
            // If the start date is in the future, allow it to be deselected or reselected
            if let index = arrCalenderDateList.firstIndex(where: { Calendar.current.isDate($0.getDate()!, inSameDayAs: currentDate) }) {
                // Deselect it and set status to 0
                if arrCalenderDateList[index].status == 0{
                    updateDateStatus(arrCalenderDateList[index].date, status: 1)
                }else {
                    updateDateStatus(arrCalenderDateList[index].date, status: 0)
                }
            } else {
                updateDateStatus(Int(timeStamp), status: 1)
            }
        } else {
            if currentDate >= startDateInDate && currentDate <= endDateInDate {
                if let index = arrCalenderDateList.firstIndex(where: { Calendar.current.isDate($0.getDate()!, inSameDayAs: currentDate) }) {
                    if arrCalenderDateList[index].status == 0{
                        updateDateStatus(arrCalenderDateList[index].date, status: 1)
                    }else {
                        updateDateStatus(arrCalenderDateList[index].date, status: 0)
                    }
                } else {
                    selectedDates.append(currentDate)
                    updateDateStatus(Int(timeStamp), status: 1)
                }
            } else {
                print("Selected date is out of the allowed range.")
            }
        }
        collectionView.reloadData()
    }

    // Method to update the date and its status
    func updateDateStatus(_ date: Int?, status: Int) {
        if let index = arrCalenderDateList.firstIndex(where: { $0.date == date }) {
            arrCalenderDateList[index].updateStatus(status: status)
            print(arrCalenderDateList, "--------------")
        } else {
            arrCalenderDateList.append(.init(date: date, status: 1))
            print( ">>>>>>>>>>>>>>", arrCalenderDateList)
        }
        self.calenderCollectionView.reloadData()
    }
}

//MARK: API Integration
extension CalenderVC {
    private func getCalenderDatesApi(packageOrderId: String, restId: String) {
        WebService.sharedInstance.getCalenderDates(packageOrderId: packageOrderId, restId: restId) { list in
            self.arrCalenderdate = list
            self.arrCalenderDateList = list.dates
            self.selectedDates = list.dates.compactMap { Date(timeIntervalSince1970: TimeInterval($0.date! / 1000)) }
            self.dateStatus = list.dates.compactMap{($0.status)}
            self.startDate = list.startDate
            self.endDate = list.endDate
            self.calenderCollectionView.reloadData()
        }
    }
    
    private func playPausePackageApi(packageOrderID:String, restID:String) {
        var date:[[String:Any]] = []
        self.arrCalenderDateList.forEach { dateModel in
            date.append(["date":dateModel.date ?? 0,
                         "status":dateModel.status ?? 0])
        }
        
        let param:[String:Any] = [APIKeys.packageOrderId:packageOrderID,
                                  APIKeys.restId:restID,
                                  APIKeys.dates:date
        ]
        WebService.sharedInstance.playPausePackage(dict: param) { add in
            self.playPauseData  = add
            self.getCalenderDatesApi(packageOrderId: self.orderId ?? "", restId: self.restroId ?? "")
        }
    }
}

extension CalenderVC{
    func updateMonthYearLabel() {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy" // Full month and year, e.g., "November 2024"
        let dateComponents = DateComponents(year: currentYear, month: currentMonth, day: 1)
        if let date = Calendar.current.date(from: dateComponents) {
            lblMothnAndYear.text = formatter.string(from: date)
        }
    }
    
    func generateMonthDates() {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE" // Weekday abbreviation, e.g., "Mon"
        
        // Get the first day of the current month
        guard let firstDayOfMonth = calendar.date(from: DateComponents(year: currentYear, month: currentMonth, day: 1)),
              let range = calendar.range(of: .day, in: .month, for: firstDayOfMonth) else { return }
        
        calendarDates.removeAll()
        
        // Get the weekday index for the first day of the month (adjusted for a Monday start)
        let firstWeekday = calendar.component(.weekday, from: firstDayOfMonth)
        let leadingEmptyDays = (firstWeekday + 5) % 7 // Adjust for Monday as the first day of the week (0-based)
        
        // Add leading empty days for the previous month
        if let previousMonthDate = calendar.date(byAdding: .month, value: -1, to: firstDayOfMonth),
           let previousMonthRange = calendar.range(of: .day, in: .month, for: previousMonthDate) {
            let previousMonthDays = Array(previousMonthRange.lowerBound..<(previousMonthRange.upperBound))
            let extraDays = previousMonthDays.suffix(leadingEmptyDays)
            
            for day in extraDays {
                let date = calendar.date(byAdding: .day, value: day, to: previousMonthDate)!
                calendarDates.append(CalendarDate(day: formatter.string(from: date), date: day, month: currentMonth - 1, year: currentYear - 1, isSelected: false, isDisabled: true))
            }
        }
        // Add days for the current month
        for day in range {
            let date = calendar.date(from: DateComponents(year: currentYear, month: currentMonth, day: day))!
            calendarDates.append(CalendarDate(day: formatter.string(from: date), date: day, month: currentMonth, year: currentYear, isSelected: false, isDisabled: false))
        }
        // Add trailing empty days for the next month
        let trailingEmptyDays = (7 - (calendarDates.count % 7)) % 7
        if let nextMonthDate = calendar.date(byAdding: .month, value: 1, to: firstDayOfMonth) {
            for i in 1...trailingEmptyDays {
                let nextMonthDay = i
                let date = calendar.date(byAdding: .day, value: nextMonthDay, to: nextMonthDate)!
                calendarDates.append(CalendarDate(day: formatter.string(from: date), date: nextMonthDay, month: currentMonth + 1, year: currentYear + 1, isSelected: false, isDisabled: true))
            }
        }
        // Reload the collection view to reflect the new dates
        calenderCollectionView.reloadData()
    }

    func setupCollectionViewLayout() {
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: calenderCollectionView.bounds.width / 7, height: 55) // 7 days per row
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 0
        calenderCollectionView.collectionViewLayout = layout
    }
}

class CalendarCollectionCell: UICollectionViewCell{
    @IBOutlet weak var imgCheckBox: UIImageView!
    @IBOutlet weak var lblDate: UILabel!
}
