
import SwiftUI
import SwiftData

struct UpcomingEventsView: View {

    // MARK: - SwiftData

    @Query private var taskLogs: [TaskLog]
    @Query private var subTaskLogs: [SubTaskLog]

    // MARK: - Event representation

    private struct UpcomingEvent: Identifiable {

        let id: String
        let title: String
        let date: Date
        let type: String
    }

    // MARK: - Upcoming events

    private func upcomingEvents(from now: Date) -> [UpcomingEvent] {

        let cutoff = now.addingTimeInterval(48 * 60 * 60)

        let upcomingTasks = taskLogs.compactMap { log -> UpcomingEvent? in

            guard log.dateCompleted > now,
                  log.dateCompleted <= cutoff else {
                return nil
            }

            return UpcomingEvent(
                id: "task-\(log.persistentModelID)",
                title: log.task?.name ?? "Deleted task",
                date: log.dateCompleted,
                type: "Task"
            )
        }

        let upcomingSubTasks = subTaskLogs.compactMap { log -> UpcomingEvent? in

            guard log.dateCompleted > now,
                  log.dateCompleted <= cutoff else {
                return nil
            }

            return UpcomingEvent(
                id: "subtask-\(log.persistentModelID)",
                title: log.subTask?.name ?? "Deleted subtask",
                date: log.dateCompleted,
                type: "Subtask"
            )
        }

        return (upcomingTasks + upcomingSubTasks)
            .sorted { $0.date < $1.date }
    }

    // MARK: - Date formatting

    private func formattedDate(_ date: Date) -> String {

        date.formatted(
            .dateTime
                .weekday(.wide)
                .month(.abbreviated)
                .day()
                .hour()
                .minute()
        )
    }

    private func countdown(_ date: Date, relativeTo now: Date) -> String {

        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full

        return formatter.localizedString(
            for: date,
            relativeTo: now
        )
    }

    // MARK: - View

    var body: some View {

        TimelineView(.periodic(from: .now, by: 60)) { timeline in

            let now = timeline.date
            let events = upcomingEvents(from: now)

            VStack(alignment: .leading, spacing: 16) {

                HStack {

                    Text("Upcoming events")
                        .font(.title2)
                        .bold()

                    Spacer()

                    Text("Next 48 hours")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if events.isEmpty {

                    ContentUnavailableView(
                        "Nothing coming up",
                        systemImage: "calendar",
                        description: Text(
                            "You have no scheduled tasks or subtasks in the next 48 hours."
                        )
                    )

                } else {

                    VStack(spacing: 12) {

                        ForEach(events) { event in

                            HStack(alignment: .center, spacing: 12) {

                                Image(
                                    systemName: event.type == "Task"
                                        ? "checklist"
                                        : "list.bullet"
                                )
                                .font(.title3)
                                .foregroundStyle(.secondary)
                                .frame(width: 36)

                                VStack(alignment: .leading, spacing: 4) {

                                    Text(event.title)
                                        .font(.headline)

                                    Text(formattedDate(event.date))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)

                                    Text(event.type)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Text(countdown(event.date, relativeTo: now))
                                    .font(.caption)
                                    .bold()
                                    .foregroundStyle(.orange)
                                    .multilineTextAlignment(.trailing)
                            }
                            .padding()
                            .background(
                                Color.secondary.opacity(0.08)
                            )
                            .clipShape(
                                RoundedRectangle(cornerRadius: 12)
                            )
                        }
                    }
                }
            }
            .padding()
        }
    }
}
//
//  UpcomingEventsView.swift
//  MyHabits
//
//  Created by Demie Mistica on 14/12/2026.
//

