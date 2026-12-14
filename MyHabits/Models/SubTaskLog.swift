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

    init(
        subTask: SubTask? = nil,
        notes: String? = nil,
        dateCompleted: Date
    ) {
        self.id = UUID()
        self.subTask = subTask
        self.notes = notes
        self.dateCompleted = dateCompleted
        self.createdAt = .now
        self.updatedAt = .now
    }
}
