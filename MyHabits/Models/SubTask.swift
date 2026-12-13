import Foundation
import SwiftData

@Model
class SubTask {
    var id: UUID
    var name: String

    var category: TaskCategory?
    var task: Task?
    
    init(
        id: UUID = UUID(),
        name: String,
        category: TaskCategory? = nil,
        task: Task? = nil
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.task = task
    }
}
