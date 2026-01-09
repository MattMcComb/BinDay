import Foundation
import Combine

class UserSettings: ObservableObject {
    private let defaults = UserDefaults.standard

    private enum Keys {
        static let collectionDay = "collectionDay"
        static let referenceDate = "referenceDate"
        static let referenceWeekType = "referenceWeekType"
        static let notificationHour = "notificationHour"
        static let notificationMinute = "notificationMinute"
        static let isConfigured = "isConfigured"
    }

    @Published var collectionDay: Int {
        didSet {
            defaults.set(collectionDay, forKey: Keys.collectionDay)
            scheduleNotifications()
        }
    }

    @Published var referenceDate: Date {
        didSet {
            defaults.set(referenceDate, forKey: Keys.referenceDate)
            scheduleNotifications()
        }
    }

    @Published var referenceWeekType: WeekType {
        didSet {
            defaults.set(referenceWeekType.rawValue, forKey: Keys.referenceWeekType)
            scheduleNotifications()
        }
    }

    @Published var notificationHour: Int {
        didSet {
            defaults.set(notificationHour, forKey: Keys.notificationHour)
            scheduleNotifications()
        }
    }

    @Published var notificationMinute: Int {
        didSet {
            defaults.set(notificationMinute, forKey: Keys.notificationMinute)
            scheduleNotifications()
        }
    }

    @Published var isConfigured: Bool {
        didSet {
            defaults.set(isConfigured, forKey: Keys.isConfigured)
        }
    }

    var collectionDayName: String {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        let weekdays = formatter.weekdaySymbols ?? []
        let index = collectionDay % 7
        return weekdays[index]
    }

    init() {
        self.collectionDay = defaults.object(forKey: Keys.collectionDay) as? Int ?? 2 // Default: Monday (2 in Calendar)
        self.referenceDate = defaults.object(forKey: Keys.referenceDate) as? Date ?? Date()
        let weekTypeRaw = defaults.string(forKey: Keys.referenceWeekType) ?? WeekType.weekA.rawValue
        self.referenceWeekType = WeekType(rawValue: weekTypeRaw) ?? .weekA
        self.notificationHour = defaults.object(forKey: Keys.notificationHour) as? Int ?? 19 // 7pm
        self.notificationMinute = defaults.object(forKey: Keys.notificationMinute) as? Int ?? 0
        self.isConfigured = defaults.bool(forKey: Keys.isConfigured)
    }

    private func scheduleNotifications() {
        guard isConfigured else { return }
        NotificationManager.shared.scheduleNotifications(settings: self)
    }

    func markAsConfigured() {
        isConfigured = true
        scheduleNotifications()
    }
}
