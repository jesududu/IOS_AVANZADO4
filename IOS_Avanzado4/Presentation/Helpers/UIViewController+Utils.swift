//
//
//  Created by Jesus Bueno on 12/8/25.
//


import UIKit

extension UIViewController {
    
    func showMessage(_ text: String) {
        let alert = UIAlertController(title: "Goku And Friends",
                                      message: text,
                                      preferredStyle: .alert)
        let alertAction = UIAlertAction.init(title: "Ok", style: .default)
        alert.addAction(alertAction)
        self.present(alert, animated: true)
    }
}
