//
//
//  Created by Jesus Bueno.
//
//

import Foundation

enum LoginState {
    case loading
    case success
    case failure(_ error: Error)
    case none
}


final class LoginViewModel {
    
    private let useCase: LoginUseCaseProtocol
    
    var loginStateChanged: GAFObservable<LoginState> = .init(.none)
    
    init(useCase: LoginUseCaseProtocol) {
        self.useCase = useCase
    }
    
    func validateData(username: String?, password: String?) ->(Bool, String){
        
        guard let username = username, !username.isEmpty else {
            return (false, "Debe indicar el email")
        }
        
        guard let pass = password, !pass.isEmpty else {
            return (false, "Debe indicar la contraseña")
        }
        
        guard pass.count >= 4 else {
            return (false, "La contraseña debe tener 4 o más caracteres")
        }
        
        guard username.isValidEmail() else {
            return (false, "Email no válido")
        }
        
        return (true, "")
    }
    
    func loginWith(username: String, password: String) {
        
        loginStateChanged.value = .loading
        useCase.loginWith(username: username, password: password) { [weak self] result in
            switch result {
            case .success(_):
                DispatchQueue.main.async {
                    self?.loginStateChanged.value = .success
                }
            case .failure(let error):
                DispatchQueue.main.async {
                    self?.loginStateChanged.value = .failure(error)
                }
            }
        }
    }
}

extension String {
    //Uso de expresión regular para validar estructura del email
    func isValidEmail() -> Bool {
        // here, `try!` will always succeed because the pattern is valid
        let regex = try! NSRegularExpression(pattern: "^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$", options: .caseInsensitive)
        return regex.firstMatch(in: self, options: [], range: NSRange(location: 0, length: count)) != nil
    }
}

