
import SwiftUI
import SwiftData

struct AppTaskView: View {

    @Environment(\.modelContext) private var modelContext

    @Query private var tasks: [Task]
    @Query private var categories: [TaskCategory]
    
    @State private var categoryFiltered = "All"
    
    

    let onApp: () -> Void
    let onEdit: (Task) -> Void
    
    var filteredTasks: [Task] {
        if categoryFiltered == "All" {
            return tasks
        }

        return tasks.filter {
            ($0.category?.name ?? "Uncategorised") == categoryFiltered
        }
    }
    
    var body: some View {
        
        
        
        VStack {
            ScrollView(.horizontal) {
                HStack {
                    Button("All") {
                        categoryFiltered = "All"
                    }
                    
                    ForEach(categories, id: \.self) { category in
                        Button(category.name) {
                            categoryFiltered = category.name
                        }
                    }
                }
            }
            
            
            List(filteredTasks) { task in
                Text(task.name)
                    .swipeActions(edge: .trailing) {
                        
                        // Edit button
                        Button {
                            // TODO: Navigate to edit task view
                            onEdit(task)
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                        .tint(.blue)
                        
                        // Delete button
                        Button(role: .destructive) {
                            modelContext.delete(task)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                        
                    }
            }
            
            
            
            Button("Return to Menu") {
                onApp()
            }
            .padding()
        }

        .navigationTitle("My Tasks")

    }

}
