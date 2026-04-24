import Foundation

struct StringValidation {
    let string: String
    var count: Int
    var validation: Validation
    
    init(string: String, characterCount: Int, validation: Validation) {
        self.string = string
        self.count = characterCount
        self.validation = validation
    }
    
    func validate() -> Bool {
        if (validation.matchCharacter.isEmpty) {
            return true
        } else {
            if (self.string.count > count) {
                return false
            }
            return self.matchCharacters(string, matchCharacters: validation.matchCharacter)
        }
    }
    
    enum Validation {
        case none, firstName, lastName, mobileNo, tableName, packageName,
             time, cardExpiration, cvv, bankName, accountNo, accountHolderName, emailId, bankCode, fullName,
             cost, noBookings, password
        
        var matchCharacter: String {
            switch self {
            case .none :
                return ""
            case .firstName:
                return MatchCharacterConstant.capitalAlphabet + MatchCharacterConstant.smallAlphabet + ""
            case .lastName:
                return MatchCharacterConstant.capitalAlphabet + MatchCharacterConstant.smallAlphabet
            case .mobileNo, .accountNo, .cvv, .cost, .noBookings:
                return MatchCharacterConstant.number
            case .accountHolderName,.fullName:
                return MatchCharacterConstant.capitalAlphabet + MatchCharacterConstant.smallAlphabet + " "
            case .emailId:
                return MatchCharacterConstant.capitalAlphabet + MatchCharacterConstant.smallAlphabet + "@._-" + MatchCharacterConstant.number
            case .bankCode:
                return MatchCharacterConstant.capitalAlphabet + MatchCharacterConstant.number
            case .password:
                return MatchCharacterConstant.capitalAlphabet + MatchCharacterConstant.smallAlphabet + MatchCharacterConstant.number + MatchCharacterConstant.spacialCharacter
            case .bankName:
                return MatchCharacterConstant.capitalAlphabet + MatchCharacterConstant.smallAlphabet + " "
            case .time :
                return MatchCharacterConstant.timing
            case .cardExpiration:
                return MatchCharacterConstant.cardExpiration
            case .tableName,.packageName:
                return MatchCharacterConstant.number + MatchCharacterConstant.smallAlphabet + MatchCharacterConstant.spacialCharacter + MatchCharacterConstant.capitalAlphabet + " "
            }
        }
    }
    
    func matchCharacters(_ string: String, matchCharacters characters: String) -> Bool {
        let cs = NSCharacterSet(charactersIn: characters).inverted
        let filtered = string.components(separatedBy: cs).joined(separator: "")
        return (string == filtered)
    }
}

extension String {
    func isValidEmail() -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailPred.evaluate(with: self)
    }
    
//    func isFullName() -> Bool {
//        let fullnameRegex =  "^[A-Z]?[a-z]*$" as String
//          let fullnameText = NSPredicate(format: "SELF MATCHES %@",fullnameRegex)
//          let isValid  = fullnameText.evaluate(with: self) as Bool
//        return isValid
//    }
    func isFullName() -> Bool {
        let fullnameRegex = "^[A-Za-z]$"
        let fullnameText = NSPredicate(format: "SELF MATCHES %@", fullnameRegex)
        let isValid = fullnameText.evaluate(with: self) as Bool
        return isValid
    }
    
    func isValidHeight() -> Bool {
            let heightRegex = "^[0-9]*\\.?[0-9]{0,2}$"
            let heightTest = NSPredicate(format: "SELF MATCHES %@", heightRegex)
            return heightTest.evaluate(with: self)
        }
    
}
