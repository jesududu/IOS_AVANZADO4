//
//  MockKeyChainStorage.swift
//  GokuAndFriends_B18Tests
//
//  Created by Pedro.
//

import Foundation
@testable import IOS_Avanzado4

final class MockKeyChainStorage: KeyChainStorageProtocol {
    
    private let kToken = "SESSION_ TOKEN"
    private let userDefaults = UserDefaults.standard
    
    static var shared: MockKeyChainStorage = .init()
    
    func set(token: String) {
        userDefaults.setValue(token, forKey: kToken)
    }
    
    func getToken() -> String? {
        userDefaults.string(forKey: kToken)
    }
    
    func deleteToken() {
        userDefaults.removeObject(forKey: kToken)
    }
}
