//
//  StoreDataProviderTests.swift
//  GokuAndFriends_B18Tests
//
//  Created by Pedro.
//

import XCTest
import CoreData

@testable import IOS_Avanzado4

// Subclase de StoreDataProvider para poder testar los casos de error en fetch Heroes
class StoreDataProviderErrorMock: StoreDataProvider {
    override func perform<T>(request: NSFetchRequest<T>) throws -> [T] {
        throw GAFError.dataNoReceived
    }
}

final class StoreDataProviderTests: XCTestCase {
    
    var sut: StoreDataProvider!

    override func setUpWithError() throws {
        try super.setUpWithError()
        sut = .sharedTest
    }

    override func tearDownWithError() throws {
        sut.clearBBDD()
        sut = nil
        try super.tearDownWithError()
    }
    
    func test_addHeroes_shouldReturnTheItemsInserted() throws {
        // Given
        let initialCount = sut.fetchHeroes(filter: nil).count
        let apiHero = newHero()
        
        // When
        sut.insert(heroes: [apiHero])
        let heroes = sut.fetchHeroes(filter: nil)
        let finalCount = heroes.count
        
        // Then
        // Validamos los resueltados y que el  los valores de los atributos del objeto son los corectos.
        XCTAssertEqual(finalCount, initialCount + 1)
        let hero = try XCTUnwrap(heroes.first)  // Nos permite desenpaquetar un opcional de forma segura, si no falla el test
        XCTAssertEqual(hero.id, apiHero.id)
        XCTAssertEqual(hero.name, apiHero.name)
        XCTAssertEqual(hero.info, apiHero.description)
        XCTAssertEqual(hero.photo, apiHero.photo)
        XCTAssertEqual(hero.favorite, apiHero.favorite)
    }
    
    func test_fetchHeroes_ShoulBeSortedAsc() throws {
        // Given
        let initialCount = sut.fetchHeroes(filter: nil).count
        let apiHero = newHero(id: "123", name: "Luis")
        let apiHero2 = newHero(id: "1234", name: "Alberto", favorite: true)
        
        // When
        sut.insert(heroes: [apiHero, apiHero2])
        let heroes = sut.fetchHeroes(filter: nil)
        
        //Then
        // Validamos los resueltados y que el  los valores de los atributos del objeto son los corectos.
        XCTAssertEqual(initialCount, 0)
        let hero = try XCTUnwrap(heroes.first)
        
        XCTAssertEqual(hero.id, apiHero2.id)
        XCTAssertEqual(hero.name, apiHero2.name)
        XCTAssertEqual(hero.info, apiHero2.description)
        XCTAssertEqual(hero.photo, apiHero2.photo)
        XCTAssertEqual(hero.favorite, apiHero2.favorite)
    }
    
    func test_fetchHeroes_ShoulFilterHero() throws {
        // Given
        let initialCount = sut.fetchHeroes(filter: nil).count
        let apiHero = newHero(id: "123", name: "Luis")
        let apiHero2 = newHero(id: "1234", name: "Alberto", favorite: true)
        
        // When
        sut.insert(heroes: [apiHero, apiHero2])
        let heroes = sut.fetchHeroes(filter: NSPredicate(format: "name CONTAINS[cd] %@", "u"))
        
        //Then
        // Validamos los resueltados y que el  los valores de los atributos del objeto son los corectos.
        XCTAssertEqual(initialCount, 0)
        XCTAssertEqual(heroes.count, 1)
        let hero = try XCTUnwrap(heroes.first)
        
        XCTAssertEqual(hero.id, apiHero.id)
        XCTAssertEqual(hero.name, apiHero.name)
        XCTAssertEqual(hero.info, apiHero.description)
        XCTAssertEqual(hero.photo, apiHero.photo)
        XCTAssertEqual(hero.favorite, apiHero.favorite)
    }
    
