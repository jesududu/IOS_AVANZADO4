//
//  MockData.swift
//  DragonBall_iOS_AvanzadoTests
//
//  Created by Pedro .
//

import Foundation
@testable import IOS_Avanzado4

final class MockData {
    
    static func mockApiHeroesData() throws -> Data {
        guard let urlMock = Bundle(for: MockData.self).url(forResource: "Heroes", withExtension: "json"),
              let data = try? Data(contentsOf: urlMock) else {
            throw GAFError.dataNoReceived
        }
        return data
    }
    
    static func mockApiHeroes() -> [ApiHero] {
        guard let data = try? mockApiHeroesData(),
              let heroes = try? JSONDecoder().decode([ApiHero].self, from: data) else {
            return []
        }
        return heroes
    }
    
    static func mockApiLocationsData() throws -> Data {
        guard let urlMock = Bundle(for: MockData.self).url(forResource: "Locations", withExtension: "json"),
              let data = try? Data(contentsOf: urlMock) else {
            throw GAFError.dataNoReceived
        }
        return data
    }
    
    static func mockApiLocations() -> [ApiHeroLocation] {
        guard let data = try? mockApiLocationsData(),
              let locations = try? JSONDecoder().decode([ApiHeroLocation].self, from: data) else {
            return []
        }
        return locations
    }
    
    static func mockApiTransformationsData() throws -> Data {
        guard let urlMock = Bundle(for: MockData.self).url(forResource: "Transformations", withExtension: "json"),
              let data = try? Data(contentsOf: urlMock) else {
            throw GAFError.dataNoReceived
        }
        return data
    }
    
    static func mockApiTransformations() -> [ApiTransformation] {
        guard let data = try? mockApiTransformationsData(),
              let trnasformations = try? JSONDecoder().decode([ApiTransformation].self, from: data) else {
            return []
        }
        return trnasformations
    }
    
    static func apiHeroGoku() throws -> ApiHero {
        guard let goku = self.mockApiHeroes().first(where: {$0.id == "D13A40E5-4418-4223-9CE6-D2F9A28EBE94"}) else {
            throw GAFError.dataNoReceived
        }
        return goku
    }
}
