//
//
//  Created by Jesus Bueno.
//
//

import Foundation


struct Hero: Identifiable, Hashable {
    let id: String
    let name: String?
    let favorite: Bool?
    let photo: String?
    let description: String?
    
    init (id: String, name: String? = nil, favorite: Bool? = nil, photo: String? = nil, description: String? = nil) {
        self.id = id
        self.name = name
        self.favorite = favorite
        self.photo = photo
        self.description = description
    }
    
    init(apiHero: ApiHero) {
        self.id = apiHero.id
        self.name = apiHero.name
        self.favorite = apiHero.favorite
        self.photo = apiHero.photo
        self.description = apiHero.description
    }
    
    init(moHero: MOHero) {
        self.id = moHero.id ?? ""
        self.name = moHero.name
        self.favorite = moHero.favorite
        self.photo = moHero.photo
        self.description = moHero.info
    }
}
