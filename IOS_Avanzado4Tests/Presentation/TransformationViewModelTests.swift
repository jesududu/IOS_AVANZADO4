//
//  TransformationViewModelTests.swift
//  DragonBall_iOS_AvanzadoTests
//
//  Created by Pedro.
//

import XCTest
@testable import IOS_Avanzado4

final class TransformationViewModelTests: XCTestCase {
    
    var sut: TransformationViewModel!
    var transformation: HeroTransformation!
    
    override func setUpWithError() throws {
        try super.setUpWithError()
        transformation = MockData.mockApiTransformations().first?.mapToHeroTransformation()
        sut = TransformationViewModel(transformation: transformation)
    }

    override func tearDownWithError() throws {
        sut = nil
        try super.tearDownWithError()
    }
    
    func test_getImage() {
        // When
        let image = sut.getImage()
        
        // Then
        XCTAssertEqual(image, transformation.photo)
    }
    
    func test_getTitle() {
        // When
        let title = sut.getTitle()
        
        // Then
        XCTAssertEqual(title, transformation.name)
    }
    
    func test_getDescription() {
        // When
        let description = sut.getDescription()
        
        // Then
        XCTAssertEqual(description, transformation.description)
    }
}
