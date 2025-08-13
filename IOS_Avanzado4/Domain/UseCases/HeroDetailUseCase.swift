//
//
//  Created by Jesus Bueno on 12/8/25.
//


import Foundation

protocol HeroDetailUseCaseProtocol {
    func loadLocationsForHeroWith(id: String, completion: @escaping ((Result<[HeroLocation], GAFError>) -> Void))
    func loadTransformationsForHeroWith(id: String, completion: @escaping ((Result<[HeroTransformation], GAFError>) -> Void))
}

class HeroDetailUseCase: HeroDetailUseCaseProtocol {
    
    private let apiProvider: ApiProviderProtocol
    private let storeDataProvider: StoreDataProvider
    
    deinit {
        print("Hero Detail deinit")
    }
    
    init(apiProvider: ApiProviderProtocol = GAFApiProvider(), storeDataProvider: StoreDataProvider = StoreDataProvider.shared) {
        self.apiProvider = apiProvider
        self.storeDataProvider = storeDataProvider
    }
    
    func loadLocationsForHeroWith(id: String, completion: @escaping ((Result<[HeroLocation], GAFError>) -> Void)) {
        do {
            guard let hero = try getHeroWith(id: id), let locations = hero.locations, !locations.isEmpty else {
                apiProvider.getLocationsForHeroWith(id: id) { [weak self] result in
                    switch result {
                    case .success(let locations):
                        DispatchQueue.main.async {
                            self?.storeDataProvider.insert(locations: locations)
                            let hero = try?  self?.getHeroWith(id: id)
                            let locations = hero?.locations ?? []
                            completion(.success(locations.map({HeroLocation(location: $0)})))
                        }
                    case .failure(let error):
                        completion(.failure(error))
                    }
                }
                return
            }
            completion(.success(locations.map({HeroLocation(location: $0)})))
        } catch {
            completion(.failure(error))
        }
    }
    
    
    func loadTransformationsForHeroWith(id: String, completion: @escaping ((Result<[HeroTransformation], GAFError>) -> Void)) {
        do {
            guard let hero = try getHeroWith(id: id), let transformations = hero.transformations, !transformations.isEmpty else {
                
                apiProvider.getTransformationsForHeroWith(id: id) { [weak self] result in
                    switch result {
                    case .success(let transformations):
                        DispatchQueue.main.async {
                            self?.storeDataProvider.insert(transformations: transformations)
                            let hero = try? self?.getHeroWith(id: id)
                            let transformations = hero?.transformations ?? []
                            completion(.success(transformations.map({HeroTransformation(transformation: $0)})))
                        }
                    case .failure(let error):
                        completion(.failure(error))
                    }
                }
                return
            }
            completion(.success(transformations.map({HeroTransformation(transformation: $0)})))
        } catch {
            completion(.failure(error))
        }
        
    }
    
    private func getHeroWith(id:String) throws(GAFError) -> MOHero? {
        let predicate = NSPredicate(format: "id == %@", id)
        if let hero = storeDataProvider.fetchHeroes(filter: predicate).first {
            return hero
        } else {
            throw GAFError.heroNotFound(idHero: id)
        }
    }
    
}
