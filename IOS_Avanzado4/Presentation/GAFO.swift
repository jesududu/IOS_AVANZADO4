//
//
//  Created by Jesus Bueno on 12/8/25.
//
//

import Foundation

class GAFObservable<ObservableType> {
    
    private var _value: ObservableType
    private var valueChanged: ((ObservableType) -> Void)?
    
    init(_ value: ObservableType) {
        _value = value
    }
    
    var value: ObservableType {
        get {
            return _value
        } set {
            DispatchQueue.main.async {
                self._value = newValue
                self.valueChanged?(self._value)
            }
        }
    }
    
    func bind(completion: @escaping ((ObservableType) -> Void)) {
        valueChanged = completion
    }
}

