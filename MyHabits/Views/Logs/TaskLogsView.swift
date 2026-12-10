
import SwiftUI
import SwiftData

struct TaskLogsView: View {

    // MARK: - SwiftData

    @Query(sort: \TaskLog.dateCompleted, order: .reverse)
    private var taskLogs: [TaskLog]

    let tasks: [Task]
    let days: [Date]
    
    private var sortedTasks: [Task] {

        tasks.sorted { first, second in

            let firstCompleted = days.contains { day in
                isCompleted(first, on: day)
            }

            let secondCompleted = days.contains { day in
                isCompleted(second, on: day)
            }

            // Completed tasks appear first
            if firstCompleted != secondCompleted {
                return firstCompleted
            }

            // Alphabetical order within each group
            return first.name.localizedStandardCompare(second.name) == .orderedAscending
        }
    }
    
    private func isScheduled(_ task: Task, on day: Date) -> Bool {

        taskLogs.contains { log in

            guard log.task?.id == task.id else {
                return false
            }

            let logDate = calendar.startOfDay(for: log.dateCompleted)
            let createdDate = calendar.startOfDay(for: log.createdAt)
            let selectedDate = calendar.startOfDay(for: day)
            let today = calendar.startOfDay(for: .now)

            return logDate == selectedDate &&
                   logDate > today &&
                   createdDate < logDate
        }
    }

    // MARK: - Grid Configuration

    private let taskColumnWidth: CGFloat = 150
    private let dayColumnWidth: CGFloat = 65
    private let rowHeight: CGFloat = 40

    private let calendar = Calendar.current

    // MARK: - Completion Check

    private func isCompleted(_ task: Task, on day: Date) -> Bool {

        let today = calendar.startOfDay(for: .now)
        let selectedDate = calendar.startOfDay(for: day)

        guard selectedDate <= today else {
            return false
        }

        return taskLogs.contains { log in

            log.task?.id == task.id &&
            calendar.isDate(
                log.dateCompleted,
                inSameDayAs: day
            )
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

                                // Task name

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

                                // Daily completion indicators

                                ForEach(days, id: \.self) { day in

                                    let scheduled = isScheduled(task, on: day)
                                    let completed = isCompleted(task, on: day)

                                    let icon = scheduled
                                        ? "hourglass"
                                        : completed
                                            ? "checkmark"
                                            : "xmark"

                                    let iconColor: Color = scheduled
                                        ? .orange
                                        : completed
                                            ? .green
                                            : .red

                                    let backgroundColor: Color = scheduled
                                        ? Color.orange.opacity(0.12)
                                        : completed
                                            ? Color.green.opacity(0.12)
                                            : Color.red.opacity(0.12)

                                    Image(systemName: icon)
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundStyle(iconColor)
                                        .frame(
                                            width: dayColumnWidth,
                                            height: rowHeight
                                        )
                                        .background(backgroundColor)
                                        .clipShape(
                                            RoundedRectangle(cornerRadius: 6)
                                        )
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
        }
    }
}
