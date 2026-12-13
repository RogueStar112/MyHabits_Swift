import SwiftUI
import SwiftData

struct SubTaskView: View {

    @Environment(\.modelContext) private var context

    private var tasks: [Task]

    @State private var subtaskName = ""
    @State private var selectedTask: Task?

    let onApp: () -> Void
    let onSubTasksCreate: () -> Void

    init(
        tasks: [Task],
        onApp: @escaping () -> Void,
        onSubTasksCreate: @escaping () -> Void
    ) {
        self.tasks = tasks
        self.onApp = onApp
        self.onSubTasksCreate = onSubTasksCreate
    }

    var body: some View {

        VStack(spacing: 16) {

            TextField("Subtask name", text: $subtaskName)
                .textFieldStyle(.roundedBorder)

            Picker("Task associated", selection: $selectedTask) {

                Text("Uncategorised")
                    .tag(nil as Task?)

                ForEach(tasks) { task in
                    Text(task.name)
                        .tag(task as Task?)
                }
            }
            .pickerStyle(.menu)

            Button("Create Subtask") {

                let subtask = SubTask(
                    name: subtaskName,
                    task: selectedTask
                )

                context.insert(subtask)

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
