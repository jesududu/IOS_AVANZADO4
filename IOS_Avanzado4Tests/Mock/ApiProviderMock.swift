//
//  ApiProviderMock.swift
//  DragonBall_iOS_Avanzado
//
//  Created by Pedro
//

@testable import IOS_Avanzado4

final class ApiProviderMock: ApiProviderProtocol {
    func loginWith(username: String,
                   password: String,
                   completion: @escaping (Result<Bool, GAFError>) -> Void) {
        completion(.success(true))
    }
    
    func getHerosWith(name: String = "", completion: @escaping (Result<[ApiHero], GAFError>) -> Void) {
        completion(.success(MockData.mockApiHeroes()))
    }
    
    func getLocationsForHeroWith(id: String, completion: @escaping (Result<[ApiHeroLocation], GAFError>) -> Void) {
        completion(.success(MockData.mockApiLocations()))
    }
    
    func getTransformationsForHeroWith(id: String, completion: @escaping (Result<[ApiTransformation], GAFError>) -> Void) {
        completion(.success(MockData.mockApiTransformations()))
    }
    
}

final class ApiProviderErrorMock: ApiProviderProtocol {
    
    func loginWith(username: String,
                   password: String,
                   completion: @escaping (Result<Bool, GAFError>) -> Void) {
        completion(.failure(GAFError.dataNoReceived))
    }
    
    func getHerosWith(name: String = "", completion: @escaping (Result<[ApiHero], GAFError>) -> Void) {
        completion(.failure(GAFError.dataNoReceived))
    }
    
    func getLocationsForHeroWith(id: String, completion: @escaping (Result<[ApiHeroLocation], GAFError>) -> Void) {
        completion(.failure(GAFError.dataNoReceived))
    }
    
    func getTransformationsForHeroWith(id: String, completion: @escaping (Result<[ApiTransformation], GAFError>) -> Void) {
        completion(.failure(GAFError.dataNoReceived))
    }
    
}
