import CoreData

// A single Core Data container is shared by all screens.
class DataStore {
    static let shared = DataStore()
    let container: NSPersistentContainer

    var context: NSManagedObjectContext {
        return container.viewContext
    }

    private init() {
        // The name MUST match TodoModel.xcdatamodeld.
        container = NSPersistentContainer(name: "TodoModel")
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("Cannot open Core Data database: \(error)")
            }
        }
    }

    func fetchTasks() throws -> [TodoItem] {
        let request = TodoItem.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        return try context.fetch(request)
    }

    func save() throws {
        if context.hasChanges {
            try context.save()
        }
    }
}
