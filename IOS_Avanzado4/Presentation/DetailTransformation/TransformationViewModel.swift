//
//
//  Created by Jesus Bueno on 12/8/25.
//


import Foundation

protocol TransformationProtocol {
    func getImage() -> String?
    func getTitle() -> String
    func getDescription() -> String
}

class TransformationViewModel: TransformationProtocol {
    
    private let transformation: HeroTransformation
    
    init(transformation: HeroTransformation) {
        self.transformation = transformation
    }
    
    func getImage() -> String? {
        return transformation.photo
    }
    
    func getTitle() -> String {
        return transformation.name
    }
    
    func getDescription() -> String {
        return transformation.description ?? ""
    }
}

