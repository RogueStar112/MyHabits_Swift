
import SwiftUI
import SwiftData

struct TaskLogsView: View {

    // MARK: - SwiftData

    @Environment(\.modelContext) private var modelContext

    @Query(sort: \TaskLog.dateCompleted, order: .reverse)
    private var taskLogs: [TaskLog]

    let tasks: [Task]
    let days: [Date]

    // MARK: - Cell Selection

    private struct TaskDaySelection: Hashable {
        let taskID: UUID
        let day: Date
    }

    @State private var selectedCells: Set<TaskDaySelection> = []

    // MARK: - Grid Configuration

    private let taskColumnWidth: CGFloat = 150
    private let dayColumnWidth: CGFloat = 65
    private let rowHeight: CGFloat = 40

    private let calendar = Calendar.current

    // MARK: - Date Configuration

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

    // MARK: - Completion Check

    private func isCompleted(_ task: Task, on day: Date) -> Bool {

        let date = calendar.startOfDay(for: day)
        let today = calendar.startOfDay(for: .now)

        guard date <= today else {
            return false
        }

        return logFor(task, on: day) != nil
    }

    // MARK: - Scheduled Check

    private func isScheduled(_ task: Task, on day: Date) -> Bool {
        
        /*
         Checks if a task has been logged in the future.
         If so, then flag it with isScheduled.
         Should a task pass the day it was created,
         isScheduled overrides it, which the user has to manually
         tick off on the day.
         */
        
        
//        guard let log = logFor(task, on: day) else {
//            return false
//        }
//
//        let logDate = calendar.startOfDay(for: log.dateCompleted)
//        let today = calendar.startOfDay(for: .now)
//
//        return (logDate > today &&
//                log.createdAt < log.dateCompleted)
        
        guard let log = logFor(task, on: day) else {
            return false
        }

        let logDate = calendar.startOfDay(for: log.dateCompleted)
        let today = calendar.startOfDay(for: .now)
        
        print ("lcadc", log.createdAt < log.dateCompleted)
        print ("ldtday", logDate != today)
        
        print ("output", log.createdAt < log.dateCompleted && logDate != today)

        return log.createdAt < log.dateCompleted && logDate != today
    }

    // MARK: - Cell Selection

    private func isSelected(_ task: Task, on day: Date) -> Bool {

        let selection = TaskDaySelection(
            taskID: task.id,
            day: calendar.startOfDay(for: day)
        )

        return selectedCells.contains(selection)
    }

    private func toggleCell(_ task: Task, on day: Date) {

        // Prevent duplicate logs
        guard logFor(task, on: day) == nil else {
            return
        }

        let selection = TaskDaySelection(
            taskID: task.id,
            day: calendar.startOfDay(for: day)
        )

        if selectedCells.contains(selection) {
            selectedCells.remove(selection)
        } else {
            selectedCells.insert(selection)
        }
    }

    // MARK: - Submit Logs

    private func submitTasks() {

        guard !selectedCells.isEmpty else {
            return
        }

        for selection in selectedCells {

            // Find corresponding task
            guard let task = tasks.first(where: {
                $0.id == selection.taskID
            }) else {
                continue
            }

            // Prevent duplicate records
            guard logFor(task, on: selection.day) == nil else {
                continue
            }
            
         
            
            let scheduled = isScheduled(task, on: selection.day)
                
            print(task)
            print(selection.day)
            
            print("is scheduled", scheduled)
            
            let log = TaskLog(
                task: task,
                notes: "",
                dateCompleted: selection.day,
                isScheduled: scheduled
            )

            modelContext.insert(log)
        }

        do {
            try modelContext.save()
            selectedCells.removeAll()
        } catch {
            print("Failed to save task logs: \(error)")
        }
    }

    // MARK: - View

    var body: some View {

        VStack(alignment: .leading, spacing: 15) {

            // MARK: - Historical Grid

            ScrollView(.vertical) {

                ScrollView(.horizontal, showsIndicators: true) {

                    Grid(
                        alignment: .leading,
                        horizontalSpacing: 8,
                        verticalSpacing: 8
                    ) {

                        // MARK: - Header Row

                        GridRow {

                            Text("TASK")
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

                        // MARK: - Task Rows

                        ForEach(sortedTasks) { task in

                            GridRow {

                                // Task Name

                                Text(task.name)
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 8)
                                    .frame(
                                        width: taskColumnWidth,
                                        height: rowHeight,
                                        alignment: .leading
                                    )
                                    .background(
                                        Color(
                                            hex: task.category?.colorHex
                                                ?? "#808080"
                                        ).opacity(0.8)
                                    )
                                    .clipShape(
                                        RoundedRectangle(cornerRadius: 6)
                                    )

                                // MARK: - Daily Checkboxes

                                ForEach(days, id: \.self) { day in

                                    let completed = isCompleted(task, on: day)
                                    let scheduled = isScheduled(task, on: day)
                                    let selected = isSelected(task, on: day)

                                    // Existing log indicators

                                    if scheduled {

                                        Image(systemName: "hourglass")
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundStyle(.orange)
                                            .frame(
                                                width: dayColumnWidth,
                                                height: rowHeight
                                            )
                                            .background(
                                                Color.orange.opacity(0.12)
                                            )
                                            .clipShape(
                                                RoundedRectangle(cornerRadius: 6)
                                            )

                                    } else if completed {

                                        Image(systemName: "checkmark")
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundStyle(.green)
                                            .frame(
                                                width: dayColumnWidth,
                                                height: rowHeight
                                            )
                                            .background(
                                                Color.green.opacity(0.12)
                                            )
                                            .clipShape(
                                                RoundedRectangle(cornerRadius: 6)
                                            )

                                    } else {

                                        // Interactive checkbox

                                        Button {
                                            toggleCell(task, on: day)
                                        } label: {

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
                                            .clipShape(
                                                RoundedRectangle(cornerRadius: 6)
                                            )
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                }
            }

            Divider()

            // MARK: - Submit Button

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
                .clipShape(
                    RoundedRectangle(cornerRadius: 10)
                )
            }
            .disabled(selectedCells.isEmpty)
            .opacity(selectedCells.isEmpty ? 0.5 : 1)
            .padding(.horizontal)
        }
    }
}
