//
//  ApiProviderTests.swift
//  GokuAndFriends_B18Tests
//
//  Created by Pedro.
//

import XCTest

@testable import IOS_Avanzado4

final class ApiProviderTests: XCTestCase {
    
    private var sut: GAFApiProvider!
    private let token = "expectedToken"

    override func setUpWithError() throws {
        try super.setUpWithError()
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        let session = URLSession(configuration: configuration)
        let requestPRovider = GAFRequestBuilder(secureStorage: MockKeyChainStorage())
        sut = GAFApiProvider.init(session: session, requestProvider: requestPRovider)
    }

    override func tearDownWithError() throws {
        sut = nil
        MockURLProtocol.error = nil
        MockURLProtocol.requestHandler = nil
        MockKeyChainStorage.shared.deleteToken()
        try super.tearDownWithError()
    }
    
    func test_login_ShouldReturnSuccess() throws {
        
        //Given
        let username = "username"
        let password = "password"
        MockURLProtocol.requestHandler = { request in

            XCTAssertEqual(request.httpMethod, "POST")
            
            let stringData = String(format: "%@:%@", username, password)
            let loginData = try XCTUnwrap(stringData.data(using: .utf8)?.base64EncodedString())
            let expectedAuthorization = "Basic \(loginData)"
            let authorization = request.value(forHTTPHeaderField: "Authorization")
            XCTAssertEqual(authorization, expectedAuthorization)

            let url = URL(string: "https://dragonball.keepcoding.education/api/auth/login")!
            XCTAssertEqual(url, request.url)
            
            let data = try XCTUnwrap(self.token.data(using: .utf8))
            let response = MockURLProtocol.urlResponseTest(url: url, statusCode: 200)!
            
            return (response, data)
        }
        
        //When
        let expectation = expectation(description: "Login success")
        
        sut.loginWith(username: username, password: password) { result in
            expectation.fulfill()
            switch result {
            case .success( let success):
                XCTAssertTrue(success)
            case .failure(_):
                XCTFail("Expected success")
            }
        }
        
        //Then
        wait(for: [expectation], timeout: 0.1)
        XCTAssertEqual(MockKeyChainStorage.shared.getToken(), self.token)
    }
    
    func test_login_ShouldReturnError() throws {
        
        //Given
        let username = "username"
        let password = "password"
        MockURLProtocol.error = NSError(domain: "io.keepcoding", code: 401)
        var error: GAFError?
        
        //When
        let expectation = expectation(description: "Login threow error")
        
        sut.loginWith(username: username, password: password) { result in
            expectation.fulfill()
            switch result {
            case .success( _):
                XCTFail("Expected error")
            case .failure(let responseError):
                error = responseError
            }
        }
        
        //Then
        wait(for: [expectation], timeout: 1)
        let receivedError = try XCTUnwrap(error)
        XCTAssertEqual(String(describing: receivedError), "Received an error from service The operation couldn’t be completed. (io.keepcoding error 401.)")
    }
    
    
    func test_getHeroes_ShouldReturn15Heroes() throws {
        
        //Given
        let expectedHero = MockData.mockApiHeroes().first!
        setToken()
        MockURLProtocol.requestHandler = { request in
            XCTAssertEqual(request.httpMethod, "POST")
            let expectedAuthorization = "Bearer \(self.token)"
            let authorization = request.value(forHTTPHeaderField: "Authorization")
            XCTAssertEqual(expectedAuthorization, authorization)
            
            let url = URL(string: "https://dragonball.keepcoding.education/api/heros/all")!
            XCTAssertEqual(url, request.url)
            
            let data = try MockData.mockApiHeroesData()
            let response = MockURLProtocol.urlResponseTest(url: url, statusCode: 200)!
            
            return (response, data)
        }
        var heroes: [ApiHero]?
        
        //When
        let expectation = expectation(description: "Load heroes")
        
        sut.getHerosWith { result in
            expectation.fulfill()
            switch result {
            case .success(let responseHeroes):
                heroes = responseHeroes
            case .failure(_):
                XCTFail("Expected success")
            }
        }
        
        //Then
        wait(for: [expectation], timeout: 0.1)
        
        let hero = try? XCTUnwrap(heroes?.first)
        XCTAssertEqual(hero!.id, expectedHero.id)
        XCTAssertEqual(hero!.name, expectedHero.name)
        XCTAssertEqual(hero!.photo, expectedHero.photo)
        XCTAssertEqual(hero!.favorite, false)
        XCTAssertTrue(hero!.description!.contains(expectedHero.description!))
        XCTAssertEqual(heroes?.count ?? 0, 15)
        
    }
    
    
    func test_getHeroes_serviceError() throws {
        //Given
        MockURLProtocol.error = NSError(domain: "io.keepcoding", code: 503)
        var error: GAFError?
        
        //When
        setToken()
        let expectation = expectation(description: "Error from server")
        sut.getHerosWith { result in
            expectation.fulfill()
            switch result {
            case .success(_):
                XCTFail("expected error")
            case .failure(let errorServer):
                error = errorServer
            }
        }
        
        //Then
        wait(for: [expectation], timeout: 1)
        let receivedError = try XCTUnwrap(error)
        XCTAssertEqual(String(describing: receivedError), "Received an error from service The operation couldn’t be completed. (io.keepcoding error 503.)")
    }
    
