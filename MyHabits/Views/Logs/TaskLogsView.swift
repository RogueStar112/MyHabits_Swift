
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

    // MARK: - Grid Configuration

    private let taskColumnWidth: CGFloat = 150
    private let dayColumnWidth: CGFloat = 65
    private let rowHeight: CGFloat = 40

    private let calendar = Calendar.current

    // MARK: - Completion Check

    private func isCompleted(_ task: Task, on day: Date) -> Bool {

        taskLogs.contains { log in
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

                                    let completed = isCompleted(
                                        task,
                                        on: day
                                    )

                                    Image(
                                        systemName: completed
                                            ? "checkmark"
                                            : "xmark"
                                    )
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundStyle(
                                        completed ? .green : .red
                                    )
                                    .frame(
                                        width: dayColumnWidth,
                                        height: rowHeight
                                    )
                                    .background(
                                        completed
                                            ? Color.green.opacity(0.12)
                                            : Color.red.opacity(0.12)
                                    )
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
