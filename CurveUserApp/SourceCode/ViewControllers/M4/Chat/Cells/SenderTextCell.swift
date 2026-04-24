//
//  SenderTextCell.swift
//  LicoTexUserApp
//
//  Created by fluper on 17/06/24.
//

import UIKit

class SenderTextCell: UITableViewCell {
    @IBOutlet weak var lblTime: UILabel!
    
    @IBOutlet weak var vieww: UIView!{
        didSet{
            let cornerRadius: CGFloat = 8.0
            vieww.layer.cornerRadius = cornerRadius
            vieww.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMaxYCorner, .layerMinXMinYCorner]
        }
    }
    @IBOutlet weak var profileImage: UIImageView!
    @IBOutlet weak var lbl_message: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    func setUpData(_ messageData:MessageData, imageURL:String) {
        self.lblTime.text = CommonUtils.getDateString(from: Date(milliseconds: messageData.timeStamp),format: "hh:mm a")
        self.lbl_message.text = messageData.message
        if let url = URL(string: imageURL) {
            self.profileImage.sd_setImage(with: url,placeholderImage: UIImage(named: "profile")) { image, _, _, _ in
//                if image != nil {
//                    self.imgMessageOwner.cornerRadius = self.imgMessageOwner.frame.height / 2
//                }
            }
        }
    }
}
