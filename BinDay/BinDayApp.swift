import SwiftUI

@main
struct BinDayApp: App {
    @StateObject private var userSettings = UserSettings()
    @StateObject private var viewModel = BinScheduleViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(userSettings)
                .environmentObject(viewModel)
                .onAppear {
                    viewModel.userSettings = userSettings
                    NotificationManager.shared.requestPermission()
                }
        }
    }
}
