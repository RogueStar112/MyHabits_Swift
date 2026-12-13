import Foundation
import SwiftData

@Model
class Task {
    var id: UUID
    var name: String
    
    var category: TaskCategory?

    init(
        id: UUID = UUID(),
        name: String,
        category: TaskCategory? = nil
    ) {
        self.id = id
        self.name = name
        self.category = category
    }
}
