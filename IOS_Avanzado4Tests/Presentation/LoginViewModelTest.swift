//
//  LoginViewModelTest.swift
//  DragonBall_iOS_AvanzadoTests
//
//  Created by Pedro.
//

import XCTest
@testable import IOS_Avanzado4

final class LoginUseCaseMock: LoginUseCaseProtocol {
    func loginWith(username: String, password: String, completion: @escaping ((Result<Bool, GAFError>) -> Void)) {
        completion(.success(true))
    }
}

final class LoginUseCaseErrorMock: LoginUseCaseProtocol {
    func loginWith(username: String, password: String, completion: @escaping ((Result<Bool, GAFError>) -> Void)) {
        completion(.failure(GAFError.dataNoReceived))
    }
}

final class LoginViewModelTest: XCTestCase {

    var sut: LoginViewModel!
    
    override func setUpWithError() throws {
        sut = LoginViewModel(useCase: LoginUseCaseMock())
        try super.setUpWithError()
    }

    override func tearDownWithError() throws {
        try super.tearDownWithError()
    }
    
    
    func test_login_Success() {
        // Given
        let username = "username"
        let password = "password"
        var loginSucees = false
        let expectation = expectation(description: "Login success")
        sut.loginStateChanged.bind { status in
            switch status {
            case .success:
                loginSucees = true
                expectation.fulfill()
            case .failure(_):
                XCTFail("Expected success")
            case .none, .loading:
                break
            }
        }
        
        // When
        sut.loginWith(username: username, password: password)
        
        // Then
        wait(for: [expectation], timeout: 0.1)
        XCTAssertTrue(loginSucees)
    }
    
    
    func test_login_Error() {
        // Given
        sut = LoginViewModel(useCase: LoginUseCaseErrorMock())
        let username = "username"
        let password = "password"
        var error: Error?
        
        let expectation = expectation(description: "Login success")
        sut.loginStateChanged.bind { status in
            switch status {
            case .success:
                XCTFail("Expected error")
            case .failure( let errorResponse):
                error = errorResponse
                expectation.fulfill()
            case .none, .loading:
                break
            }
        }
        
        // When
        sut.loginWith(username: username, password: password)
        
        // Then
        wait(for: [expectation], timeout: 0.1)
        XCTAssertNotNil(error)
    }
    
    func test_validateData() {
        // When
        var (result, msg) = sut.validateData(username: "", password:nil)
        
        // Then
        XCTAssertEqual(result, false)
        XCTAssertEqual(msg, "Debe indicar el email")
        
        // When
        (result, msg) = sut.validateData(username: "email", password:nil)
        
        // Then
        XCTAssertEqual(result, false)
        XCTAssertEqual(msg, "Debe indicar la contraseña")
        
        // When
        (result, msg) = sut.validateData(username: "email", password: "123")
        
        // Then
        XCTAssertEqual(result, false)
        XCTAssertEqual(msg, "La contraseña debe tener 4 o más caracteres")
        
        // When
        (result, msg) = sut.validateData(username: "email", password: "1234")
        
        // Then
        XCTAssertEqual(result, false)
        XCTAssertEqual(msg, "Email no válido")
        
        // When
        (result, msg) = sut.validateData(username: "name@email.com", password: "1234")
        
        // Then
        XCTAssertEqual(result, true)
        XCTAssertEqual(msg, "")
    }
    
    
    
    
    
    func validateData(username: String?, password: String?) ->(Bool, String){
        
        guard let username = username, !username.isEmpty else {
            return (false, "Debe indicar el email")
        }
        
        guard let pass = password, !pass.isEmpty else {
            return (false, "Debe indicar la contraseña")
        }
        
        guard pass.count >= 4 else {
            return (false, "La contraseña debe tener 4 o más caracteres")
        }
        
        guard username.isValidEmail() else {
            return (false, "Email no válido")
        }
        
        return (true, "")
    }

}