    //"D13A40E5-4418-4223-9CE6-D2F9A28EBE94"
    
    
    
    func test_getLocationsForHero_ShouldReturn2Locations() throws {
        
        //Given
        let expectedLocation = MockData.mockApiLocations().first!
        setToken()
        MockURLProtocol.requestHandler = { request in
            XCTAssertEqual(request.httpMethod, "POST")
            let expectedAuthorization = "Bearer \(self.token)"
            let authorization = request.value(forHTTPHeaderField: "Authorization")
            XCTAssertEqual(expectedAuthorization, authorization)
            
            let url = URL(string: "https://dragonball.keepcoding.education/api/heros/locations")!
            XCTAssertEqual(url, request.url)
            
            let data = try MockData.mockApiLocationsData()
            let response = MockURLProtocol.urlResponseTest(url: url, statusCode: 200)!
            
            return (response, data)
        }
        var locations: [ApiHeroLocation]?
        
        //When
        let expectation = expectation(description: "Load Locations for a hero")
        
        sut.getLocationsForHeroWith(id: "idHero") { result in
            expectation.fulfill()
            switch result {
            case .success(let responseLocations):
                locations = responseLocations
            case .failure(_):
                XCTFail("Expected success")
            }
        }
        
        //Then
        wait(for: [expectation], timeout: 0.1)
        
        let location = try XCTUnwrap(locations?.first)
        XCTAssertEqual(location.id, expectedLocation.id)
        XCTAssertEqual(location.date, expectedLocation.date)
        XCTAssertEqual(location.longitude, expectedLocation.longitude)
        XCTAssertEqual(location.latitude, expectedLocation.latitude)
        XCTAssertEqual(location.hero?.id, expectedLocation.hero?.id)
        XCTAssertEqual(locations?.count ?? 0, 2)
        
    }
    
    func test_getLocationss_serviceError() throws {
        //Given
        MockURLProtocol.error = NSError(domain: "io.keepcoding", code: 503)
        var error: GAFError?
        
        //When
        setToken()
        let expectation = expectation(description: "Error from server")
        sut.getLocationsForHeroWith(id: "idHero") { result in
            expectation.fulfill()
            switch result {
            case .success(_):
                XCTFail("expected error")
            case .failure(let errorServer):
                error = errorServer
            }
        }
        
        //Then
        wait(for: [expectation], timeout: 1)
        let receivedError = try XCTUnwrap(error)
        XCTAssertEqual(String(describing: receivedError), "Received an error from service The operation couldn’t be completed. (io.keepcoding error 503.)")
    }
    
    func test_getTransformationsForHero_ShouldReturn14TRansformations() throws {
        
        //Given
        let expectedTransformation = MockData.mockApiTransformations().first!
        setToken()
        MockURLProtocol.requestHandler = { request in
            XCTAssertEqual(request.httpMethod, "POST")
            let expectedAuthorization = "Bearer \(self.token)"
            let authorization = request.value(forHTTPHeaderField: "Authorization")
            XCTAssertEqual(expectedAuthorization, authorization)
            
            let url = URL(string: "https://dragonball.keepcoding.education/api/heros/tranformations")!
            XCTAssertEqual(url, request.url)
            
            let data = try MockData.mockApiTransformationsData()
            let response = MockURLProtocol.urlResponseTest(url: url, statusCode: 200)!
            
            return (response, data)
        }
        var transformations: [ApiTransformation]?
        
        //When
        let expectation = expectation(description: "Load transformations for a hero")
        
        sut.getTransformationsForHeroWith(id: "idHero") { result in
            expectation.fulfill()
            switch result {
            case .success(let responseTransformations):
                transformations = responseTransformations
            case .failure(_):
                XCTFail("Expected success")
            }
        }
        
        //Then
        wait(for: [expectation], timeout: 0.1)
        
        let transformation = try XCTUnwrap(transformations?.first)
        XCTAssertEqual(transformation.id, expectedTransformation.id)
        XCTAssertEqual(transformation.name, expectedTransformation.name)
        XCTAssertEqual(transformation.description, expectedTransformation.description)
        XCTAssertEqual(transformation.photo, expectedTransformation.photo)
        XCTAssertEqual(transformation.hero?.id, expectedTransformation.hero?.id)
        XCTAssertEqual(transformations?.count ?? 0, 14)
        
    }
    
    func test_Transformations_serviceError() throws {
        //Given
        MockURLProtocol.error = NSError(domain: "io.keepcoding", code: 503)
        var error: GAFError?
        
        //When
        setToken()
        let expectation = expectation(description: "Error from server")
        sut.getTransformationsForHeroWith(id: "idHero") { result in
            expectation.fulfill()
            switch result {
            case .success(_):
                XCTFail("expected error")
            case .failure(let errorServer):
                error = errorServer
            }
        }
        
        //Then
        wait(for: [expectation], timeout: 1)
        let receivedError = try XCTUnwrap(error)
        XCTAssertEqual(String(describing: receivedError), "Received an error from service The operation couldn’t be completed. (io.keepcoding error 503.)")
    }
    
    private func setToken() {
        MockKeyChainStorage().set(token: self.token)
    }
    
}
