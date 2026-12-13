
import Foundation
import SwiftData

@Model
class SubTaskLog {
    var id: UUID
    var task: Task?
    var notes: String?
    var dateCompleted: Date
    var createdAt: Date
    var updatedAt: Date
    var isScheduled: Bool?

    init(
        id: UUID = UUID(),
        task: Task,
        notes: String,
        dateCompleted: Date,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        isScheduled: Bool = false
    ) {
        self.id = id
        self.task = task
        self.notes = notes
        self.dateCompleted = dateCompleted
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.isScheduled = isScheduled
    }
}