    func test_fetchHeroes_Error_ShouldReturnAndEmptyAray() throws {

        // Given
        let apiHero = newHero()
        let apiLocation = ApiHeroLocation(id: "id", latitude: "0000", longitude: "1111", date: "date", hero: apiHero)

        //Sobreescribimos sut con el Mock de Error
        sut = StoreDataProviderErrorMock(storeType: .memory)
        //When
        sut.insert(heroes: [apiHero])
        sut.insert(locations: [apiLocation])
        let heroes = sut.fetchHeroes(filter: nil)
        
        //Then
        // Validamos los resueltados y que el  los valores de los atributos del objeto son los corectos.
        XCTAssertEqual(heroes.count, 0, "Aunque hemso insertado 2 heroes, al dar erro debe devolver un array vacío")
    }
    
    
    
    func test_addLocations_ShouldInsertLocationAndAssociateHero() throws {
        // Given
        let apiHero = newHero()
        let apiLocation = ApiHeroLocation(id: "id", latitude: "00000", longitude: "11111", date: "date", hero: apiHero)
        
        //When
        sut.insert(heroes: [apiHero])
        sut.insert(locations: [apiLocation])
        let heroes = sut.fetchHeroes(filter: nil)
        let hero = try XCTUnwrap(heroes.first)
        
        //Then
        // Validamos los resueltados y que el  los valores de los atributos del objeto son los corectos.
        XCTAssertEqual(hero.locations?.count, 1)
        let location = try XCTUnwrap(hero.locations?.first)
        
        XCTAssertEqual(location.id, apiLocation.id)
        XCTAssertEqual(location.date, apiLocation.date)
        XCTAssertEqual(location.latitude, apiLocation.latitude)
        XCTAssertEqual(location.longitude, apiLocation.longitude)
        XCTAssertEqual(location.hero?.id, hero.id)
    }
    
    func test_addTransformations_ShouldInsertLocationAndAssociateHero() throws {
        // Given
        let apiHero = newHero()
        let apiTransformation = ApiTransformation(id: "id", name: "hero", photo: "photo", description: "desc", hero: apiHero)
        
        //When
        sut.insert(heroes: [apiHero])
        sut.insert(transformations: [apiTransformation])
        let heroes = sut.fetchHeroes(filter: nil)
        let hero = try XCTUnwrap(heroes.first)
        
        //Then
        // Validamos los resueltados y que el  los valores de los atributos del objeto son los corectos.
        XCTAssertEqual(hero.transformations?.count, 1)
        let transformation = try XCTUnwrap(hero.transformations?.first)
        
        XCTAssertEqual(transformation.id, apiTransformation.id)
        XCTAssertEqual(transformation.name, apiTransformation.name)
        XCTAssertEqual(transformation.photo, apiTransformation.photo)
        XCTAssertEqual(transformation.info, apiTransformation.description)
        XCTAssertEqual(transformation.hero?.id, hero.id)
    }
    
    func test_clearBBDD_SouldEliminateData() throws {
        // Given
        let apiHero = newHero()
        let apiLocation = ApiHeroLocation(id: "id", latitude: "00000", longitude: "11111", date: "date", hero: apiHero)
        let apiTransformation = ApiTransformation(id: "id", name: "hero", photo: "photo", description: "desc", hero: apiHero)
        
        sut.insert(heroes: [apiHero])
        sut.insert(locations: [apiLocation])
        sut.insert(transformations: [apiTransformation])
        
        let heroes = sut.fetchHeroes(filter: nil)
        let hero = try XCTUnwrap(heroes.first)
        XCTAssertEqual(heroes.count, 1)
        XCTAssertEqual(hero.locations?.count, 1)
        XCTAssertEqual(hero.transformations?.count, 1)
        
        //When
        sut.clearBBDD()
        
        // Then
        let heroesAfterClear = sut.fetchHeroes(filter: nil)
        XCTAssertTrue(heroesAfterClear.isEmpty)
    }
    
    private func newHero(id: String = "123", name: String = "Luis", favorite: Bool = false) -> ApiHero {
        ApiHero(id: id,
                name: name,
                favorite: favorite,
                photo: "photo",
                description: "description")
    }

}
