//
//
//  Created by Jesus Bueno on 12/8/25.
//


import Foundation

struct HeroTransformation: Codable, Hashable {
    
    let id: String
    let name: String
    let photo: String?
    let description: String?
    
    init(id: String, name: String, photo: String? = nil, description: String? = nil) {
        self.id = id
        self.name = name
        self.photo = photo
        self.description = description
    }
    
    init(transformation: MOTransformation) {
        self.id = transformation.id ?? ""
        self.name = transformation.name ?? ""
        self.photo = transformation.photo
        self.description = transformation.info
    }
}
