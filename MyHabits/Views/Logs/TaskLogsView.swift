
import SwiftUI
import SwiftData

struct TaskLogsView: View {

    // MARK: - SwiftData

    @Environment(\.modelContext) private var modelContext

    @Query(sort: \TaskLog.dateCompleted, order: .reverse)
    private var taskLogs: [TaskLog]

    @Query(sort: \SubTaskLog.dateCompleted, order: .reverse)
    private var subTaskLogs: [SubTaskLog]

    let tasks: [Task]
    let days: [Date]

    // MARK: - Selection Models

    private enum LogItem: Hashable {
        case task(UUID)
        case subTask(UUID)
    }
    
    private enum SearchLogResult {
        case task(TaskLog)
        case subTask(SubTaskLog)
    }

    private struct DaySelection: Hashable {
        let item: LogItem
        let day: Date
    }

    @State private var selectedCells: Set<DaySelection> = []

    // Expanded task IDs
    @State private var expandedTasks: Set<UUID> = []

    // MARK: - Grid Configuration

    private let taskColumnWidth: CGFloat = 180
    private let dayColumnWidth: CGFloat = 65
    private let rowHeight: CGFloat = 40

    private let calendar = Calendar.current

    private var selectedDate: Date {
        calendar.startOfDay(for: days.last ?? Date())
    }

    // MARK: - Task Sorting

    private var sortedTasks: [Task] {

        tasks.sorted { first, second in

            let firstCompleted = days.contains {
                isCompleted(first, on: $0)
            }

            let secondCompleted = days.contains {
                isCompleted(second, on: $0)
            }

            if firstCompleted != secondCompleted {
                return firstCompleted
            }

            return first.name.localizedStandardCompare(
                second.name
            ) == .orderedAscending
        }
    }

    // MARK: - Log Lookup

    private func logFor(_ task: Task, on day: Date) -> TaskLog? {

        taskLogs.first { log in
            log.task?.id == task.id &&
            calendar.isDate(
                log.dateCompleted,
                inSameDayAs: day
            )
        }
    }

    private func logFor(_ subTask: SubTask, on day: Date) -> SubTaskLog? {

        subTaskLogs.first { log in
            log.subTask?.id == subTask.id &&
            calendar.isDate(
                log.dateCompleted,
                inSameDayAs: day
            )
        }
    }
    
    private func searchLog(_ item: LogItem, on day: Date) -> SearchLogResult? {

        switch item {

        case .task(let id):
            guard let log = taskLogs.first(where: {
                $0.task?.id == id &&
                calendar.isDate($0.dateCompleted, inSameDayAs: day)
            }) else {
                return nil
            }

            return .task(log)

        case .subTask(let id):
            guard let log = subTaskLogs.first(where: {
                $0.subTask?.id == id &&
                calendar.isDate($0.dateCompleted, inSameDayAs: day)
            }) else {
                return nil
            }

            return .subTask(log)
        }
    }
    
    private func deleteLog(_ item: LogItem, on day: Date) {

        guard let log = searchLog(item, on: day) else {
            return
        }

        switch log {

        case .task(let taskLog):
            modelContext.delete(taskLog)

        case .subTask(let subTaskLog):
            modelContext.delete(subTaskLog)
        }

        do {
            try modelContext.save()
        } catch {
            print("Failed to delete log: \(error)")
        }
    }
    

    // MARK: - Completion Checks

    private func isCompleted(_ task: Task, on day: Date) -> Bool {

        let date = calendar.startOfDay(for: day)
        let today = calendar.startOfDay(for: .now)

        guard date <= today else {
            return false
        }

        return logFor(task, on: day) != nil
    }

    private func isCompleted(_ subTask: SubTask, on day: Date) -> Bool {

        let date = calendar.startOfDay(for: day)
        let today = calendar.startOfDay(for: .now)

        guard date <= today else {
            return false
        }

        return logFor(subTask, on: day) != nil
    }

    // MARK: - Scheduled Check

    private func isScheduled(_ task: Task, on day: Date) -> Bool {

        guard let log = logFor(task, on: day) else {
            return false
        }

        let logDate = calendar.startOfDay(for: log.dateCompleted)
        let today = calendar.startOfDay(for: .now)

        return log.createdAt < log.dateCompleted &&
               logDate != today
    }
    
    private func isScheduled(_ subTask: SubTask, on day: Date) -> Bool {

        guard let log = logFor(subTask, on: day) else {
            return false
        }

        let logDate = calendar.startOfDay(for: log.dateCompleted)
        let today = calendar.startOfDay(for: .now)

        return log.createdAt < log.dateCompleted &&
               logDate != today
    }

    // MARK: - Selection Checks

    private func isSelected(
        _ item: LogItem,
        on day: Date
    ) -> Bool {

        let selection = DaySelection(
            item: item,
            day: calendar.startOfDay(for: day)
        )

        return selectedCells.contains(selection)
    }

