//
//  ScheduleOrderVC.swift
//  CurveUserApp
//
//  Created by fluper on 20/09/24.
//

import UIKit
import FSCalendar
var objTimeModel = TimeModel()
class TimeModel:NSObject {
    var amPm :String?
    var hour, min : Int?
}

protocol DateProtocol2{
    func passingSelectedDate2(selectDate : String, selectDateTimestap: String, selectedTime : String, forPickUpOrDrop : String)
}

class ScheduleOrderVC: UIViewController {
    let hourArray = Array(0...12)
    let minnArray = Array(0...60)
    let amArray = ["AM","PM"]
    var selectedHours = 0
    var selectedMin = 0
    var selectedAmPM = "AM"
    var currentMin = 0
    var currentHour = 0
    var fromSelectedTime = ""
    var toSelectedTime = ""
    var isPickOrDrop = ""
    var hour = 0
    var min = 0
    
    //for next and previous page
    private var currentPage: Date?
    private lazy var today: Date = {
        return Date()
    }()
    
    var selectedDate = ""
    private var selectedDatee: Date = Date()
    var delegateObject : DateProtocol2?
    
    
    private lazy var dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "MMM yyyy"
        return df
    }()
    
    @IBOutlet weak var calendar: FSCalendar!
    @IBOutlet weak var previousButton: UIButton!
    
    @IBOutlet weak var minPicker: UIPickerView!
    @IBOutlet weak var hoursPicker: UIPickerView!
    @IBOutlet weak var amPmPicker: UIPickerView!
    @IBOutlet weak var pickerView: UIView!
    @IBOutlet weak var btnSchedule: UIButton!
    @IBOutlet weak var scroolView : UIScrollView!
    
    var dateTimeCallBack:((String, String)->())?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUpCalendar()
        
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        objTimeModel.hour = selectedHours
        objTimeModel.min = selectedMin
        objTimeModel.amPm = selectedAmPM
    }
  
    func validateTime(fromTime: String, toTime: String) -> Bool {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "h:mm a"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        if let fromDate = dateFormatter.date(from: fromTime),
           let toDate = dateFormatter.date(from: toTime) {
            if fromDate < toDate {
                return true // Valid time range
            } else {
                return false
            }
        } else {
            return false // Invalid time format
        }
    }
    @IBAction func btnTapMinChange(_ sender: UIButton) {
        if sender.tag == 0{
            if currentMin == -1{
                return
            }
            currentMin -= 1
            self.selectedMin = currentMin
        } else {
            if currentMin == 60{
                return
            }
            currentMin += 1
            self.selectedMin = currentMin
        }
        minPicker.selectRow(currentMin, inComponent: 0, animated: true)
    }
    
    @IBAction func btnTapHoursChange(_ sender: UIButton) {
        if sender.tag == 0{
            if currentHour == -1{
                return
            }
            currentHour -= 1
            self.selectedHours = currentHour
        } else {
            if currentHour == 12{
                return
            }
            currentHour += 1
            self.selectedHours = currentHour
        }
        hoursPicker.selectRow(currentHour, inComponent: 0, animated: true)
    }

    @IBAction func btnTapback(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnTapNext(_ sender : UIButton){
        self.moveCurrentPage(moveUp: true)
    }
    
    @IBAction func btnTapPrevious(_ sender : UIButton){
        self.moveCurrentPage(moveUp: false)
    }
    
    private func moveCurrentPage(moveUp: Bool) {
        let calendar = Calendar.current
        var dateComponents = DateComponents()
        dateComponents.month = moveUp ? 1 : -1
        
        self.currentPage = calendar.date(byAdding: dateComponents, to: self.currentPage ?? self.today)
        self.calendar.setCurrentPage(self.currentPage!, animated: true)
        
        let currentMonth = calendar.component(.month, from: today)
        let currentPageMonth = calendar.component(.month, from: currentPage!)
        
        previousButton.isHidden = currentMonth == currentPageMonth
    }
    
    func getDaySuffix(for day: Int) -> String {
        switch day {
        case 1, 21, 31: return "st"
        case 2, 22: return "nd"
        case 3, 23: return "rd"
        default: return "th"
        }
    }
    
    @IBAction func btnTapSchedule(_ sender : UIButton){
        let hourString = String(format: "%02d", selectedHours)
        let minString = String(format: "%02d", selectedMin)
        let formattedTime = "\(hourString):\(minString) \(selectedAmPM)"
        let dateString = selectedDate
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd/MM/yyyy"
        dateFormatter.timeZone = TimeZone(identifier: "UTC")
        
        if let date = dateFormatter.date(from: dateString) {
            let currentDate = Date()
            let calendar = Calendar.current
            if calendar.isDate(date, inSameDayAs: currentDate) {
                let currentHour = calendar.component(.hour, from: currentDate)
                let currentMinute = calendar.component(.minute, from: currentDate)
                
                var selectedHour = selectedHours
                if selectedAmPM.lowercased() == "pm", selectedHours != 12 {
                    selectedHour += 12
                } else if selectedAmPM.lowercased() == "am", selectedHours == 12 {
                    selectedHour = 0
                }
                
                var selectedComponents = calendar.dateComponents([.year, .month, .day], from: currentDate)
                selectedComponents.hour = selectedHour
                selectedComponents.minute = selectedMin
                
                if let selectedDateTime = calendar.date(from: selectedComponents) {
                    let oneHourLater = calendar.date(byAdding: .hour, value: 1, to: currentDate)!
                    if selectedDateTime < oneHourLater {
                        showAlert(msg: "Selected time should be at least 1 hour later than the current time.".localiz())
                        return
                    }
                }
            }
            let timestamp = String(Int(date.timeIntervalSince1970 * 1000))
            let daySuffix = getDaySuffix(for: Calendar.current.component(.day, from: date))
            let dateFormatter2 = DateFormatter()
            dateFormatter2.dateFormat = "MMM yy"
            let monthYearString = dateFormatter2.string(from: date)
            let dayString = "\(Calendar.current.component(.day, from: date))\(daySuffix)"
            let formattedDate = "\(dayString) \(monthYearString)"
            
            delegateObject?.passingSelectedDate2(selectDate: formattedDate, selectDateTimestap: timestamp, selectedTime: formattedTime, forPickUpOrDrop: isPickOrDrop)
            self.dateTimeCallBack?(formattedDate, formattedTime)
            self.navigationController?.popViewController(animated: true)
        } else {
            print("Invalid date format")
        }
    }
}

