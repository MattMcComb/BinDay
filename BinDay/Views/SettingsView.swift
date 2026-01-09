import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var userSettings: UserSettings
    @EnvironmentObject var viewModel: BinScheduleViewModel
    @Environment(\.dismiss) var dismiss

    private let weekdays = Calendar.current.weekdaySymbols

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Collection Day", selection: $userSettings.collectionDay) {
                        ForEach(1...7, id: \.self) { day in
                            Text(weekdays[day - 1]).tag(day)
                        }
                    }
                } header: {
                    Text("Collection Day")
                } footer: {
                    Text("Select the day of the week when your bins are collected.")
                }

                Section {
                    Picker("This Week's Bins", selection: $userSettings.referenceWeekType) {
                        ForEach(WeekType.allCases) { weekType in
                            Text(weekType.displayName).tag(weekType)
                        }
                    }
                    .onChange(of: userSettings.referenceWeekType) { _, _ in
                        userSettings.referenceDate = Date()
                    }
                } header: {
                    Text("Current Week")
                } footer: {
                    Text("Select which bins are being collected this week. The app will alternate from here.")
                }

                Section {
                    HStack {
                        Text("Reminder Time")
                        Spacer()
                        TimePicker(hour: $userSettings.notificationHour, minute: $userSettings.notificationMinute)
                    }
                } header: {
                    Text("Notifications")
                } footer: {
                    Text("You'll receive a reminder at this time the evening before collection day.")
                }

                if userSettings.isConfigured {
                    Section {
                        previewSection
                    } header: {
                        Text("Preview")
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        if !userSettings.isConfigured {
                            userSettings.markAsConfigured()
                        }
                        viewModel.refreshCollections()
                        dismiss()
                    }
                }
            }
        }
    }

    private var previewSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(0..<4) { weekOffset in
                if let date = nextCollectionDate(weekOffset: weekOffset) {
                    let weekType = viewModel.weekTypeForDate(date, settings: userSettings)
                    HStack {
                        Text(viewModel.shortFormattedDate(date))
                            .font(.subheadline)
                        Spacer()
                        HStack(spacing: 4) {
                            ForEach(weekType.bins) { bin in
                                Circle()
                                    .fill(bin.color)
                                    .frame(width: 12, height: 12)
                            }
                        }
                        Text(weekType.displayName)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
    }

    private func nextCollectionDate(weekOffset: Int) -> Date? {
        let calendar = Calendar.current
        var components = DateComponents()
        components.weekday = userSettings.collectionDay

        guard var nextDate = calendar.nextDate(after: Date().addingTimeInterval(-1), matching: components, matchingPolicy: .nextTime) else {
            return nil
        }

        if weekOffset > 0 {
            nextDate = calendar.date(byAdding: .weekOfYear, value: weekOffset, to: nextDate) ?? nextDate
        }

        return nextDate
    }
}

struct TimePicker: View {
    @Binding var hour: Int
    @Binding var minute: Int

    var body: some View {
        HStack(spacing: 0) {
            Picker("Hour", selection: $hour) {
                ForEach(0..<24, id: \.self) { h in
                    Text(String(format: "%02d", h)).tag(h)
                }
            }
            .pickerStyle(.wheel)
            .frame(width: 60)
            .clipped()

            Text(":")
                .font(.headline)

            Picker("Minute", selection: $minute) {
                ForEach([0, 15, 30, 45], id: \.self) { m in
                    Text(String(format: "%02d", m)).tag(m)
                }
            }
            .pickerStyle(.wheel)
            .frame(width: 60)
            .clipped()
        }
        .frame(height: 100)
    }
}

#Preview {
    SettingsView()
        .environmentObject(UserSettings())
        .environmentObject(BinScheduleViewModel())
}
