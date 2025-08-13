//
//
//  Created by Jesus Bueno on 12/8/25.
//


import Foundation

protocol LoginUseCaseProtocol {
    func loginWith(username: String, password: String, completion: @escaping ((Result<Bool, GAFError>) -> Void))

}

class LoginUseCase: LoginUseCaseProtocol {
    private let apiProvider: ApiProviderProtocol
    
    init(apiProvider: ApiProviderProtocol = GAFApiProvider()) {
        self.apiProvider = apiProvider
    }
    
    func loginWith(username: String, password: String, completion: @escaping ((Result<Bool, GAFError>) -> Void)) {
        self.apiProvider.loginWith(username: username, password: password, completion: completion)
    }
}

