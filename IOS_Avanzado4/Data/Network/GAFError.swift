//
//
//  Created by Jesus Bueno on 12/8/25.
//


import Foundation

enum GAFError: Error, CustomStringConvertible {
    case requestWasNil
    case service(error: Error)
    case statusCode(code: Int)
    case dataNoReceived
    case parsingData(error: Error?)
    case sessionTokenMissing
    case badUrl
    case heroNotFound(idHero: String)
    
    var description: String {
        switch self {
        case .requestWasNil:
            return "Error creating request"
        case .service(let error):
            return "Received an error from service \(error.localizedDescription)"
        case .statusCode(let code):
            return "Failed request with status code \(code)"
        case .dataNoReceived:
            return "Data no received in service response"
        case .parsingData(let error):
            return "Error parsing data \(error?.localizedDescription ?? "")"
        case .sessionTokenMissing:
            return "Seesion token is missing"
        case .badUrl:
            return "Bad url"
        case .heroNotFound(idHero: let idHero):
            return "Hero wirh id \(idHero) not found"
        }
    }
}
