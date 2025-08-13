//
//  HeroDetailUseCase.swift
//  DragonBall_iOS_Avanzado
//
//  Created by Pedro.
//



import XCTest
@testable import IOS_Avanzado4


// Unit Tests of Use Case using Mock of ApiProvider

final class HeroeDetailUseCaseTests: XCTestCase {
    
    var sut: HeroDetailUseCaseProtocol!
    var storeDataProvider: StoreDataProvider!
    
    override func setUpWithError() throws {
        try super.setUpWithError()
        storeDataProvider = .sharedTest
        sut = HeroDetailUseCase(apiProvider: ApiProviderMock(), storeDataProvider: storeDataProvider)
    }
    
    override func tearDownWithError() throws {
        storeDataProvider.clearBBDD()
        storeDataProvider = nil
        sut = nil
        try super.tearDownWithError()
    }
    
    func test_loadLocationsForHeroWithID_ShouldReturn_2Locations() throws {
        // Given
        let hero = try XCTUnwrap(MockData.apiHeroGoku())
        storeDataProvider.insert(heroes: [hero])
        let bdHeros = storeDataProvider.fetchHeroes(filter: nil)
        XCTAssertEqual(bdHeros.count, 1)
        XCTAssertEqual(bdHeros.first?.locations?.count, 0)
        var locationsResponse: [HeroLocation]?
        
        //When
        let expectation = expectation(description: "Load Loctions For Hero")
        sut.loadLocationsForHeroWith(id: hero.id) { result in
            switch result {
            case .success(let response):
                locationsResponse = response
                expectation.fulfill()
            case .failure:
                XCTFail("Expected success")
            }
        }
        waitForExpectations(timeout: 0.1)
        
        //Then
        XCTAssertEqual(locationsResponse?.count, 2)
        XCTAssertEqual(bdHeros.first?.locations?.count, 2)
    }
    
    
    func test_loadLocationsForHeroWithID_Error_ShouldReturn_Error() throws {
        // Given
        sut = HeroDetailUseCase(apiProvider: ApiProviderErrorMock(), storeDataProvider: storeDataProvider)
        let hero = try XCTUnwrap(MockData.apiHeroGoku())
        var error: Error?
        
        //When
        let expectation = expectation(description: "Error loading Loctions For Hero")
        sut.loadLocationsForHeroWith(id: hero.id) { result in
            expectation.fulfill()
            switch result {
            case .success( _):
                XCTFail("Expected error")
            case .failure(let errorResponse):
                error = errorResponse
            }
        }
        waitForExpectations(timeout: 0.1)
        
        //Then
        XCTAssertNotNil(error)
    }
    
    
    
    func test_loadTRansformationsForHeroWithID_ShouldReturn_14Locations() throws {
        // Given
        let hero = try XCTUnwrap(MockData.apiHeroGoku())
        storeDataProvider.insert(heroes: [hero])
        let bdHeros = storeDataProvider.fetchHeroes(filter: nil)
        XCTAssertEqual(bdHeros.count, 1)
        XCTAssertEqual(bdHeros.first?.locations?.count, 0)
        var transformationsResponse: [HeroTransformation]?
        
        //When
        let expectation = expectation(description: "Load transformations For Hero")
        sut.loadTransformationsForHeroWith(id: hero.id) { result in
            expectation.fulfill()
            switch result {
            case .success(let response):
                transformationsResponse = response
            case .failure:
                XCTFail("Expected success")
            }
        }
        waitForExpectations(timeout: 0.1)
        
        //Then
        XCTAssertEqual(transformationsResponse?.count, 14)
        XCTAssertEqual(bdHeros.first?.transformations?.count, 14)
    }
    
    
    func test_loadTransformationsForHeroWithID_Error_ShouldReturn_Error() throws {
        // Given
        sut = HeroDetailUseCase(apiProvider: ApiProviderErrorMock(), storeDataProvider: storeDataProvider)
        let hero = try XCTUnwrap(MockData.apiHeroGoku())
        var error: Error?
        
        //When
        let expectation = expectation(description: "Error loading Transformations For Hero")
        sut.loadTransformationsForHeroWith(id: hero.id) { result in
            expectation.fulfill()
            switch result {
            case .success( _):
                XCTFail("Expected error")
            case .failure(let errorResponse):
                error = errorResponse
            }
        }
        waitForExpectations(timeout: 0.1)
        
        //Then
        XCTAssertNotNil(error)
    }

}
