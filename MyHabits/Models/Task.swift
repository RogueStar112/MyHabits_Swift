import Foundation
import SwiftData

@Model
class Task {

    var id: UUID
    var name: String

    // A task belongs to one optional category
    var category: TaskCategory?

    // One task has many subtasks
    @Relationship(
        deleteRule: .cascade,
        inverse: \SubTask.task
    )
    var subtasks: [SubTask] = []

    init(
        name: String,
        category: TaskCategory? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.category = category
    }
}
