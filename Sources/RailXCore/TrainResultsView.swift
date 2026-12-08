import SwiftUI

/// Results screen for a train search. Live data on Android comes from
/// RailRadar; the iOS app does not ship that API key, so until the key
/// is proxied through a Supabase Edge Function this screen says so
/// plainly instead of showing invented trains.
public struct TrainResultsView: View {
    public let query: TrainSearchQuery
    private let searcher: any TrainSearching

    @State private var trains: [TrainResult] = []
    @State private var message: String?
    @State private var isLoading: Bool = true

    public init(query: TrainSearchQuery, searcher: any TrainSearching = RailRadarTrainSearch()) {
        self.query = query
        self.searcher = searcher
    }

    public var body: some View {
        Group {
            if isLoading {
                ProgressView("Searching trains…")
            } else if let message {
                VStack(spacing: 12) {
                    Image(systemName: "antenna.radiowaves.left.and.right.slash")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                    Text(message)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                }
                .padding()
            } else {
                List(trains) { train in
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(train.number) · \(train.name)")
                            .font(.headline)
                        Text("\(train.depart) → \(train.arrive) · \(train.duration)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        if !train.fromStation.isEmpty {
                            Text("\(train.fromStation) → \(train.toStation)\(train.distance.isEmpty ? "" : " · \(train.distance)")")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle("\(query.fromCode) → \(query.toCode)")
        .task {
            await load()
        }
    }

    private func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            trains = try await searcher.search(query)
            if trains.isEmpty {
                message = "No trains found for \(query.dateString)."
            }
        } catch {
            message = TrainResultsMessage.forError(error)
        }
    }
}

/// The honest message for a failed search. The railradar-proxy Edge
/// Function is deployed and live — a signed-out search fails with 401
/// because the proxy only answers signed-in users, so the message says
/// so instead of blaming the (working) proxy.
public enum TrainResultsMessage {
    public static func forError(_ error: Error) -> String {
        if let trainError = error as? TrainSearchError {
            switch trainError {
            case .liveDataUnavailable:
                return "Live train data isn't reachable right now.\n\nSearches go through the railradar-proxy Supabase Edge Function so the RailRadar API key never ships in this app — no trains are invented in the meantime.\n\nYour existing bookings are under the Trips tab."
            case .searchFailed(let reason):
                if reason.lowercased().contains("401") || reason.lowercased().contains("unauthor") {
                    return "Sign in to search live trains.\n\nThe railradar-proxy only answers signed-in users, so the RailRadar API key never ships in this app. Use the Sign in link on the Search tab — it's the same account as RailX Android."
                }
                return "Train search failed: \(reason)"
            }
        }
        let description = error.localizedDescription.lowercased()
        if description.contains("401") || description.contains("unauthor") {
            return "Sign in to search live trains.\n\nThe railradar-proxy only answers signed-in users, so the RailRadar API key never ships in this app. Use the Sign in link on the Search tab — it's the same account as RailX Android."
        }
        return "Search failed: \(error.localizedDescription)"
    }
}
