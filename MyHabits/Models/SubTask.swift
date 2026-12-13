import Foundation
import SwiftData

@Model
class SubTask {
    var id: UUID
    var name: String
    var task: Task?
    
    init(
        id: UUID = UUID(),
        name: String,
        task: Task? = nil
    ) {
        self.id = id
        self.name = name
        self.task = task
    }
}
