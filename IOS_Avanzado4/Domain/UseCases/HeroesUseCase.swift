//
//
//  Created by Jesus Bueno on 12/8/25.
//


import Foundation

protocol HeroesUseCaseProtocol {
    func loadHeroes(filterTerm: String?, sortedAscending: Bool?, completion: @escaping ((Result<[Hero], GAFError>) -> Void))
}

class HeroesUseCase: HeroesUseCaseProtocol {
    
    private let apiProvider: ApiProviderProtocol
    private let storeDataProvider: StoreDataProvider
    
    init(apiProvider: ApiProviderProtocol = GAFApiProvider(), storeDataProvider: StoreDataProvider = StoreDataProvider.shared) {
        self.apiProvider = apiProvider
        self.storeDataProvider = storeDataProvider
    }
    
    func loadHeroes(filterTerm: String? = nil, sortedAscending: Bool? = nil, completion: @escaping ((Result<[Hero], GAFError>) -> Void)) {
        let localHeroes = self.localDataHeros(filterTerm: filterTerm, sortedAscending: sortedAscending)
        guard !localHeroes.isEmpty else {
            apiProvider.getHerosWith(name: "") {[weak self] result in
                switch result {
                case .success(let heroes):
                        self?.storeDataProvider.insert(heroes: heroes)
                    DispatchQueue.main.async {
                        completion(.success(self?.localDataHeros(filterTerm: filterTerm, sortedAscending: sortedAscending) ?? []))
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
            return
        }
        completion(.success(localHeroes))
    }
    
    private func localDataHeros(filterTerm: String?, sortedAscending: Bool?) -> [Hero] {
        var filter: NSPredicate?
        if let filterTerm {
            filter = NSPredicate(format: "name CONTAINS[cd] %@", filterTerm)
        }
        let moHeroes = storeDataProvider.fetchHeroes(filter: filter, sortAscending: sortedAscending ?? true)
        if !moHeroes.isEmpty {
            return moHeroes.map({Hero(moHero: $0)})
        }
        return []
    }
}
