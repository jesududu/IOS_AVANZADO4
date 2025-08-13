//
//
//  Created by Jesus Bueno.
//
//

import CoreData

enum StoreType {
    case memory, disk
}

class StoreDataProvider {
    
    static var shared: StoreDataProvider = .init()
    
#if DEBUG
    static var sharedTest: StoreDataProvider = .init(storeType: .memory)
#endif
    
    private let persistentContainer: NSPersistentContainer
    private lazy var context: NSManagedObjectContext = {
        let moc = persistentContainer.viewContext
        moc.mergePolicy = NSMergePolicy.mergeByPropertyObjectTrump
        return moc
    }()
    
    private static var managedObjectModel: NSManagedObjectModel = {
        let bundle = Bundle(for: StoreDataProvider.self)
        guard let url = bundle.url(forResource: "Model", withExtension: "momd"),
              let model = NSManagedObjectModel(contentsOf: url) else {
            fatalError("Failed loacting momd file")
        }
        return model
    }()
    
    init(storeType: StoreType = .disk) {
        self.persistentContainer = NSPersistentContainer(name: "Model", managedObjectModel: Self.managedObjectModel)
        if storeType == .memory {
            let persistentStore = persistentContainer.persistentStoreDescriptions.first
            persistentStore?.url = URL(filePath: "/dev/null")
        }
        self.persistentContainer.loadPersistentStores { descriptors, error in
            if let error {
                fatalError("No se ha podido obtener el persistent store \(error)")
            }
        }
    }
    
    // Función para poder testar los casos de error de uan request.
    // Usa genérico para que valga para cualquier tipo de NSMAnagedObjet
    // Podríamos usar MOHero que  conforma NSFetchRequestResult pero nos limitaría para otras entidades
    func perform<T: NSFetchRequestResult>(request: NSFetchRequest<T>) throws -> [T] {
        return try context.fetch(request)
    }
    
    func saveContext() {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            print("Error guardando contexto: \(error)")
        }
    }
    
}

extension StoreDataProvider {
    func insert(heroes: [ApiHero]) {
        context.performAndWait {
            for hero in heroes {
                let newHero = MOHero(context: context)
                newHero.id = hero.id
                newHero.name = hero.name
                newHero.info = hero.description
                newHero.photo = hero.photo
                newHero.favorite = hero.favorite ?? false
            }
            saveContext()
        }
    }
    
    func fetchHeroes(filter: NSPredicate?, sortAscending: Bool = true) -> [MOHero] {
        let request = MOHero.fetchRequest()
        request.predicate = filter
        request.sortDescriptors = [NSSortDescriptor(keyPath: \MOHero.name, ascending: sortAscending)]
        
        do {
            return try self.perform(request: request)
        } catch {
            print(error.localizedDescription)
            return []
        }
    }
    
    func insert(transformations: [ApiTransformation]) {
        for transformation in transformations {
            let newTransFormation = MOTransformation(context: context)
            newTransFormation.id = transformation.id
            newTransFormation.name = transformation.name
            newTransFormation.info = transformation.description
            newTransFormation.photo = transformation.photo
            let filter = NSPredicate(format: "id == %@", transformation.hero?.id ?? "")
            let hero = fetchHeroes(filter: filter).first
            newTransFormation.hero = hero
        }
        
        saveContext()
    }
    
    func insert(locations: [ApiHeroLocation]) {
        for location in locations {
            let newLocation = MOLocation(context: context)
            newLocation.id = location.id
            newLocation.latitude = location.latitude
            newLocation.longitude = location.longitude
            newLocation.date = location.date
            let filter = NSPredicate(format: "id == %@", location.hero?.id ?? "")
            let hero = fetchHeroes(filter: filter).first
            newLocation.hero = hero
        }
    }
    
    func clearBBDD() {
        context.reset()
        let deleteHeroes = NSBatchDeleteRequest(fetchRequest: MOHero.fetchRequest())
        let deleteTransformations = NSBatchDeleteRequest(fetchRequest: MOTransformation.fetchRequest())
        let deleteLocations = NSBatchDeleteRequest(fetchRequest: MOLocation.fetchRequest())
        
        for task in [deleteHeroes, deleteTransformations, deleteLocations] {
            do {
                try context.execute(task)
            } catch let error as NSError {
                print("There was an error removing data from BBDD \(error)")
            }
        }
    }
}
