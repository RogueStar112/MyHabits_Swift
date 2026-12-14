
import SwiftUI
import SwiftData
import Playgrounds

struct AppView: View {

    // MARK: - Navigation

    let onBack: () -> Void
    let onTasks: () -> Void
    let onTasksCreate: () -> Void
    let onCategories: () -> Void
    let onCategoriesView: () -> Void
    let onEdit: (Task) -> Void
    let onSubTasksCreate: () -> Void

    // MARK: - SwiftData

    @Query private var categories: [TaskCategory]
    @Query private var tasks: [Task]
    @Query private var taskslogs: [TaskLog]

    @Environment(\.modelContext) private var modelContext

    // MARK: - State

    @State private var resetAlert = false
    @State private var selectedDay = Date()

    @State private var categoryName = ""
    @State private var categoryColor = Color.blue

    @State private var selectedTasks: Set<UUID> = []

    // MARK: - Date Properties

    private var days: [Date] {

        let calendar = Calendar.current
        let selectedDate = calendar.startOfDay(for: selectedDay)

        return (0...6).compactMap { offset in
            calendar.date(
                byAdding: .day,
                value: offset,
                to: selectedDate
            )
        }
    }

    private var relativeDay: String {

        let calendar = Calendar.current

        if calendar.isDateInToday(selectedDay) {
            return "Today"
        } else if calendar.isDateInYesterday(selectedDay) {
            return "Yesterday"
        } else if calendar.isDateInTomorrow(selectedDay) {
            return "Tomorrow"
        } else {
            return selectedDay.formatted(
                .dateTime.weekday(.wide)
            )
        }
    }

    private var selectedDayDisplay: String {

        selectedDay.formatted(
            Date.FormatStyle()
                .weekday(.abbreviated)
                .day()
                .month(.abbreviated)
                .locale(Locale(identifier: "en_GB"))
        )
    }

    // MARK: - Body

    var body: some View {

        ScrollView(.vertical, showsIndicators: true) {

            VStack(spacing: 20) {

                // MARK: Date Navigation

                VStack(spacing: 10) {

                    Text(relativeDay)
                        .font(.headline)
                        .fontWeight(.bold)

                    HStack(spacing: 16) {

                        // Previous day

                        Button {
                            if let date = Calendar.current.date(
                                byAdding: .day,
                                value: -1,
                                to: selectedDay
                            ) {
                                selectedDay = date
                            }
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 14, weight: .bold))
                        }

                        Spacer()

                        // Selected date

                        DatePicker(
                            "",
                            selection: $selectedDay,
                            displayedComponents: .date
                        )
                        .labelsHidden()
                        .datePickerStyle(.compact)

                        Spacer()

                        // Next day

                        Button {
                            if let date = Calendar.current.date(
                                byAdding: .day,
                                value: 1,
                                to: selectedDay
                            ) {
                                selectedDay = date
                            }
                        } label: {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .bold))
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity)
                    .background(Color.gray.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                // MARK: Categories

                VStack(spacing: 15) {

                    HStack(spacing: 15) {

                        Button("Create Category") {
                            onCategories()
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(
                            Color(red: 0, green: 0, blue: 0.5)
                        )
                        .foregroundStyle(.white)
                        .cornerRadius(5)

                        Button("View Category") {
                            onCategoriesView()
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(
                            Color(red: 0, green: 0, blue: 0.5)
                        )
                        .foregroundStyle(.white)
                        .cornerRadius(5)
                    }
                    .padding(.horizontal, 5)

                    // Upcoming Events

                    UpcomingEventsView()

                    // Category List

                    ScrollView(.horizontal, showsIndicators: false) {

                        HStack {

                            ForEach(categories) { category in

                                HStack(spacing: 0) {

                                    Text(category.name)
                                        .font(.headline)

                                    Spacer()

                                    Button(role: .destructive) {
                                        modelContext.delete(category)
                                    } label: {
                                        Image(systemName: "trash")
                                    }
                                }
                                .padding()
                                .frame(width: 160, height: 40)
                                .background(
                                    Color(hex: category.colorHex)
                                        .opacity(0.8)
                                )
                                .clipShape(
                                    RoundedRectangle(cornerRadius: 10)
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                }

                // MARK: Task Logs

                VStack(spacing: 15) {

                    TaskLogsView(
                        tasks: tasks,
                        days: days
                    )

                    // Task Navigation

                    HStack(spacing: 15) {

                        Button("Create Tasks") {
                            onTasksCreate()
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(
                            Color(red: 0, green: 0, blue: 0.5)
                        )
                        .foregroundStyle(.white)
                        .cornerRadius(5)

                        Button("View Tasks") {
                            onTasks()
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(
                            Color(red: 0, green: 0, blue: 0.5)
                        )
                        .foregroundStyle(.white)
                        .cornerRadius(5)
                    }
                    .padding(.horizontal, 5)

                    // Subtask Navigation

                    Button("Create Subtasks") {
                        onSubTasksCreate()
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(
                        Color(red: 0, green: 0, blue: 0.5)
                    )
                    .foregroundStyle(.white)
                    .cornerRadius(5)
                    .padding(.horizontal, 5)
                }

                // MARK: Bottom Navigation

                HStack {

                    Spacer()

                    Button("Back to Onboarding") {
                        onBack()
                    }

                    Spacer()

                    Button("Reset Data", role: .destructive) {
                        resetAlert = true
                    }
                    .alert(
                        "Are you sure you want to reset your data?",
                        isPresented: $resetAlert
                    ) {

                        Button("Reset Data", role: .destructive) {
                            resetData()
                        }

                        Button("Cancel", role: .cancel) {}

                    } message: {
                        Text(
                            "This will permanently delete all your data. There is no undo."
                        )
                    }

                    Spacer()
                }
            }
            .padding()
            .frame(maxWidth: .infinity)
        }
        .background {
            LinearGradient(
                colors: [.green, .white],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        }
    }

    // MARK: - Toggle Selection

    private func toggleTask(_ task: Task) {

        if selectedTasks.contains(task.id) {
            selectedTasks.remove(task.id)
        } else {
            selectedTasks.insert(task.id)
        }
    }

    // MARK: - Delete Task

    private func deleteTask(_ task: Task) {

        selectedTasks.remove(task.id)
        modelContext.delete(task)
    }

    // MARK: - Submit Task Logs

    private func submitTasks() {

        let completedTasks = tasks.filter {
            selectedTasks.contains($0.id)
        }

        for task in completedTasks {

            let log = TaskLog(
                task: task,
                notes: "",
                dateCompleted: selectedDay
            )

            modelContext.insert(log)
        }

        selectedTasks.removeAll()
    }

    // MARK: - Delete All Records

    private func deleteAll<T: PersistentModel>(_ model: T.Type) {

        do {
            try modelContext.delete(model: model)
        } catch {
            print("Failed to delete \(model): \(error)")
        }
    }

    // MARK: - Reset Data

    private func resetData() {

        deleteAll(SubTaskLog.self)
        deleteAll(TaskLog.self)
        deleteAll(SubTask.self)
        deleteAll(Task.self)
        deleteAll(TaskCategory.self)

        do {
            try modelContext.save()
        } catch {
            print("Failed to save reset: \(error)")
        }
    }
}
