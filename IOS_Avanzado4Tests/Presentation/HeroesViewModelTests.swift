//
//  HeroesViewModelTests.swift
//  DragonBall_iOS_AvanzadoTests
//
//  Created by Pedro/10/24.
//

import XCTest
@testable import IOS_Avanzado4

final class HeroesUseCaseMock: HeroesUseCaseProtocol {
    func loadHeroes(filterTerm: String?, sortedAscending: Bool?, completion: @escaping ((Result<[Hero], GAFError>) -> Void)) {
        let heroes = MockData.mockApiHeroes().map({Hero(apiHero: $0)})
        completion(.success(heroes))
    }
}

final class HeroesUseCaseErrorMock: HeroesUseCaseProtocol {
    func loadHeroes(filterTerm: String?, sortedAscending: Bool?, completion: @escaping ((Result<[Hero], GAFError>) -> Void)) {
            let error = GAFError.dataNoReceived
            completion(.failure(error))
    }
}

final class HeroesViewModelTests: XCTestCase {
    
    var sut: HeroesViewModel!
    var heroesUseCase: HeroesUseCaseMock!
    
    override func setUpWithError() throws {
        try super.setUpWithError()
        heroesUseCase = HeroesUseCaseMock()
        sut = HeroesViewModel(heroesUseCase: heroesUseCase)
    }
    
    override func tearDownWithError() throws {
        heroesUseCase = nil
        sut = nil
        try super.tearDownWithError()
    }
    
    func test_LoadData_souldUpdatedStatusToDataLoaded() {
        //Given
        let expectation = expectation(description: "Load Heros")
        sut.statusChnged.bind{ status in
            switch status {
            case .error:
                XCTFail("EXpected success")
            case .dataLoaded:
                expectation.fulfill()
            case .none:
                break
            }
        }

        //When
        sut.loadData()
        
        //Then
        wait(for: [expectation], timeout: 0.1)
        XCTAssertEqual(sut.getHeroes().count, 15)
    }
    
    func test_LoadData_souldUpdatedStatusToError() {
        //Given
        sut = HeroesViewModel(heroesUseCase: HeroesUseCaseErrorMock())
        let expectation = expectation(description: "Load Heros")
        sut.statusChnged.bind{ status in
            switch status {
            case .error:
                expectation.fulfill()
            case .dataLoaded:
                XCTFail("Expected error")
            case .none:
                break
            }
        }
        
        //When
        sut.loadData()
        
        //Then
        wait(for: [expectation], timeout: 0.1)
        XCTAssertEqual(sut.getHeroes().count, 0)
    }
    
    func test_getHeroAtIndex_souldReturnExpectedHero() throws {
        //Given
        let expectedHero = Hero(id: "D88BE50B-913D-4EA8-AC42-04D3AF1434E3",
                                name: "Krilin",
                                favorite: false,
                                photo: "https://cdn.alfabetajuega.com/alfabetajuega/2020/08/Krilin.jpg?width=300",
                                description: "")
        let expectation = expectation(description: "Load Heros")
        sut.statusChnged.bind{ status in
            switch status {
            case .error:
                XCTFail("EXpected success")
            case .dataLoaded:
                expectation.fulfill()
            case .none:
                break
            }
        }
        
        //When
        sut.loadData()
        
        //Then
        wait(for: [expectation], timeout: 0.1)
        let hero = try XCTUnwrap(sut.getHeroAt(index: 2))
        XCTAssertEqual(hero.id, expectedHero.id)
        XCTAssertEqual(hero.name, expectedHero.name)
        XCTAssertEqual(hero.favorite, expectedHero.favorite)
        XCTAssertEqual(hero.photo, expectedHero.photo)
    }
    
    func test_sortHeros_souldSortHeros() throws {
        //Given
        let expectedHeroAscending = Hero(id: "963CA612-716B-4D08-991E-8B1AFF625A81",
                                name: "Androide 17")
        let expectedHeroDescending = Hero(id: "6E1B907C-EB3A-45BA-AE03-44FA251F64E9",
                                name: "Vegeta")
        let expectation = expectation(description: "Load Heros Sorted")
        sut.statusChnged.bind{ status in
            switch status {
            case .error:
                XCTFail("EXpected success")
            case .dataLoaded:
                expectation.fulfill()
            case .none:
                break
            }
        }
        
        //When
        sut.loadData()
        
        //Then
        wait(for: [expectation], timeout: 0.1)
        sut.statusChnged = GAFObservable(.none)
        
        //When
        sut.sortHeroesByName(ascending: true)
        //Then
        var hero = try XCTUnwrap(sut.getHeroAt(index: 0))
        XCTAssertEqual(hero.id, expectedHeroAscending.id)
        XCTAssertEqual(hero.name, expectedHeroAscending.name)
        
        //When
        sut.sortHeroesByName(ascending: false)
        //Then
        hero = try XCTUnwrap(sut.getHeroAt(index: 0))
        XCTAssertEqual(hero.id, expectedHeroDescending.id)
        XCTAssertEqual(hero.name, expectedHeroDescending.name)
    }
}
