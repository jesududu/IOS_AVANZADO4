//
//
//  Created by Jesus Bueno on 12/8/25.
//


import Foundation


struct ApiHeroLocation: Codable {
    
    let id: String
    let latitude: String?
    let longitude: String?
    let date: String?
    let hero: ApiHero?
    
    enum CodingKeys: String, CodingKey {
        case id
        case latitude = "latitud"
        case longitude = "longitud"
        case date = "dateShow"
        case hero
    }
}

