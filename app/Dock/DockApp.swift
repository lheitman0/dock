import Foundation
import Observation
import SwiftUI
import UserNotifications

let unlockPhrase = "I want to unlock my phone"
let emergencyPhrase = "I need an emergency unlock"

func phraseMatches(_ typed: String, _ target: String) -> Bool {
    let normalize: (String) -> String = {
        $0.split(whereSeparator: \.isWhitespace).joined(separator: " ").lowercased()
    }
    return normalize(typed) == normalize(target)
}

enum UnlockResult {
    case unlocked(focused: TimeInterval, milestones: [Milestone])
    case notDocked
    case wrongPhrase
}

@Observable
final class Model {
    let log: EventLog
    let shield: Shield
    let focus: Focus
    @ObservationIgnored private var dockLink: DockLink!
    var link: DockLink { dockLink }
    var onboarded: Bool {
        didSet { UserDefaults.standard.set(onboarded, forKey: Self.onboardedKey) }
    }

    private static let onboardedKey = "onboarded"

    init() {
        log = EventLog()
        shield = Shield()
        focus = Focus()
        onboarded = UserDefaults.standard.bool(forKey: Self.onboardedKey)
        log.add("launch")
        dockLink = DockLink(log: log) { [unowned self] state in self.dockChanged(state) }
        dockLink.lightOn = focus.isFocused && focus.glowEnabled
    }

    private func dockChanged(_ state: DockState) {
        guard state.docked, !focus.isFocused else { return }
        focus.start()

        if !onboarded {
            onboarded = true
            Task {
                await shield.authorize()
                shield.apply()
                _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
            }
        } else {
            shield.apply()
        }

        dockLink.lightOn = focus.isFocused && focus.glowEnabled

        let content = UNMutableNotificationContent()
        content.title = "Focus started"
        content.body = "Apps locked until the phone is back on the dish and you type the phrase."
        UNUserNotificationCenter.current().add(
            UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        )
    }

    func unlock(with phrase: String) -> UnlockResult {
        guard dockLink.docked == true else { return .notDocked }
        guard phraseMatches(phrase, unlockPhrase) else { return .wrongPhrase }
        let now = Date.now
        let focused = focus.since.map {
            focus.focusedTime(in: DateInterval(start: $0, end: now), now: now)
        } ?? 0
        shield.clear()
        focus.end(.phrase, at: now)
        dockLink.lightOn = false
        log.add("unlocked")
        return .unlocked(focused: focused, milestones: focus.claimNewMilestones(now: now))
    }

    func emergencyUnlock(with phrase: String) -> Bool {
        guard phraseMatches(phrase, emergencyPhrase), focus.emergencyUnlocksLeft > 0 else { return false }
        shield.clear()
        focus.end(.emergency)
        dockLink.lightOn = false
        log.add("emergency unlock")
        return true
    }

    func setGlow(_ on: Bool) {
        focus.glowEnabled = on
        dockLink.lightOn = focus.isFocused && focus.glowEnabled
    }
}

@main
struct DockApp: App {
    @State private var model = Model()

    var body: some Scene {
        WindowGroup {
            ContentView(model: model)
        }
    }
}
