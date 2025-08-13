//
//  LoginUseCaseTests.swift
//  DragonBall_iOS_AvanzadoTests
//
//  Created by Pedro.
//

import XCTest
@testable import IOS_Avanzado4

final class LoginUseCaseTests: XCTestCase {
    
    var sut: LoginUseCaseProtocol!

    override func setUpWithError() throws {
        try super.setUpWithError()
        sut = LoginUseCase(apiProvider: ApiProviderMock())
    }

    override func tearDownWithError() throws {
        sut = nil
        try super.tearDownWithError()
    }

    func test_login_Success() {
        // Given
        let username = "username"
        let password = "password"
        var success: Bool?
        
        //When
        let expectation = expectation(description: "Get success login")
        sut.loginWith(username: username, password: password) { result in
            switch result {
            case .success(let successResponse):
                success = successResponse
                expectation.fulfill()
            case .failure( _):
                XCTFail("Expected success")
            }
        }
        
        wait(for: [expectation], timeout: 0.1)
        XCTAssertEqual(success, true)
    }
    
    func test_login_Error() {
        // Given
        sut = LoginUseCase(apiProvider: ApiProviderErrorMock())
        let username = "username"
        let password = "password"
        var error: Error?
        
        //When
        let expectation = expectation(description: "Get success login")
        sut.loginWith(username: username, password: password) { result in
            switch result {
            case .success( _):
                XCTFail("Expected error")
            case .failure( let errorResponse):
                expectation.fulfill()
                error = errorResponse
                
            }
        }
        
        wait(for: [expectation], timeout: 0.1)
        XCTAssertNotNil(error)
    }
}
