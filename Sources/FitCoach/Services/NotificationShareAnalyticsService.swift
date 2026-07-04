import Foundation
import os
import UserNotifications

final class NotificationService: NotificationServiceProtocol {
    func requestAuthorization() async throws -> Bool {
        try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
    }

    func scheduleTrainingReminder(weekday: Int, hour: Int, minute: Int) async throws {
        let content = UNMutableNotificationContent()
        content.title = "今天的训练已准备好"
        content.body = "打开 FitCoach CN，看一下今天适合怎么练。"
        content.sound = .default

        var components = DateComponents()
        components.weekday = weekday
        components.hour = hour
        components.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: "training-reminder-\(weekday)", content: content, trigger: trigger)
        try await UNUserNotificationCenter.current().add(request)
    }

    func cancelTrainingReminders() async {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: (1...7).map { "training-reminder-\($0)" })
    }
}

final class ShareService: ShareServiceProtocol {
    func makeWorkoutShareText(session: WorkoutSessionEntity) -> String {
        let minutes = max(1, session.durationSeconds / 60)
        let date = session.startedAt.formatted(date: .abbreviated, time: .omitted)
        return """
        我刚完成了一次训练：\(session.title)
        日期：\(date)
        时长：\(minutes) 分钟
        完成组数：\(session.completedSetCount) 组
        记录来自 FitCoach CN
        """
    }
}

final class AnalyticsService: AnalyticsServiceProtocol {
    private let logger = Logger(subsystem: "cn.fitcoach.app", category: "analytics")

    func track(_ event: AnalyticsEvent, parameters: [String: String] = [:]) {
        // MVP 阶段只保留本地日志接口，不上传 HealthKit 原始数据或可识别健康细节。
        logger.debug("event=\(event.rawValue, privacy: .public) parameters=\(String(describing: parameters), privacy: .private)")
    }
}

struct InsightsAggregator {
    private let calendar: Calendar

    init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    func aggregate(sessions: [WorkoutSessionEntity], referenceDate: Date = Date()) -> InsightSummary {
        let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: referenceDate)?.start ?? referenceDate
        let weekSessions = sessions.filter { $0.startedAt >= startOfWeek }
        let weekDuration = weekSessions.reduce(0) { $0 + $1.durationSeconds / 60 }
        let weekVolume = weekSessions.reduce(0) { $0 + $1.totalVolume }

        let counts = lastEightWeeks(referenceDate: referenceDate).map { weekStart in
            WeeklyInsightPoint(
                weekStart: weekStart,
                value: Double(sessions.filter { calendar.isDate($0.startedAt, equalTo: weekStart, toGranularity: .weekOfYear) }.count)
            )
        }

        let volumes = lastEightWeeks(referenceDate: referenceDate).map { weekStart in
            WeeklyInsightPoint(
                weekStart: weekStart,
                value: sessions
                    .filter { calendar.isDate($0.startedAt, equalTo: weekStart, toGranularity: .weekOfYear) }
                    .reduce(0) { $0 + $1.totalVolume }
            )
        }

        let explanation = weekSessions.isEmpty
            ? "数据还不够，完成一次训练后会生成趋势解释。"
            : "这周已完成 \(weekSessions.count) 次训练，节奏不错。"

        return InsightSummary(
            weekWorkoutCount: weekSessions.count,
            weekDurationMinutes: weekDuration,
            weekVolume: weekVolume,
            weeklyCounts: counts,
            weeklyVolumes: volumes,
            explanation: explanation
        )
    }

    private func lastEightWeeks(referenceDate: Date) -> [Date] {
        let start = calendar.dateInterval(of: .weekOfYear, for: referenceDate)?.start ?? referenceDate
        return (0..<8).reversed().compactMap { offset in
            calendar.date(byAdding: .weekOfYear, value: -offset, to: start)
        }
    }
}
