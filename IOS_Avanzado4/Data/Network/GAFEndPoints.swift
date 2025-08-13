//
//
//  Created by Jesus Bueno on 12/8/25.
//


import Foundation

enum GAFEndPoints {
    case login
    case heroes
    case locations
    case transformations
    
    func path() -> String {
        switch self {
        case .login:
            return "/api/auth/login"
        case .heroes:
            return "/api/heros/all"
        case .locations:
            return "/api/heros/locations"
        case .transformations:
            return "/api/heros/tranformations"
        }
    }
    
    func authorizationRequired() -> Bool {
        switch self {
        case .heroes, .locations, .transformations:
            return true
        case .login:
            return false
        }
    }
    
    func httpMethod() -> String{
        switch self {
        default:
            return "POST"
        }
    }
}
