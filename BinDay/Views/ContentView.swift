import SwiftUI

struct ContentView: View {
    @EnvironmentObject var userSettings: UserSettings
    @EnvironmentObject var viewModel: BinScheduleViewModel
    @State private var showingSettings = false

    var body: some View {
        NavigationStack {
            Group {
                if userSettings.isConfigured {
                    configuredView
                } else {
                    unconfiguredView
                }
            }
            .navigationTitle("Bin Day")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gear")
                    }
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .onAppear {
                viewModel.refreshCollections()
            }
        }
    }

    private var unconfiguredView: some View {
        VStack(spacing: 20) {
            Image(systemName: "trash.circle")
                .font(.system(size: 80))
                .foregroundColor(.secondary)

            Text("Welcome to Bin Day")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Set up your collection schedule to get started.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Button("Configure Schedule") {
                showingSettings = true
            }
            .buttonStyle(.borderedProminent)
            .padding(.top)
        }
        .padding()
    }

    private var configuredView: some View {
        ScrollView {
            VStack(spacing: 24) {
                if let next = viewModel.nextCollection {
                    nextCollectionCard(next)
                }

                upcomingCollectionsList

                councilLink
            }
            .padding()
        }
    }

    private var councilLink: some View {
        Link(destination: URL(string: "http://belfastcity.gov.uk/bins-recycling-environment/bins-boxes-collections/collections")!) {
            Label("Verify dates on Belfast City Council", systemImage: "arrow.up.right.square")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.top, 8)
    }

    private func nextCollectionCard(_ collection: UpcomingCollection) -> some View {
        VStack(spacing: 16) {
            Text("Next Collection")
                .font(.headline)
                .foregroundColor(.secondary)

            Text(viewModel.formattedDate(collection.date))
                .font(.title2)
                .fontWeight(.semibold)

            BinRowView(bins: collection.bins)

            daysCountdown
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 4)
    }

    private var daysCountdown: some View {
        HStack {
            let days = viewModel.daysUntilNextCollection
            if days == 0 {
                Label("Today!", systemImage: "exclamationmark.circle.fill")
                    .font(.headline)
                    .foregroundColor(.red)
            } else if days == 1 {
                Label("Tomorrow", systemImage: "clock.fill")
                    .font(.headline)
                    .foregroundColor(.orange)
            } else {
                Label("\(days) days away", systemImage: "calendar")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.top, 8)
    }

    private var upcomingCollectionsList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Upcoming")
                .font(.headline)
                .foregroundColor(.secondary)

            ForEach(Array(viewModel.upcomingCollections.dropFirst().prefix(6))) { collection in
                HStack {
                    Text(viewModel.shortFormattedDate(collection.date))
                        .font(.subheadline)

                    Spacer()

                    HStack(spacing: 8) {
                        ForEach(collection.bins) { bin in
                            Circle()
                                .fill(bin.color)
                                .frame(width: 16, height: 16)
                        }
                    }

                    Text(collection.weekType.displayName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .frame(width: 90, alignment: .trailing)
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(8)
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(UserSettings())
        .environmentObject(BinScheduleViewModel())
}