// MARK: pickerview Implementation
extension ScheduleOrderVC: UIPickerViewDelegate,UIPickerViewDataSource {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if pickerView == hoursPicker {
            return hourArray.count
        } else if pickerView == minPicker {
            return minnArray.count
        } else {
            return amArray.count
        }
    }
    func pickerView(_ pickerView: UIPickerView, viewForRow row: Int, forComponent component: Int, reusing view: UIView?) -> UIView {
        var pickerLabel = view as? UILabel;
        if (pickerLabel == nil){
            pickerLabel = UILabel()
            pickerLabel?.textAlignment = .center
            pickerLabel?.textColor = UIColor(hexString: "#051117")
        }
        if pickerView == hoursPicker{
            pickerLabel!.text = String(format: "%02d", hourArray[row])
            pickerLabel?.font = UIFont(name: "Montserrat-Bold", size: 25)
        } else if pickerView == minPicker{
            pickerLabel!.text =  String(format: "%02d", minnArray[row])
            pickerLabel?.font = UIFont(name: "Montserrat-Bold", size: 25)
        } else {
            pickerLabel!.text = amArray[row]
            pickerLabel?.font = UIFont(name: "Montserrat-Bold", size: 22)
        }
        return pickerLabel!;
        
    }
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if pickerView == hoursPicker{
            self.selectedHours = hourArray[row]
        } else if pickerView == minPicker{
            self.selectedMin = minnArray[row]
        } else {
            self.selectedAmPM = amArray[row].uppercased()
        }
        self.view.endEditing(true)
    }
}
extension ScheduleOrderVC : FSCalendarDataSource, FSCalendarDelegate, FSCalendarDelegateAppearance {
    
    private func scrollCurrentPage(isPrev: Bool) {
        guard let newDate = Calendar.current.date(byAdding: .month, value: isPrev ? -1 : 1, to: self.calendar.currentPage) else { return }
        self.calendar.setCurrentPage(newDate, animated: true)
    }
    
    func calendar(_ calendar: FSCalendar, cellFor date: Date, at position: FSCalendarMonthPosition) -> FSCalendarCell {
        let cell = calendar.dequeueReusableCell(withIdentifier: "cell", for: date, at: position)
        return cell
    }
    
    func calendar(_ calendar: FSCalendar, willDisplay cell: FSCalendarCell, for date: Date, at position: FSCalendarMonthPosition) {
        self.configure(cell: cell, for: date, at: position)
    }
    func calendar(_ calendar: FSCalendar, appearance: FSCalendarAppearance, titleDefaultColorFor date: Date) -> UIColor? {
        return .black
    }
    func calendar(_ calendar: FSCalendar, appearance: FSCalendarAppearance, titleSelectionColorFor date: Date) -> UIColor? {
        return .black
    }
    
    // MARK:- FSCalendarDelegate
    
