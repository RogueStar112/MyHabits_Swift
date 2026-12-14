import Foundation
import SwiftData

@Model
class SubTaskLog {

    var id: UUID
    var subTask: SubTask?
    var notes: String?
    var dateCompleted: Date
    var createdAt: Date
    var updatedAt: Date
    var isScheduled: Bool?

    init(
        subTask: SubTask? = nil,
        notes: String? = nil,
        dateCompleted: Date,
        isScheduled: Bool = false
    ) {
        self.id = UUID()
        self.subTask = subTask
        self.notes = notes
        self.dateCompleted = dateCompleted
        self.createdAt = .now
        self.updatedAt = .now
        self.isScheduled = isScheduled
    }
}
