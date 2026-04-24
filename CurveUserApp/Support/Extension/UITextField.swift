import UIKit

// MARK: - Properties

extension UITextField {
    public typealias TextFieldConfig = (UITextField) -> Swift.Void
    public func config(textField configurate: TextFieldConfig?) {
        configurate?(self)
    }
    
    func left(image: UIImage?, color: UIColor = .black) {
        if let image = image {
          leftViewMode = UITextField.ViewMode.always
            let imageView = UIImageView(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
            imageView.contentMode = .scaleAspectFit
            imageView.image = image
            imageView.image = imageView.image?.withRenderingMode(.alwaysTemplate)
            imageView.tintColor = color
            leftView = imageView
        } else {
          leftViewMode = UITextField.ViewMode.never
            leftView = nil
        }
    }
    
    func right(image: UIImage?, color: UIColor = .black) {
        if let image = image {
          rightViewMode = UITextField.ViewMode.always
            let imageView = UIImageView(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
            imageView.contentMode = .scaleAspectFit
            imageView.image = image
            imageView.image = imageView.image?.withRenderingMode(.alwaysTemplate)
            imageView.tintColor = color
            rightView = imageView
        } else {
          rightViewMode = UITextField.ViewMode.never
            rightView = nil
        }
    }
    func addCornerRadius(cornerRadius:CGFloat){
          self.layer.cornerRadius = cornerRadius
          self.layer.masksToBounds = true
          self.layer.borderWidth = 1
          self.layer.borderColor = UIColor.gray.cgColor
      }
    
    func makeDebitCardEntry(string:String,range:NSRange,sperator:Character = "-") -> Bool {
        var currentText = self.text ?? ""
        if string.isEmpty && range.length > 0 {
            // User is trying to delete characters, so allow it
            currentText = String( currentText.last == sperator  ? currentText.dropLast(2) : currentText.dropLast())
            self.text = currentText
            return false
        }
        let text = (String.getString(self.text) + string).replacingOccurrences(of:String(sperator), with: "")
        let maxLength = 16
        let newLength = text.count
        if newLength > maxLength {
            return false
        }
        
        // Use regular expressions to allow only numeric characters
        let allowedCharacters = CharacterSet.decimalDigits
        let characterSet = CharacterSet(charactersIn: string)
        if !allowedCharacters.isSuperset(of: characterSet) {
            return false
        }
        
        // Format the text to add spaces every 4 digits for a better user experience
        
        if newLength > 0 && text.count % 4 == 0 {
            self.text?.append(string)
            if (text.count != maxLength) {
                self.text?.append(sperator)
            }
            return false
        }
        return true
    }
    
    func makeExpirationEntry(string:String,range:NSRange,sperator:String = "/") -> Bool {
        if string.isEmpty {
            if((self.text?.count ?? 0) - 1 == 2) {
                self.text = self.text?.replacingOccurrences(of: sperator, with: "")
            }
            return true
        }
        let currentText = (self.text! as NSString).replacingCharacters(in: range, with: string)
        if(currentText.count == 3) {
            self.text = String.getString(self.text)  + sperator + string
            return false
        }
        let validationData = StringValidation(string: currentText, characterCount: 5,validation: .cardExpiration)
        return validationData.validate()
    }
}

// MARK: - Methods

public extension UITextField {
    
    /// Set placeholder text color.
    ///
    /// - Parameter color: placeholder text color.
    func setPlaceHolderTextColor(_ color: UIColor) {
      self.attributedPlaceholder = NSAttributedString(string:self.placeholder != nil ? self.placeholder! : "", attributes:[NSAttributedString.Key.foregroundColor: color])
    }
    
    /// Set placeholder text and its color
    func placeholder(text value: String = "", color: UIColor = .red) {
        self.attributedPlaceholder = NSAttributedString(string: value.isEmpty ? String.getString(self.placeholder) : value, attributes: [ NSAttributedString.Key.foregroundColor : color])
    }
    
}
