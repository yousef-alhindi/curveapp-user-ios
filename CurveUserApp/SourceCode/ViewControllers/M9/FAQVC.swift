
import UIKit

class FAQVC: UIViewController {

    @IBOutlet weak var faqTableView: UITableView!
    
    var faqsArray: [FaqDataModel] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.faqTableView.showsVerticalScrollIndicator = false
        // Gesture Recognizer
        let swipeLeft = UISwipeGestureRecognizer(target: self, action: #selector(self.respondToSwipeGesture))
        swipeLeft.direction = UISwipeGestureRecognizer.Direction.left
        self.view.addGestureRecognizer(swipeLeft)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.getFaq()
    }
    
    @objc func respondToSwipeGesture(gesture: UIGestureRecognizer) {
        if let swipeGesture = gesture as? UISwipeGestureRecognizer {
            switch swipeGesture.direction {
            case UISwipeGestureRecognizer.Direction.left:
                self.navigationController?.popViewController(animated: true)
            default:
                break
            }
        }
    }
    
    @IBAction func btnTapBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
}
extension FAQVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return faqsArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = faqTableView.dequeueReusableCell(withIdentifier: "FAQTableCell", for: indexPath) as! FAQTableCell
        let objc = faqsArray[indexPath.row]
        cell.titleQuestionLbl.text = " " + (objc.question ?? "")
        
        let str = objc.answer?.contains("")
        if str ?? true {
            cell.answerLbl.isHidden = true
            cell.answerLabel.isHidden = false
            cell.answerLabel.text = " " + (objc.answer ?? "")
        }else {
            cell.answerLbl.isHidden = false
            cell.answerLabel.isHidden = true
            cell.answerLbl.text = " " + (objc.answer ?? "")
        }
        
        //Action for DropDown Arrow Hide/Unhide
        cell.arrowBtn.addTarget(self, action: #selector(handleToggleBtn), for:.touchUpInside)
        cell.arrowBtn.tag = indexPath.row

        if faqsArray[indexPath.row].type == "2" {
            if str ?? true {
                cell.answerLbl.isHidden = true
                cell.answerLabel.isHidden = false
                cell.answerLabel.text = " " + (objc.answer ?? "")
               
            }else {
                cell.answerLabel.isHidden = true
                cell.answerLbl.isHidden = false
                cell.answerLbl.text = " " + (objc.answer ?? "")
            }
            cell.arrowImg.image = UIImage(named: "arrow_up_view")
        }else{
            cell.answerLbl.isHidden = true
            cell.arrowImg.image = UIImage(named: "arrow_right_view")
        }
        return cell
    }
    
    @objc func handleToggleBtn(sender: UIButton) {
        for index in 0..<faqsArray.count {
            if index != sender.tag {
                faqsArray[index].type = "1"
            }
        }
        let currentType = faqsArray[sender.tag].type
        faqsArray[sender.tag].type = (currentType == "1") ? "2" : "1"
        DispatchQueue.main.async {
            self.faqTableView.reloadData()
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return faqsArray[indexPath.row].type == "2" ? UITableView.automaticDimension : 70
    }
}

//MARK: Api Integration
extension FAQVC{
    private func getFaq() {
        WebService.sharedInstance.getFaqList(){ list in
            self.faqsArray = list.reversed()
            self.faqTableView.reloadData()
        }
    }
    
    
    
    
}

class FAQTableCell: UITableViewCell {
    @IBOutlet weak var titleQuestionLbl: UILabel!
    @IBOutlet weak var arrowBtn: UIButton!
    @IBOutlet weak var arrowImg: UIImageView!
    @IBOutlet weak var answerLbl: UILabel!
    @IBOutlet weak var answerLabel: UITextView!
    @IBOutlet weak var viewSeperator: UIView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }

}
