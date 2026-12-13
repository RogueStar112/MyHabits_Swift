import SwiftUI
import SwiftData

struct SubTaskCreateView: View {
    
    
    
    @Environment(\.modelContext) private var context

//    @Query(sort: \TaskCategory.name, order: .forward)
//    private var categories: [TaskCategory]
    private var tasks: [Task]

    @State private var subtaskName = ""
    @State private var selectedTask: TaskCategory?

    let onApp: () -> Void

    var body: some View {

        VStack(spacing: 16) {
            
            

            TextField("Subtask name", text: $subtaskName)
                .textFieldStyle(.roundedBorder)

            Picker("Task associated", selection: $selectedTask) {

                Text("Uncategorised")
                    .tag(nil as TaskCategory?)

                ForEach(tasks) { task in

                    Text(task.name)
                        .tag(task as Task?)

                }
            }
            .pickerStyle(.menu)

            Button("Create Subtask") {

                let task = SubTask(
                    name: subtaskName,
                    category: selectedTask
                )

                context.insert(task)

                do {
                    try context.save()

                    subtaskName = ""
                    selectedTask = nil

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
