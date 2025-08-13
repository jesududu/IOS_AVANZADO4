//
//
//  Created by Jesus Bueno.
//
//

import Foundation
import KeychainSwift

protocol KeyChainStorageProtocol {
    func set(token: String)
    func getToken() -> String?
    func deleteToken()
}

final class KeyChainStorage: KeyChainStorageProtocol {
    
    private let keychain = KeychainSwift()
    private let kToken = "SESSION_TOKEN"
    
    static var shared: KeyChainStorage = .init()
    
    func set(token: String) {
        keychain.set(token, forKey: kToken)
    }
    
    func getToken() -> String? {
        keychain.get(kToken)
    }
    
    func deleteToken() {
        keychain.delete(kToken)
    }
}
