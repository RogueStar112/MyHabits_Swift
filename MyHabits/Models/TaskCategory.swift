import Foundation
import SwiftData

@Model
class TaskCategory {
    var id: UUID
    var name: String
    var colorHex: String
    
    @Relationship(inverse: \Task.category)
    var tasks: [Task] = []

    init(
        id: UUID = UUID(),
        name: String,
        colorHex: String
    ) {
        self.id = id
        self.name = name
        self.colorHex = colorHex
    }
}
