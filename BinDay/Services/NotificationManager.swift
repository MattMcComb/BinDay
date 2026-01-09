import UserNotifications
import Foundation

class NotificationManager {
    static let shared = NotificationManager()

    private init() {}

    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if let error = error {
                print("Notification permission error: \(error)")
            }
        }
    }

    func scheduleNotifications(settings: UserSettings) {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        // Schedule notifications for the next 8 weeks (4 of each type)
        let calendar = Calendar.current
        let today = Date()

        for weekOffset in 0..<8 {
            guard let collectionDate = nextCollectionDate(from: today, weekOffset: weekOffset, settings: settings) else {
                continue
            }

            let weekType = weekTypeForDate(collectionDate, settings: settings)
            let bins = weekType.bins

            // Schedule for evening before
            guard let notificationDate = calendar.date(byAdding: .day, value: -1, to: collectionDate) else {
                continue
            }

            var dateComponents = calendar.dateComponents([.year, .month, .day], from: notificationDate)
            dateComponents.hour = settings.notificationHour
            dateComponents.minute = settings.notificationMinute

            let binNames = bins.map { $0.displayName }.joined(separator: " and ")

            let content = UNMutableNotificationContent()
            content.title = "Bin Collection Tomorrow"
            content.body = "Put out your \(binNames) bin\(bins.count > 1 ? "s" : "")."
            content.sound = .default

            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
            let identifier = "binday-\(collectionDate.timeIntervalSince1970)"

            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
            center.add(request)
        }
    }

    private func nextCollectionDate(from date: Date, weekOffset: Int, settings: UserSettings) -> Date? {
        let calendar = Calendar.current
        var components = DateComponents()
        components.weekday = settings.collectionDay

        guard var nextDate = calendar.nextDate(after: date, matching: components, matchingPolicy: .nextTime) else {
            return nil
        }

        if weekOffset > 0 {
            nextDate = calendar.date(byAdding: .weekOfYear, value: weekOffset, to: nextDate) ?? nextDate
        }

        return nextDate
    }

    private func weekTypeForDate(_ date: Date, settings: UserSettings) -> WeekType {
        let calendar = Calendar.current
        let referenceWeek = calendar.component(.weekOfYear, from: settings.referenceDate)
        let targetWeek = calendar.component(.weekOfYear, from: date)
        let referenceYear = calendar.component(.yearForWeekOfYear, from: settings.referenceDate)
        let targetYear = calendar.component(.yearForWeekOfYear, from: date)

        let yearDiff = targetYear - referenceYear
        let weekDiff = targetWeek - referenceWeek + (yearDiff * 52)

        if weekDiff % 2 == 0 {
            return settings.referenceWeekType
        } else {
            return settings.referenceWeekType.opposite
        }
    }
}
