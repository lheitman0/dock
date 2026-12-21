import Foundation
import UIKit

struct Event: Codable, Identifiable {
    var id = UUID()
    let atMs: UInt64
    let kind: String
    let seq: UInt32?
    let sentMs: UInt64?
    let appState: String
    let launch: String

    var latencyMs: Int? { sentMs.flatMap { $0 > 0 ? Int(atMs) - Int($0) : nil } }
}

/// Append-only JSON-lines log in Documents (pull it with Finder or devicectl), plus the latest events for the UI.
@Observable
final class EventLog {
    private(set) var recent: [Event] = []
    @ObservationIgnored let launch = String(UUID().uuidString.prefix(8))
    @ObservationIgnored private let url = URL.documentsDirectory.appending(path: "events.jsonl")

    init() {
        if let data = try? Data(contentsOf: url) {
            recent = data.split(separator: UInt8(ascii: "\n")).suffix(200).reversed().compactMap { try? JSONDecoder().decode(Event.self, from: $0) }
        }
    }

    func add(_ kind: String, state: DockState? = nil) {
        let appState = switch UIApplication.shared.applicationState {
        case .active: "active"
        case .inactive: "inactive"
        case .background: "background"
        @unknown default: "unknown"
        }
        let e = Event(atMs: UInt64(Date().timeIntervalSince1970 * 1000), kind: kind, seq: state?.seq, sentMs: state?.sentMs, appState: appState, launch: launch)
        recent.insert(e, at: 0)
        if recent.count > 200 { recent.removeLast() }
        guard var line = try? JSONEncoder().encode(e) else { return }
        line.append(UInt8(ascii: "\n"))
        if let h = try? FileHandle(forWritingTo: url) {
            defer { try? h.close() }
            _ = try? h.seekToEnd()
            try? h.write(contentsOf: line)
        } else {
            try? line.write(to: url)
        }
    }
}
