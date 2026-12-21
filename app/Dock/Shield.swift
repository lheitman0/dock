import FamilyControls
import Foundation
import ManagedSettings
import Observation

@Observable
final class Shield {
    var allowed: FamilyActivitySelection {
        didSet {
            UserDefaults.standard.set(try? JSONEncoder().encode(allowed), forKey: Self.allowedKey)
        }
    }
    private(set) var authorized: Bool
    /// Why iOS refused Screen Time access on the last try; nil once approved.
    private(set) var authorizationError: String?

    @ObservationIgnored private let store = ManagedSettingsStore()
    private static let allowedKey = "shieldAllowed"

    var allowedCount: Int {
        allowed.applicationTokens.count + allowed.webDomainTokens.count
    }

    init() {
        allowed = UserDefaults.standard.data(forKey: Self.allowedKey)
            .flatMap { try? JSONDecoder().decode(FamilyActivitySelection.self, from: $0) }
            ?? FamilyActivitySelection()
        authorized = AuthorizationCenter.shared.authorizationStatus == .approved
    }

    func authorize() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            authorizationError = nil
        } catch {
            authorizationError = error.localizedDescription
        }
        authorized = AuthorizationCenter.shared.authorizationStatus == .approved
    }

    func apply() {
        guard authorized else { return }
        store.shield.applicationCategories = .all(except: allowed.applicationTokens)
        store.shield.webDomainCategories = .all(except: allowed.webDomainTokens)
    }

    func clear() {
        store.clearAllSettings()
    }
}
