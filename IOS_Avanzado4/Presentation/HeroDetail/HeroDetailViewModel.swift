//
//
//  Created by Jesus Bueno on 12/8/25.
//


import Foundation
import MapKit


enum HeroDetailStatus {
    case updatedLocations
    case updatedTransformations(items: [HeroTransformation])
    case errorUpdatingLocations(message: String)
    case errorUpdatingTransformations(message: String)
    case none
}

class HeroDetailViewModel {

    private var hero: Hero
    private var locations: [HeroLocation] = []
    private var transformations: [HeroTransformation] = []
    private var useCase: HeroDetailUseCaseProtocol
    
    var statusChanged: GAFObservable<HeroDetailStatus> = GAFObservable(.none)
    var annotations: [HeroAnnotation] = []
    
    init(hero: Hero, useCase: HeroDetailUseCaseProtocol = HeroDetailUseCase()) {
        self.hero = hero
        self.useCase = useCase
    }
    
    func loadData() {
        loadLoactions()
        loadTransFormations()
    }
    
    private func loadLoactions() {
        useCase.loadLocationsForHeroWith(id: hero.id) { [weak self] result in
            switch result {
            case .success(let locations):
                self?.locations = locations
                self?.updateAnotations()
            case .failure(let error):
                self?.statusChanged.value = .errorUpdatingLocations(message: error.description)
            }
        }
    }
    
    private func loadTransFormations() {
        useCase.loadTransformationsForHeroWith(id: hero.id) { [weak self] result in
            switch result {
            case .success(let trnasformations):
                self?.transformations = trnasformations.sorted(using: SortDescriptor(\.name))
                self?.statusChanged.value = .updatedTransformations(items: self?.transformations ?? [])
            case .failure(let error):
                self?.statusChanged.value = .errorUpdatingTransformations(message: error.description)
            }
            
        }
    }
    private func updateAnotations() {
        annotations = []
        for location in locations {
            if let coordinate = location.coordinate {
                annotations.append(HeroAnnotation(coordinate: coordinate,
                                                  title: hero.name,
                                                  subtitle: location.dataFormatted))
            }
        }
        statusChanged.value = .updatedLocations
    }
    
    func heroDescription() -> String? {
        return hero.description
    }
    
    func getTitle() -> String? {
        hero.name
    }
    
    func transformationFor(indexPath: IndexPath) -> HeroTransformation? {
        if indexPath.row < transformations.count {
            return transformations[indexPath.row]
        }
        return nil
    }

}

