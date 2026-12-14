import Foundation
import SwiftData

@Model
class TaskCategory {

    var id: UUID
    var name: String
    var colorHex: String

    // One category has many tasks
    @Relationship(
        deleteRule: .nullify,
        inverse: \Task.category
    )
    var tasks: [Task] = []

    init(
        name: String,
        colorHex: String
    ) {
        self.id = UUID()
        self.name = name
        self.colorHex = colorHex
    }
}
