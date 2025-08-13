//
//  HeroesUseCaseTests.swift
//  DragonBall_iOS_AvanzadoTests
//
//  Created by Pedro .
//

import XCTest
@testable import IOS_Avanzado4

// Unit Tests of Use Case using Mock of URLPRotocol

final class HeroesUseCaseTests: XCTestCase {
    
    var sut: HeroesUseCaseProtocol!
    var storeDataProvider: StoreDataProvider!
    
    private let token = "expectedToken"
    
    override func setUpWithError() throws {
        try super.setUpWithError()
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        let session = URLSession(configuration: configuration)
        let requestPRovider = GAFRequestBuilder(secureStorage: MockKeyChainStorage())
        let apiProvider =  GAFApiProvider.init(session: session, requestProvider: requestPRovider)
        
        storeDataProvider = .sharedTest
        sut = HeroesUseCase(apiProvider: apiProvider, storeDataProvider: storeDataProvider)
    }
    
    override func tearDownWithError() throws {
        storeDataProvider.clearBBDD()
        storeDataProvider = nil
        sut = nil
        MockURLProtocol.error = nil
        MockURLProtocol.requestHandler = nil
        MockKeyChainStorage.shared.deleteToken()
        try super.tearDownWithError()
    }
    
    func testgetHeros_ShouldReturnHeros() throws {
        // given
        var heroesResponse: [Hero] = []
        let expectedAuthorization = "Bearer \(self.token)"
        let url = URL(string: "https://dragonball.keepcoding.education/api/heros/all")!
        setToken()
        var expectedRequest: URLRequest?
        MockURLProtocol.requestHandler = { request in
            expectedRequest = request
            let data = try MockData.mockApiHeroesData()
            let response = MockURLProtocol.urlResponseTest(url: url, statusCode: 200)!
            return (response, data)
        }
        
        
        //When
        let expectation = expectation(description: "Load Heroes")
        sut.loadHeroes(filterTerm: nil, sortedAscending: true) { result in
            switch result {
            case .success(let heroes):
                heroesResponse = heroes
                expectation.fulfill()
            case .failure:
                XCTFail("Expected success")
            }
        }
        
        waitForExpectations(timeout: 0.1)
        
        //Then
        XCTAssertEqual(expectedRequest?.httpMethod, "POST")
        let authorization = expectedRequest?.value(forHTTPHeaderField: "Authorization")
        XCTAssertEqual(expectedAuthorization, authorization)
        XCTAssertEqual(url, expectedRequest?.url)
        
        XCTAssertEqual(heroesResponse.count, 15)
    }
    
    func testgetHeros_ShouldReturnError() throws {
        // given
        var error: GAFError?
        
        //When
        let expectation = expectation(description: "Load Heroes")
        sut.loadHeroes(filterTerm: nil, sortedAscending: true) { result in
            switch result {
            case .success( _):
                XCTFail("Expected error")
            case .failure(let result):
                error = result
                expectation.fulfill()
            }
        }
        
        waitForExpectations(timeout: 0.1)
        
        //Then
        XCTAssertEqual(error?.description, "Seesion token is missing")
    }
    
    func test_getHeros_filter_ShouldReturnHerosFiltered() throws {
        // given
        var heroesResponse: [Hero] = []

        MockURLProtocol.requestHandler = { request in
            let data = try MockData.mockApiHeroesData()
            let url = URL(string: "https://dragonball.keepcoding.education/api/heros/all")!
            let response = MockURLProtocol.urlResponseTest(url: url, statusCode: 200)!
            return (response, data)
        }
        
        //When
        setToken()
        
        let expectation = expectation(description: "Load Heroes")
        sut.loadHeroes(filterTerm: "G", sortedAscending: true) { result in
            switch result {
            case .success(let heroes):
                heroesResponse = heroes
                expectation.fulfill()
            case .failure:
                XCTFail("Expected success")
            }
        }
        
        waitForExpectations(timeout: 0.1)
        
        //Then
        XCTAssertEqual(heroesResponse.count, 2)
    }
    
    func test_getHeros_Sort_ShouldReturnHerosSortedAscending() throws {
        // given
        var heroesResponse: [Hero] = []
        
        MockURLProtocol.requestHandler = { request in
            let data = try MockData.mockApiHeroesData()
            let url = URL(string: "https://dragonball.keepcoding.education/api/heros/all")!
            let response = MockURLProtocol.urlResponseTest(url: url, statusCode: 200)!
            return (response, data)
        }
        
        //When
        setToken()
        
        let expectation = expectation(description: "Load Heroes")
        sut.loadHeroes(filterTerm: nil, sortedAscending: true) { result in
            switch result {
            case .success(let heroes):
                heroesResponse = heroes
                expectation.fulfill()
            case .failure:
                XCTFail("Expected success")
            }
        }
        
        waitForExpectations(timeout: 0.1)
        
        //Then
        XCTAssertEqual(heroesResponse.first?.name, "Androide 17")
    }
    
    
    private func setToken() {
        MockKeyChainStorage().set(token: self.token)
    }
}
