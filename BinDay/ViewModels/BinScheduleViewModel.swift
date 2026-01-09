import Foundation
import Combine

struct UpcomingCollection: Identifiable {
    let id = UUID()
    let date: Date
    let weekType: WeekType
    let bins: [BinType]
}

class BinScheduleViewModel: ObservableObject {
    @Published var upcomingCollections: [UpcomingCollection] = []
    @Published var nextCollection: UpcomingCollection?
    @Published var daysUntilNextCollection: Int = 0

    var userSettings: UserSettings? {
        didSet {
            setupBindings()
            refreshCollections()
        }
    }

    private var cancellables = Set<AnyCancellable>()
    private let calendar = Calendar.current

    init() {}

    private func setupBindings() {
        guard let settings = userSettings else { return }

        settings.objectWillChange
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.refreshCollections()
            }
            .store(in: &cancellables)
    }

    func refreshCollections() {
        guard let settings = userSettings, settings.isConfigured else {
            upcomingCollections = []
            nextCollection = nil
            daysUntilNextCollection = 0
            return
        }

        let today = calendar.startOfDay(for: Date())
        var collections: [UpcomingCollection] = []

        for weekOffset in 0..<8 {
            if let collectionDate = nextCollectionDate(from: today, weekOffset: weekOffset, settings: settings) {
                let weekType = weekTypeForDate(collectionDate, settings: settings)
                let collection = UpcomingCollection(
                    date: collectionDate,
                    weekType: weekType,
                    bins: weekType.bins
                )
                collections.append(collection)
            }
        }

        upcomingCollections = collections
        nextCollection = collections.first

        if let next = nextCollection {
            let components = calendar.dateComponents([.day], from: today, to: next.date)
            daysUntilNextCollection = components.day ?? 0
        }
    }

    private func nextCollectionDate(from date: Date, weekOffset: Int, settings: UserSettings) -> Date? {
        var components = DateComponents()
        components.weekday = settings.collectionDay

        guard var nextDate = calendar.nextDate(after: date.addingTimeInterval(-1), matching: components, matchingPolicy: .nextTime) else {
            return nil
        }

        if weekOffset > 0 {
            nextDate = calendar.date(byAdding: .weekOfYear, value: weekOffset, to: nextDate) ?? nextDate
        }

        return nextDate
    }

    func weekTypeForDate(_ date: Date, settings: UserSettings) -> WeekType {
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

    func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, d MMMM"
        return formatter.string(from: date)
    }

    func shortFormattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, d MMM"
        return formatter.string(from: date)
    }
}
