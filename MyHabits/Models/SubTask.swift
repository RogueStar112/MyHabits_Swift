import Foundation
import SwiftData

@Model
class SubTask {

    var id: UUID
    var name: String

    var task: Task?

    @Relationship(
        deleteRule: .cascade,
        inverse: \SubTaskLog.subTask
    )
    var logs: [SubTaskLog] = []

    init(
        name: String,
        task: Task? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.task = task
    }
}
