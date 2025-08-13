//
//  HeroDetailViewModelTests.swift
//  DragonBall_iOS_Avanzado
//
//  Created by Pedro.
//

//
//  HeroesUseCaseMock.swift
//  DragonBall_iOS_Avanzado
//
//  Created by Pedro.
//



import XCTest
@testable import IOS_Avanzado4

final class HeroDetailUseCaseMock: HeroDetailUseCaseProtocol {
    func loadLocationsForHeroWith(id: String, completion: @escaping ((Result<[HeroLocation], GAFError>) -> Void)) {
        let apiLocations = MockData.mockApiLocations()
        completion(.success(apiLocations.map{$0.mapToHeroLocation()}))
    }
    
    func loadTransformationsForHeroWith(id: String, completion: @escaping ((Result<[HeroTransformation], GAFError>) -> Void)) {
        let apiTransformations = MockData.mockApiTransformations()
        completion(.success(apiTransformations.map({$0.mapToHeroTransformation()})))
    }
}

final class HeroDetailUseCaseErrorMock: HeroDetailUseCaseProtocol {
    func loadLocationsForHeroWith(id: String, completion: @escaping ((Result<[HeroLocation], GAFError>) -> Void)) {
        completion(.failure(.dataNoReceived))
    }
    
    func loadTransformationsForHeroWith(id: String, completion: @escaping ((Result<[HeroTransformation], GAFError>) -> Void)) {
        completion(.failure(.dataNoReceived))
    }
}

final class HeroeDetailViewModelTests: XCTestCase {
    
    var sut: HeroDetailViewModel!
    var heroDetailUseCase: HeroDetailUseCaseProtocol!
    var hero: Hero!
    
    override func setUpWithError() throws {
        try super.setUpWithError()
        heroDetailUseCase = HeroDetailUseCaseMock()
        hero = try Hero(apiHero: MockData.apiHeroGoku())
        sut = HeroDetailViewModel(hero: hero, useCase: heroDetailUseCase)
    }
    
    override func tearDownWithError() throws {
        hero = nil
        heroDetailUseCase = nil
        sut = nil
        try super.tearDownWithError()
    }
    
    func test_LoadData_locations_souldBeCreateAnnotations() {
        //Given
        let expectation = expectation(description: "Load locations for hero")
        sut.statusChanged.bind{ status in
            switch status {
            case .errorUpdatingLocations(_), .errorUpdatingTransformations( _):
                XCTFail("Expected success")
            case .updatedLocations:
                expectation.fulfill()
            case .none, .updatedTransformations( _):
                break
            }
        }

        //When
        sut.loadData()
        
        //Then
        wait(for: [expectation], timeout: 0.1)
        XCTAssertEqual(sut.annotations.count, 2)
    }
    
    func test_LoadData_locations_Error_souldREturnError() {
        //Given
        sut = HeroDetailViewModel(hero: hero, useCase: HeroDetailUseCaseErrorMock())
        var errorMsg: String?
        
        let expectation = expectation(description: "Load locations for hero return error")
        sut.statusChanged.bind{ status in
            switch status {
            case .errorUpdatingLocations(message: let msg):
                errorMsg = msg
                expectation.fulfill()
            case .updatedLocations, .updatedTransformations( _):
                XCTFail("Expected error")
            case .none, .errorUpdatingTransformations( _):
                break
            }
        }

        //When
        sut.loadData()
        
        //Then
        wait(for: [expectation], timeout: 0.1)
        XCTAssertEqual(errorMsg, "Data no received in service response")
    }
    
    func test_LoadData_Transformations_souldReturn_14Transformations() {
        //Given
        var transformations: [HeroTransformation]?
        let expectation = expectation(description: "Load load transformations for hero")
        sut.statusChanged.bind{ status in
            switch status {
            case .errorUpdatingLocations(_), .errorUpdatingTransformations( _):
                XCTFail("Expected success")
            case .updatedTransformations(items: let items):
                transformations = items
                expectation.fulfill()
            case .none, .updatedLocations:
                break
            }
        }

        //When
        sut.loadData()
        
        //Then
        wait(for: [expectation], timeout: 0.1)
        XCTAssertEqual(transformations?.count, 14)
    }
    
    func test_LoadData_Transformations_Error_souldREturnError() {
        //Given
        sut = HeroDetailViewModel(hero: hero, useCase: HeroDetailUseCaseErrorMock())
        var errorMsg: String?
        
        let expectation = expectation(description: "Load transformations for hero return error")
        sut.statusChanged.bind{ status in
            switch status {
            case .errorUpdatingTransformations(message: let msg):
                errorMsg = msg
                expectation.fulfill()
            case .updatedLocations, .updatedTransformations( _):
                XCTFail("Expected error")
            case .none, .errorUpdatingLocations( _):
                break
            }
        }

        //When
        sut.loadData()
        
        //Then
        wait(for: [expectation], timeout: 0.1)
        XCTAssertEqual(errorMsg, "Data no received in service response")
    }
    
    func test_heroDescription() {
        // When
        let description = sut.heroDescription()
        
        //Then
        XCTAssertEqual(description, hero.description)
    }
    
    func test_title() {
        // When
        let title = sut.getTitle()
        
        //Then
        XCTAssertEqual(title, hero.name)
    }
    
    func test_transformationForIndexPath() {
        // Given
        let indexPath = IndexPath(row: 0, section: 0)
        let expectedTransformation = MockData.mockApiTransformations()[indexPath.row].mapToHeroTransformation()
        let expectation = expectation(description: "Load load transformations for hero")
        sut.statusChanged.bind{ status in
            switch status {
            case .errorUpdatingLocations(_), .errorUpdatingTransformations( _):
                XCTFail("Expected success")
            case .updatedTransformations( _):
                expectation.fulfill()
            case .none, .updatedLocations:
                break
            }
        }
        
        // When
        sut.loadData()
        
        wait(for: [expectation], timeout: 0.1)
        let transformation = sut.transformationFor(indexPath: indexPath)
        
        //Then
        XCTAssertEqual(transformation, expectedTransformation)
    }
    
    func test_transformationForIndexPath_outOfBouns() {
        // Given
        let indexPath = IndexPath(row: 0, section: 100)

        // When
        let transformation = sut.transformationFor(indexPath: indexPath)
        
        //Then
        XCTAssertNil(transformation)
    }
}


// Podemos añadir un constructor a la clase para el modelo de la api como hicimos con Hero
// como en los test del ViewModel de Hero
// o crear una extensión en el modelo de la pi para mappear al modelo de Domain
extension ApiHeroLocation {
    func mapToHeroLocation() -> HeroLocation {
        return HeroLocation(id: self.id,
                            latitude: self.latitude ?? "",
                            longitude: self.longitude ?? "",
                            date: self.date ?? "")
    }
}
                            
extension ApiTransformation {
    func mapToHeroTransformation() -> HeroTransformation {
        return HeroTransformation(id: self.id,
                                  name: self.name,
                                  photo: self.photo,
                                  description: self.description)
    }
}
                            
