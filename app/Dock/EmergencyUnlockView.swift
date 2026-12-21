import SwiftUI

struct EmergencyUnlockView: View {
    let model: Model

    @Environment(\.dismiss) private var dismiss

    private var unlocksLeft: Int {
        model.focus.emergencyUnlocksLeft
    }

    private var headline: String {
        let streak = model.focus.streakDays()
        if streak > 0 {
            return "This ends your \(streak)-day streak"
        }
        return "Use this only when the dish is out of reach"
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 24) {
                Text(headline)
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: 8) {
                    Text("\(unlocksLeft) of \(Focus.emergencyAllowance) emergency unlocks left")
                        .font(.body.weight(.medium))
                        .foregroundStyle(.white)

                    if unlocksLeft == 0, let refill = model.focus.nextEmergencyRefill {
                        Text("Your next unlock refills \(refill, style: .relative).")
                            .font(.footnote)
                            .foregroundStyle(.white.opacity(0.62))
                    }
                }

                if unlocksLeft > 0 {
                    PhraseRitual(phrase: emergencyPhrase) {
                        if model.emergencyUnlock(with: emergencyPhrase) {
                            dismiss()
                        }
                    }
                    .padding(.top, 12)
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 24)
            .padding(.top, 28)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.background.ignoresSafeArea())
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("emergency.sheet")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundStyle(Theme.accent)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
