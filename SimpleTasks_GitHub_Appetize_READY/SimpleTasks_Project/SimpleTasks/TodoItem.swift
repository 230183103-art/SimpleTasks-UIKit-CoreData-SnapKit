import CoreData

// This class matches the TodoItem entity in TodoModel.xcdatamodeld.
@objc(TodoItem)
class TodoItem: NSManagedObject {
    @NSManaged var title: String
    @NSManaged var notes: String
    @NSManaged var dueDate: Date
    @NSManaged var priority: Int16
    @NSManaged var isDone: Bool
    @NSManaged var createdAt: Date

    @nonobjc class func fetchRequest() -> NSFetchRequest<TodoItem> {
        return NSFetchRequest<TodoItem>(entityName: "TodoItem")
    }
}