    private func addSelection(
        _ item: LogItem,
        on day: Date
    ) {

        selectedCells.insert(
            DaySelection(
                item: item,
                day: calendar.startOfDay(for: day)
            )
        )
    }

    private func removeSelection(
        _ item: LogItem,
        on day: Date
    ) {

        selectedCells.remove(
            DaySelection(
                item: item,
                day: calendar.startOfDay(for: day)
            )
        )
    }

    // MARK: - Parent Task Selection

    private func toggleTask(_ task: Task, on day: Date) {

        // Prevent changing an existing completion
        guard logFor(task, on: day) == nil else {
            return
        }

        let item = LogItem.task(task.id)

        if isSelected(item, on: day) {

            // Untick parent and all selected subtasks
            removeSelection(item, on: day)

            for subTask in task.subtasks {
                removeSelection(.subTask(subTask.id), on: day)
            }

        } else {

            // Tick parent
            addSelection(item, on: day)

            // Automatically select all incomplete subtasks
            for subTask in task.subtasks {

                if logFor(subTask, on: day) == nil {
                    addSelection(.subTask(subTask.id), on: day)
                }
            }
        }
    }
    
    

    // MARK: - Individual SubTask Selection

    private func toggleSubTask(
        _ subTask: SubTask,
        on day: Date
    ) {

        // Prevent changing an existing completion
        guard logFor(subTask, on: day) == nil else {
            return
        }

        let item = LogItem.subTask(subTask.id)

        if isSelected(item, on: day) {

            // Untick subtask
            removeSelection(item, on: day)

        } else {

            // Tick subtask
            addSelection(item, on: day)
        }

        // Automatically update parent completion
        if let parent = subTask.task {
            updateParentCompletion(parent, on: day)
        }
    }

    // MARK: - Expand / Collapse

    private func toggleExpanded(_ task: Task) {

        if expandedTasks.contains(task.id) {
            expandedTasks.remove(task.id)
        } else {
            expandedTasks.insert(task.id)
        }
    }

    // MARK: - Submit Logs

    private func submitTasks() {

        guard !selectedCells.isEmpty else {
            return
        }

        for selection in selectedCells {

            switch selection.item {

            // MARK: Parent Task Log

            case .task(let id):

                guard let task = tasks.first(where: {
                    $0.id == id
                }) else {
                    continue
                }

                guard logFor(task, on: selection.day) == nil else {
                    continue
                }

                let log = TaskLog(
                    task: task,
                    notes: "",
                    dateCompleted: selection.day,
                    isScheduled: isScheduled(task, on: selection.day)
                )

                modelContext.insert(log)

            // MARK: SubTask Log

            case .subTask(let id):

                guard let subTask = tasks
                    .flatMap({ $0.subtasks })
                    .first(where: { $0.id == id })
                else {
                    continue
                }

                guard logFor(subTask, on: selection.day) == nil else {
                    continue
                }

                let log = SubTaskLog(
                    subTask: subTask,
                    notes: "",
                    dateCompleted: selection.day
                )

                modelContext.insert(log)
            }
        }

        do {

            try modelContext.save()

            selectedCells.removeAll()

        } catch {

            print("Failed to save logs: \(error)")
        }
    }

    // MARK: - Task Name Cell

    private func taskNameCell(_ task: Task) -> some View {

        HStack(spacing: 6) {

            Button {
                toggleExpanded(task)
            } label: {

                Image(
                    systemName: expandedTasks.contains(task.id)
                        ? "chevron.down"
                        : "chevron.right"
                )
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 18)
            }
            .buttonStyle(.plain)

            Text(
                task.subtasks.isEmpty
                    ? task.name
                    : "\(task.name) (\(task.subtasks.count))"
            )
            .font(.subheadline)
            .bold()
                .lineLimit(1)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 6)
        .frame(
            width: taskColumnWidth,
            height: rowHeight
        )
        .background(
            Color(
                hex: task.category?.colorHex ?? "#808080"
            ).opacity(0.8)
        )
        .clipShape(RoundedRectangle(cornerRadius: 6))
        
