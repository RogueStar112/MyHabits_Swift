import SwiftUI
import SwiftData

struct TaskCreateView: View {
    
    
    
    @Environment(\.modelContext) private var context

    @Query(sort: \TaskCategory.name, order: .forward)
    private var categories: [TaskCategory]

    @State private var taskName = ""
    @State private var selectedCategory: TaskCategory?

    let onApp: () -> Void

    var body: some View {

        VStack(spacing: 16) {

            TextField("Task name", text: $taskName)
                .textFieldStyle(.roundedBorder)

            Picker("Category", selection: $selectedCategory) {

                Text("Uncategorised")
                    .tag(nil as TaskCategory?)

                ForEach(categories) { category in

                    Text(category.name)
                        .tag(category as TaskCategory?)

                }
            }
            .pickerStyle(.menu)

            Button("Create Task") {

                let task = Task(
                    name: taskName,
                    category: selectedCategory
                )

                context.insert(task)

                do {
                    try context.save()

                    taskName = ""
                    selectedCategory = nil

                } catch {
                    print(error)
                }
            }

            Button("Return to menu") {
                onApp()
            }
            
            
        }
        .padding()
    }
}
