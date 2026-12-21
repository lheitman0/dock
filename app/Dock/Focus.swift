import Foundation
import Observation

enum EndReason: String, Codable {
    case phrase
    case emergency
}

enum Milestone: String, Codable, CaseIterable {
    case firstHour
    case weekStreak
    case tenHours

    var title: String {
        switch self {
        case .firstHour: "Your first hour on the dish"
        case .weekStreak: "Seven days in a row"
        case .tenHours: "Ten hours on the dish"
        }
    }
}

struct FocusRecord: Codable, Identifiable {
    let id: UUID
    let start: Date
    var end: Date?
    var endedBy: EndReason?
}

@Observable
final class Focus {
    static let emergencyAllowance = 3
    static let emergencyWindow: TimeInterval = 30 * 24 * 60 * 60

    private(set) var since: Date?
    private(set) var history: [FocusRecord] {
        didSet { persistHistory() }
    }
    var glowEnabled: Bool {
        didSet { UserDefaults.standard.set(glowEnabled, forKey: Self.glowEnabledKey) }
    }

    private static let historyKey = "focusHistory"
    private static let glowEnabledKey = "focusGlowEnabled"
    private static let celebratedMilestonesKey = "focusCelebratedMilestones"

    private var celebratedMilestones: Set<Milestone>

    init() {
        let savedHistory = UserDefaults.standard.data(forKey: Self.historyKey)
            .flatMap { try? JSONDecoder().decode([FocusRecord].self, from: $0) } ?? []
        let sorted = savedHistory.sorted { $0.start > $1.start }
        history = sorted
        since = sorted.first(where: { $0.end == nil })?.start
        glowEnabled = UserDefaults.standard.object(forKey: Self.glowEnabledKey) as? Bool ?? true
        celebratedMilestones = UserDefaults.standard.data(forKey: Self.celebratedMilestonesKey)
            .flatMap { try? JSONDecoder().decode(Set<Milestone>.self, from: $0) } ?? []
    }

    var isFocused: Bool { since != nil }

    func start(at: Date = .now) {
        guard !isFocused else { return }
        history.insert(FocusRecord(id: UUID(), start: at, end: nil, endedBy: nil), at: 0)
        since = at
    }

    func end(_ reason: EndReason, at: Date = .now) {
        guard let index = history.firstIndex(where: { $0.end == nil }) else {
            since = nil
            return
        }
        history[index].end = at
        history[index].endedBy = reason
        since = nil
    }

    func focusedTime(in interval: DateInterval, now: Date = .now) -> TimeInterval {
        history.reduce(into: 0) { total, record in
            let end = record.end ?? now
            let overlap = min(end, interval.end).timeIntervalSince(max(record.start, interval.start))
            if overlap > 0 { total += overlap }
        }
    }

    func streakDays(now: Date = .now) -> Int {
        let calendar = Calendar.current
        let latestEmergencyEnd = history
            .compactMap { record -> Date? in
                guard record.endedBy == .emergency, let end = record.end, end <= now else { return nil }
                return end
            }
            .max()

        let hasFocusOnDay: (Date) -> Bool = { [history] day in
            guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: day) else { return false }
            return history.contains { record in
                guard latestEmergencyEnd.map({ record.start > $0 }) ?? true else { return false }
                let end = record.end ?? now
                return record.start < endOfDay && end > day && record.start < end
            }
        }

        var day = calendar.startOfDay(for: now)
        if !hasFocusOnDay(day) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: day) else { return 0 }
            day = yesterday
        }

        var count = 0
        while hasFocusOnDay(day) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return count
    }

    func totalFocused(now: Date = .now) -> TimeInterval {
        history.reduce(into: 0) { total, record in
            let end = record.end ?? now
            let duration = end.timeIntervalSince(record.start)
            if duration > 0 {
                total += duration
            }
        }
    }

    func dailyTotals(weekOf date: Date, now: Date = .now) -> [(day: Date, seconds: TimeInterval)] {
        let calendar = Calendar.current
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: date)?.start ?? calendar.startOfDay(for: date)
        return (0..<7).map { offset in
            let day = calendar.date(byAdding: .day, value: offset, to: weekStart) ?? weekStart
            let start = calendar.startOfDay(for: day)
            let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start
            return (day: start, seconds: focusedTime(in: DateInterval(start: start, end: end), now: now))
        }
    }

    func claimNewMilestones(now: Date = .now) -> [Milestone] {
        let total = totalFocused(now: now)
        let reached: Set<Milestone> = Set([
            total >= 60 * 60 ? .firstHour : nil,
            streakDays(now: now) >= 7 ? .weekStreak : nil,
            total >= 10 * 60 * 60 ? .tenHours : nil
        ].compactMap { $0 })

        let newMilestones = Milestone.allCases.filter { reached.contains($0) && !celebratedMilestones.contains($0) }
        guard !newMilestones.isEmpty else { return [] }
        celebratedMilestones.formUnion(newMilestones)
        if let data = try? JSONEncoder().encode(celebratedMilestones) {
            UserDefaults.standard.set(data, forKey: Self.celebratedMilestonesKey)
        }
        return newMilestones
    }

    var emergencyUnlocksLeft: Int {
        max(0, Self.emergencyAllowance - emergencyEnds(asOf: .now).count)
    }

    var nextEmergencyRefill: Date? {
        emergencyEnds(asOf: .now).min()?.addingTimeInterval(Self.emergencyWindow)
    }

    private func emergencyEnds(asOf now: Date) -> [Date] {
        let earliest = now.addingTimeInterval(-Self.emergencyWindow)
        return history.compactMap { record in
            guard record.endedBy == .emergency, let end = record.end,
                  end >= earliest, end <= now else { return nil }
            return end
        }
    }

    private func persistHistory() {
        guard let data = try? JSONEncoder().encode(history) else { return }
        UserDefaults.standard.set(data, forKey: Self.historyKey)
    }
}
