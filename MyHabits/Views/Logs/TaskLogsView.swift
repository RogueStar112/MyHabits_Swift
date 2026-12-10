
import SwiftUI
import SwiftData

struct TaskLogsView: View {

    // MARK: - SwiftData

    @Query(sort: \TaskLog.dateCompleted, order: .reverse)
    private var taskLogs: [TaskLog]

    let tasks: [Task]
    

    // MARK: - Date Configuration

    let days: [Date]
    
    

    // MARK: - View

    var body: some View {

        VStack(alignment: .leading, spacing: 15) {
//
//            Text("TASK HISTORY")
//                .font(.largeTitle)
//                .bold()
//                .padding(.horizontal)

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

//                        ForEach(tasks) { task in

                           
                            HStack(alignment: .top, spacing: 8) {

                                // Fixed left column (Task names)
                                VStack(spacing: 8) {

                                    ForEach(tasks) { task in

                                        Text(task.name)
                                            .font(.subheadline)
                                            .bold()
                                            .frame(
                                                width: 150,
                                                height: 35,
                                                alignment: .leading
                                            )
                                            .padding(.horizontal, 8)
                                            .background(
                                                Color(
                                                    hex: task.category?.colorHex ?? "#808080"
                                                ).opacity(0.8)
                                            )
                                            .foregroundStyle(.white)
                                            .clipShape(
                                                RoundedRectangle(cornerRadius: 6)
                                            )
                                    }
                                }

                                // Horizontally scrolling daily completion columns
                                ScrollView(.horizontal, showsIndicators: false) {

                                    VStack(spacing: 8) {

                                        ForEach(tasks) { task in

                                            HStack(spacing: 8) {

                                                ForEach(days, id: \.self) { day in

                                                    let completed = taskLogs.contains { log in
                                                        log.task?.id == task.id &&
                                                        Calendar.current.isDate(
                                                            log.dateCompleted,
                                                            inSameDayAs: day
                                                        )
                                                    }

                                                    Text(completed ? "☑️" : "❌")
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
                                }
                            }

                        
                    }
                    .padding()
                }
            }
        }
    }
}