    func calendar(_ calendar: FSCalendar, boundingRectWillChange bounds: CGRect, animated: Bool) {
        self.calendar.frame.size.height = bounds.height
    }
   
    func calendar(_ calendar: FSCalendar, shouldSelect date: Date, at monthPosition: FSCalendarMonthPosition)   -> Bool {
        return Calendar.current.isDate(date, equalTo: self.calendar.currentPage, toGranularity: .month)

    }
    func minimumDate(for calendar: FSCalendar) -> Date {
        return Date()
    }
    func calendar(_ calendar: FSCalendar, shouldDeselect date: Date, at monthPosition: FSCalendarMonthPosition) -> Bool {
        return monthPosition == .current
    }
    
    func calendar(_ calendar: FSCalendar, didSelect date: Date, at monthPosition: FSCalendarMonthPosition) {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        let result = formatter.string(from: date)
        selectedDate = result
        
        if Calendar.current.isDateInToday(date) {
            selectedDate = formatter.string(from: Date()) // Reset selectedDate to current date
        }
        self.configureVisibleCells()
    }
    
    func calendar(_ calendar: FSCalendar, didDeselect date: Date) {
        self.configureVisibleCells()
    }
    
    private func configureVisibleCells() {
        calendar.visibleCells().forEach { (cell) in
            let date = calendar.date(for: cell)
            let position = calendar.monthPosition(for: cell)
            self.configure(cell: cell, for: date!, at: position)
        }
    }
    
    private func configure(cell: FSCalendarCell, for date: Date, at position: FSCalendarMonthPosition) {
        
        let calendarCell = (cell as! CalendarDateCell)
        var isSelected : Bool = false
        calendarCell.contentView.layer.borderColor = UIColor(hexString: "#000000").withAlphaComponent(0.1).cgColor
        calendarCell.contentView.layer.borderWidth = 1.0
        let isPreviousDate = self.today.compare(date.adding(.day, value: 1)) == .orderedDescending
        if position == .current {
            if calendar.selectedDates.contains(date) {
                isSelected  = true
            }
        }
        if (isSelected) {
            calendarCell.backgroundView?.layer.borderColor = UIColor(hexString: "#333333").cgColor
            calendarCell.backgroundView?.backgroundColor = UIColor(hexString: "#333333")
            calendarCell.titleLabel.textColor = .white
        } else {
            calendarCell.titleLabel.textColor = isPreviousDate ?  self.calendar.appearance.titlePlaceholderColor :  calendarCell.titleLabel.textColor
            calendarCell.backgroundView?.backgroundColor = calendarCell.contentView.backgroundColor
        }
        calendarCell.selectionLayer.isHidden = true
    }
    
    private func setUpCalendar() {
        self.calendar.register(CalendarDateCell.self, forCellReuseIdentifier: "cell")
                let todaysDate = Date()
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "dd/MM/yyyy"
        
                calendar.select(todaysDate, scrollToDate: true)
                selectedDate = dateFormatter.string(from: todaysDate)
                calendar.translatesAutoresizingMaskIntoConstraints = false
                calendar.dataSource = self
                calendar.delegate = self
        
                calendar.calendarWeekdayView.backgroundColor = UIColor(hexString: "#F6F6F6")
                calendar.appearance.weekdayTextColor = UIColor(hexString: "#051117")
                calendar.appearance.weekdayFont = UIFont(name: "Montserrat-SemiBold", size: 14)
                calendar.weekdayHeight = 50
        
                calendar.headerHeight = 50
                calendar.calendarHeaderView.backgroundColor = UIColor(hexString: "#E2E2E2")
                calendar.appearance.headerTitleColor = UIColor(hexString: "#051117")
                calendar.appearance.headerTitleFont = UIFont(name: "Montserrat-SemiBold", size: 14)
                calendar.backgroundColor = UIColor.white
        
                //date selection
                calendar.appearance.titleDefaultColor = UIColor.black
                calendar.appearance.titleFont = UIFont(name: "Montserrat-SemiBold", size: 14)
                calendar.appearance.selectionColor = UIColor.black
                calendar.appearance.titleSelectionColor = UIColor.white
                calendar.appearance.borderRadius = 0
        
                calendar.appearance.todayColor = UIColor.white
                calendar.appearance.titleTodayColor = UIColor.black
                calendar.layer.masksToBounds = true    
                calendar.appearance.headerMinimumDissolvedAlpha = 0.0
                calendar.scrollEnabled = false
        
                calendar.firstWeekday = 2
                self.calendar.reloadData()
        
                previousButton.isHidden = true
                hoursPicker.delegate = self
                minPicker.delegate = self
                amPmPicker.delegate = self
                print("fromSelectedTime===\(fromSelectedTime)")
                print("toSelectedTime===\(toSelectedTime)")
    }
}