        .contextMenu {
            Button(role: .destructive) {
                modelContext.delete(task)
            } label: {
                Label("Delete Task", systemImage: "trash")
            }
        }
    }

    // MARK: - SubTask Name Cell

    private func subTaskNameCell(_ subTask: SubTask) -> some View {

        HStack(spacing: 6) {

            Text("↳")
                .foregroundStyle(.secondary)

            Text(subTask.name)
                .font(.caption)
                .foregroundStyle(.primary)
                .lineLimit(1)

            Spacer(minLength: 0)
        }
        .padding(.leading, 12)
        .padding(.trailing, 6)
        .frame(
            width: taskColumnWidth,
            height: rowHeight
        )
        .background(Color.gray.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: 6))
        
        .contextMenu {
            Button(role: .destructive) {
                modelContext.delete(subTask)
            } label: {
                Label("Delete Subtask", systemImage: "trash")
            }
        }
        
        
    }

    // MARK: - Completion Cell

    @ViewBuilder
    private func completionCell(
        _ item: LogItem,
        on day: Date,
        completed: Bool,
        scheduled: Bool = false,
        toggle: @escaping () -> Void
    ) -> some View {

        let selected = isSelected(item, on: day)

        let selectedLog = searchLog(item, on: day)
        
        if scheduled {

            Image(systemName: "hourglass")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.orange)
                .frame(
                    width: dayColumnWidth,
                    height: rowHeight
                )
                .background(Color.orange.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .contextMenu {
                    Button(role: .destructive) {
                        deleteLog(item, on: day)
                    } label: {
                        Label("Delete Log", systemImage: "trash")
                    }
                }
            

        } else if completed {

            Image(systemName: "checkmark")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.green)
                .frame(
                    width: dayColumnWidth,
                    height: rowHeight
                )
                .background(Color.green.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .contextMenu {
                    Button(role: .destructive) {
                        deleteLog(item, on: day)
                    } label: {
                        Label("Delete Log", systemImage: "trash")
                    }
                }
            

        } else {

            Button(action: toggle) {

                Image(
                    systemName: selected
                        ? "checkmark.square.fill"
                        : "square"
                )
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(
                    selected ? .blue : .secondary
                )
                .frame(
                    width: dayColumnWidth,
                    height: rowHeight
                )
                .background(
                    selected
                        ? Color.blue.opacity(0.12)
                        : Color.red.opacity(0.06)
                )
                .clipShape(RoundedRectangle(cornerRadius: 6))
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - Synchronise Parent Completion

    private func updateParentCompletion(
        _ parent: Task,
        on day: Date
    ) {

        guard !parent.subtasks.isEmpty else {
            return
        }

        let allCompleted = parent.subtasks.allSatisfy { subTask in

            // Either already saved or selected for submission
            logFor(subTask, on: day) != nil ||
            isSelected(.subTask(subTask.id), on: day)
        }

        let parentItem = LogItem.task(parent.id)

        if allCompleted {

            // Automatically tick parent
            if logFor(parent, on: day) == nil {
                addSelection(parentItem, on: day)
            }

        } else {

            // Untick parent if any subtask is incomplete
            removeSelection(parentItem, on: day)
        }
    }

    // MARK: - View

    var body: some View {

        VStack(alignment: .leading, spacing: 15) {

            ScrollView(.vertical) {

                ScrollView(.horizontal, showsIndicators: true) {

                    Grid(
                        alignment: .leading,
                        horizontalSpacing: 8,
                        verticalSpacing: 8
                    ) {

                        // MARK: Header

                        GridRow {

                            Text("TASK LOG")
                                .font(.caption)
                                .fontWeight(.bold)
                                .frame(
                                    width: taskColumnWidth,
                                    height: 45,
                                    alignment: .leading
                                )

                            ForEach(days, id: \.self) { day in

                                VStack(spacing: 4) {

                                    Text(day.formatted(
                                        .dateTime.weekday(.abbreviated)
                                    ))

                                    Text(day.formatted(
                                        .dateTime.day()
                                    ))
                                }
                                .font(.caption)
                                .fontWeight(.bold)
                                .frame(
                                    width: dayColumnWidth,
                                    height: 45
                                )
                            }
                        }

                        // MARK: Task and SubTask Rows

                        ForEach(sortedTasks) { task in

                            // Parent Task

                            GridRow {

                                taskNameCell(task)
                                

                                ForEach(days, id: \.self) { day in

                                    completionCell(
                                        .task(task.id),
                                        on: day,
                                        completed: isCompleted(task, on: day),
                                        scheduled: isScheduled(task, on: day)
                                    ) {
                                        toggleTask(task, on: day)
                                    }
                                }
                            }

                            // Child SubTasks

                            if expandedTasks.contains(task.id) {

                                ForEach(
                                    task.subtasks.sorted {
                                        $0.name.localizedStandardCompare(
                                            $1.name
                                        ) == .orderedAscending
                                    }
                                ) { subTask in

                                    GridRow {

                                        subTaskNameCell(subTask)

                                        ForEach(days, id: \.self) { day in

                                            completionCell(
                                                .subTask(subTask.id),
                                                on: day,
                                                completed: isCompleted(
                                                    subTask,
                                                    on: day
                                                ),
                                                scheduled: isScheduled(subTask, on: day)
                                            ) {
                                                toggleSubTask(
                                                    subTask,
                                                    on: day
                                                )
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                }
            }

            Divider()

            // MARK: Submit Button

            Button {
                submitTasks()
            } label: {

                HStack {

                    Spacer()

                    Text(
                        "Submit \(selectedCells.count) Selected Logs"
                    )
                    .fontWeight(.bold)

                    Spacer()

                    Image(systemName: "checkmark.circle.fill")
                }
                .padding()
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(.blue)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .disabled(selectedCells.isEmpty)
            .opacity(selectedCells.isEmpty ? 0.5 : 1)
            .padding(.horizontal)
        }
    }
}
