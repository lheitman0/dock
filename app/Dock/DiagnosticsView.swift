import Foundation
import SwiftUI

struct DiagnosticsView: View {
    let log: EventLog

    var body: some View {
        List {
            Section {
                LabeledContent("Current launch", value: log.launch)
                    .font(.caption)
            } header: {
                Text("Diagnostics")
            }

            Section("Recent events") {
                if log.recent.isEmpty {
                    ContentUnavailableView("No events", systemImage: "waveform.path.ecg")
                } else {
                    ForEach(log.recent) { event in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(Date(timeIntervalSince1970: Double(event.atMs) / 1_000), format: .dateTime.hour().minute().second())
                                    .monospacedDigit()
                                Text(event.kind + (event.seq.map { " #\($0)" } ?? ""))
                                Spacer()
                            }
                            Text(details(for: event))
                                .foregroundStyle(.secondary)
                        }
                        .font(.caption)
                    }
                }
            }
        }
        .navigationTitle("Diagnostics")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func details(for event: Event) -> String {
        [event.latencyMs.map { "\($0) ms" } ?? "latency unavailable", event.appState, "launch \(event.launch)"]
            .joined(separator: " · ")
    }
}
