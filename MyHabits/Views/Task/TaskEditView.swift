import SwiftUI
import SwiftData

struct TaskEditView: View {
    
    @Environment(\.modelContext) private var modelContext
    
    @Bindable var task: Task
    @Query(sort: \TaskCategory.name, order: .forward)
    private var categories: [TaskCategory]
    
    @State private var selectedCategory: TaskCategory?
    

    let onBack: () -> Void

    var body: some View {

        Form {

            TextField("Task Name", text: $task.name)
            
            Picker("Category", selection: $selectedCategory) {

                Text("Uncategorised")
                    .tag(nil as TaskCategory?)

                ForEach(categories) { category in

                    Text(category.name)
                        .tag(category as TaskCategory?)

                }
            }
            .pickerStyle(.menu)
            
        
            Button("Save") {
                
                task.category = selectedCategory
                
                do {
                    try modelContext.save()
                    onBack()
                } catch {
                    print(error)
                }
            }
            
            Button("Go back") {
                onBack()
            }

        }
        .navigationTitle("Edit Task")
    }
}
