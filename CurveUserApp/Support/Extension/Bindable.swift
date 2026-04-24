//
//  Bindable.swift
//  ChorApp
//
//  Created by Navanindra Vats on 16/12/23.
//

import Foundation
import UIKit

class BindableTextField: UITextField {
  var currentText: (String) -> () = { _ in }
  
  func bind(callback: @escaping (String) -> ()) {
    self.currentText = callback
    self.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
  }
  
  @objc func textFieldDidChange(_ textField: UITextField) {
      self.currentText(String.getString(textField.text))
  }
}
