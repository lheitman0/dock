import SwiftUI

struct HomeView: View {
    let model: Model

    @State private var showingEmergencyUnlock = false
    @State private var showingRecap = false
    @State private var showingSettings = false
    @State private var showingUnlock = false

    private var isSunday: Bool {
        Calendar.current.component(.weekday, from: .now) == 1
    }

    private var currentWeekTotal: TimeInterval {
        model.focus.dailyTotals(weekOf: .now)
            .reduce(0) { $0 + $1.seconds }
    }

    private var historySummary: String {
        if model.focus.history.isEmpty {
            return "Your first session starts on the dish"
        }
        let week = "\(formatFocusDuration(currentWeekTotal)) this week"
        let streak = model.focus.streakDays()
        return streak > 0 ? "\(streak)-day streak · \(week)" : week
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar

            if model.focus.isFocused {
                focusingContent
            } else {
                freeContent
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background.ignoresSafeArea())
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(model.focus.isFocused ? "home.focusing" : "home.free")
        .fullScreenCover(isPresented: $showingUnlock) {
            UnlockRitualView(model: model)
        }
        .sheet(isPresented: $showingEmergencyUnlock) {
            EmergencyUnlockView(model: model)
                .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $showingRecap) {
            RecapView(model: model)
                .presentationDetents([.large])
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView(model: model)
                .presentationDetents([.large])
        }
    }

    private var topBar: some View {
        HStack {
            Spacer()

            Button {
                showingSettings = true
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 20, weight: .medium))
                    .frame(width: 44, height: 44)
            }
            .foregroundStyle(.primary)
            .accessibilityLabel("Settings")
            .accessibilityIdentifier("home.settings")
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    private var freeContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer(minLength: 48)

            VStack(alignment: .leading, spacing: 10) {
                Text("Your phone is free")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(.primary)

                Text("Set it on the dish to focus")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 40)

            Button {
                showingRecap = true
            } label: {
                HStack(spacing: 12) {
                    Text(historySummary)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)

                    Spacer(minLength: 8)

                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("home.history")

            if isSunday {
                Button {
                    showingRecap = true
                } label: {
                    HStack {
                        Image(systemName: "sparkles")
                        Text("Your week is ready")
                            .font(.subheadline.weight(.medium))
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                    }
                    .foregroundStyle(.black)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.accent, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("home.recapBanner")
                .padding(.top, 12)
            }

            Spacer()
        }
        .padding(.horizontal, 24)
    }

    private var focusingContent: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 28)

            BreathingOrb()

            if let since = model.focus.since {
                Text(timerInterval: since ... .distantFuture, countsDown: false)
                    .font(.system(size: 48, weight: .light, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(.primary)
                    .padding(.top, 32)

                Text("on the dish since \(since.formatted(date: .omitted, time: .shortened))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.top, 8)
            }

            Spacer(minLength: 28)

            VStack(spacing: 14) {
                if model.link.docked == true {
                    Button("Unlock") {
                        showingUnlock = true
                    }
                    .font(.headline)
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Theme.accent, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .accessibilityIdentifier("home.unlock")
                } else {
                    Text("Put it back on the dish to unlock")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                }

                Button("Can't reach the dish?") {
                    showingEmergencyUnlock = true
                }
                .font(.footnote.weight(.medium))
                .foregroundStyle(.secondary)
                .buttonStyle(.plain)
                .accessibilityIdentifier("home.emergency")
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct BreathingOrb: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var breathing = false

    var body: some View {
        ZStack {
            Circle()
                .fill(Theme.accent.opacity(0.08))
                .frame(width: 210, height: 210)
                .blur(radius: 28)
                .scaleEffect(breathing ? 1.10 : 0.88)

            Circle()
                .fill(Theme.accent.opacity(0.13))
                .frame(width: 150, height: 150)
                .blur(radius: 18)
                .scaleEffect(breathing ? 1.08 : 0.90)

            Circle()
                .fill(Theme.accent.opacity(0.34))
                .frame(width: 94, height: 94)
                .blur(radius: 6)
                .scaleEffect(breathing ? 1.06 : 0.94)

            Circle()
                .stroke(Theme.accent.opacity(0.72), lineWidth: 1)
                .frame(width: 80, height: 80)
        }
        .animation(
            reduceMotion ? nil : .easeInOut(duration: 4).repeatForever(autoreverses: true),
            value: breathing
        )
        .onAppear {
            if !reduceMotion {
                breathing = true
            }
        }
        .accessibilityHidden(true)
    }
}

private func formatFocusDuration(_ seconds: TimeInterval) -> String {
    let totalMinutes = max(0, Int(seconds / 60))
    let hours = totalMinutes / 60
    let minutes = totalMinutes % 60
    if hours > 0 {
        return "\(hours)h \(minutes)m"
    }
    return "\(minutes)m"
}
