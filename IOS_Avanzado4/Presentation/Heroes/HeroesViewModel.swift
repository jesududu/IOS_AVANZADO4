//
//
//  Created by Jesus Bueno on 12/8/25.
//


import Foundation

enum HeroesStatus {
    case dataLoaded
    case error(_ msg: String?)
    case none
}

enum SectionHeroes: Int {
    case main
}

class HeroesViewModel {
    private let heroesUseCase: HeroesUseCaseProtocol
    private var heroes: [Hero] = []
    private var searchTask: DispatchWorkItem?
    
    var statusChnged: GAFObservable<HeroesStatus> = .init(.none)
    
    init(heroesUseCase: HeroesUseCaseProtocol = HeroesUseCase(apiProvider: GAFApiProvider())) {
        self.heroesUseCase = heroesUseCase
    }
    
    func loadData(filterTerm: String? = nil, sortAscending: Bool = true) {
        heroesUseCase.loadHeroes(filterTerm: filterTerm, sortedAscending: sortAscending) {[weak self] result in
            switch result {
            case .success(let heroes):
                self?.heroes = heroes
                self?.statusChnged.value = .dataLoaded
            case .failure(let error):
                self?.statusChnged.value = .error(error.description)
            }
        }
    }
    
    func getHeroes() -> [Hero] {
        return heroes
    }
    
    func getHeroAt(index: Int) -> Hero? {
        guard index < heroes.count else {
            return nil
        }
        return heroes[index]
    }
    
    func sortHeroesByName(ascending: Bool) {
        heroes.sort(using: SortDescriptor(\.name, order: ascending ? .forward : .reverse))
        self.statusChnged.value = .dataLoaded
    }
    
    
    func filterHeroesBy(name: String?, ascending: Bool ) {
        searchTask?.cancel()
        searchTask = DispatchWorkItem { [weak self] in
            self?.loadData(filterTerm: name, sortAscending: ascending)
        }
        if let searchTask {
            // Wait 0.5 " to do the query  if a new letter is writed before, cancel, a prepare a new query with the new letter
            DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 0.5, execute: searchTask)
        }
    }
}

