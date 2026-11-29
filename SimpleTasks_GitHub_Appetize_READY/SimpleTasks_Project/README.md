# SimpleTasks — UIKit + Core Data + SnapKit

A deliberately small iOS app suitable for a classroom demo. No SwiftUI, storyboards, or XIB files.

## Open in Xcode

1. Unzip the project.
2. Double-click `SimpleTasks.xcodeproj` (open the PROJECT, not a single Swift file).
3. Let Xcode resolve the **SnapKit 5.6.0** Swift package from GitHub (internet is required the first time).
4. Select an iPhone simulator and press **Cmd + R**.
5. If requested for a real iPhone, choose a Signing Team in the target's Signing & Capabilities. A simulator does not require a paid developer account.

Compatible project format: **Xcode 14**, deployment target: **iOS 15.0**. The project uses Swift 5 and pins SnapKit to 5.6.0 to avoid the Xcode 26 requirement of SnapKit 6.

## Five-minute presentation

1. Tap **+**, add a title, notes, due date, priority, and completed switch. Tap Save; show the success alert.
2. The new task appears in the `UITableView`.
3. Tap the task to see the Detail screen, then tap **Edit**. Change values and save; show the updated details.
4. Go Back, swipe left on the task, and tap Delete; confirm deletion.
5. Add another task, stop the app, relaunch it, and show that the task remains available.
6. Try an empty title to demonstrate validation.

## Core Data model (TodoModel.xcdatamodeld)

Entity: `TodoItem`

| Attribute | Type | Meaning |
|---|---|---|
| title | String | Task name |
| notes | String | Additional details |
| dueDate | Date | Deadline |
| priority | Integer 16 | 0 = Low, 1 = Medium, 2 = High |
| isDone | Boolean | Completion flag |
| createdAt | Date | Record creation time |

The code generation setting is **Manual/None** because the `TodoItem.swift` class is written explicitly, which is easier to explain.

## Files and responsibilities

- `AppDelegate.swift`: application startup, `UINavigationController`.
- `TodoItem.swift`: Core Data `NSManagedObject` subclass and its attributes.
- `DataStore.swift`: `NSPersistentContainer`, `NSManagedObjectContext`, fetch and save.
- `TaskListViewController.swift`: main screen; `UITableView` reading records, swipe-delete.
- `TaskFormViewController.swift`: add/edit form, validation, save changes.
- `TaskDetailViewController.swift`: detailed view, Edit navigation.
- `TodoModel.xcdatamodeld`: Core Data entity with six attributes.

## CRUD demonstration

| Operation | Key code | Screen |
|---|---|---|
| Create | `TodoItem(context: DataStore.shared.context)` then `save()` | Add |
| Read | `context.fetch(request)` | Main |
| Update | Change fields of fetched `TodoItem` then `save()` | Edit |
| Delete | `context.delete(task)` then `save()` | Main (swipe left) |

Persistence is provided by `NSPersistentContainer`'s default SQLite-backed persistent store. `context.save()` commits changes; `context.fetch()` retrieves them after the app restarts.

## Recording for submission

Use **Xcode > Open Developer Tool > Simulator**, run the app, then in Simulator use **File > Record Screen** (menu wording may vary with Xcode version). Record all four CRUD actions and the relaunch persistence test. Export the video separately, and submit it with this ZIP. A simulator recording cannot be generated in this Linux environment.
