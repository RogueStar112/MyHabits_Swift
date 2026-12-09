import SwiftUI
import SwiftData

@main struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        
        .modelContainer(
        for: [
            Task.self,
            TaskCategory.self,
            TaskLog.self
        ]
        )
    }
    
    
}
