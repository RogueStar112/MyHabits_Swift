
import SwiftUI
import SwiftData

struct TaskLogsView: View {

    // MARK: - SwiftData

    @Query(sort: \TaskLog.dateCompleted, order: .reverse)
    private var taskLogs: [TaskLog]

    let tasks: [Task]

    // MARK: - Date Configuration

    private var days: [Date] {

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        return (-6...0).compactMap { offset in
            calendar.date(
                byAdding: .day,
                value: offset,
                to: today
            )
        }
    }

    // MARK: - View

    var body: some View {

        VStack(alignment: .leading, spacing: 15) {

            Text("TASK HISTORY")
                .font(.largeTitle)
                .bold()
                .padding(.horizontal)

            ScrollView(.vertical) {

                ScrollView(.horizontal, showsIndicators: true) {

                    VStack(spacing: 10) {

                        // MARK: - Date Headers

                        HStack(spacing: 8) {

                            Text("TASK")
                                .frame(width: 150, alignment: .leading)
                                .fontWeight(.bold)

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
                                .frame(width: 65)
                            }
                        }

                        Divider()

                        // MARK: - Task Rows

                        ForEach(tasks) { task in

                            HStack(spacing: 8) {

                                // Task name
                                Text(task.name)
                                    .font(.subheadline)
                                    .bold()
                                    .frame(
                                        width: 150,
                                        alignment: .leading
                                    )
                                    .padding(8)
                                    .background(
                                        Color(
                                            hex: task.category?.colorHex
                                                ?? "#808080"
                                        ).opacity(0.8)
                                    )
                                    .foregroundStyle(.white)
                                    .clipShape(
                                        RoundedRectangle(cornerRadius: 6)
                                    )

                                // Daily completion status
                                ForEach(days, id: \.self) { day in

                                    let completed = taskLogs.contains {
                                        log in

                                        log.task?.id == task.id &&
                                        Calendar.current.isDate(
                                            log.dateCompleted,
                                            inSameDayAs: day
                                        )
                                    }

                                    Text(completed ? "TRUE" : "FALSE")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundStyle(
                                            completed ? .green : .red
                                        )
                                        .frame(width: 65, height: 35)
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
