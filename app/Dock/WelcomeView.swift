import SwiftUI

struct WelcomeView: View {
    let model: Model

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page = 0
    @State private var ringBreathing = false

    var body: some View {
        Group {
            if page == 0 {
                welcomePage
            } else {
                waitingPage
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onChange(of: model.link.docked) { _, docked in
            if docked == true {
                model.onboarded = true
            }
        }
    }

    private var welcomePage: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer()

            Text(personalNote)
                .font(.system(size: 32, weight: .regular, design: .serif))
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
                .lineSpacing(5)

            if !personalNoteSignature.isEmpty {
                Text(personalNoteSignature)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.top, 18)
            }

            Spacer()

            Button("Begin") {
                page = 1
            }
            .font(.headline)
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(Theme.accent, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .accessibilityIdentifier("welcome.begin")
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 32)
    }

    private var waitingPage: some View {
        VStack(spacing: 0) {
            Spacer()

            ZStack {
                Circle()
                    .stroke(Theme.accent.opacity(0.10), lineWidth: 1)
                    .frame(width: 220, height: 220)
                    .blur(radius: 1)

                Circle()
                    .stroke(Theme.accent.opacity(0.22), lineWidth: 1)
                    .frame(width: 168, height: 168)
                    .blur(radius: 5)
                    .scaleEffect(ringBreathing ? 1.08 : 0.90)

                Circle()
                    .fill(Theme.accent.opacity(0.12))
                    .frame(width: 112, height: 112)
                    .blur(radius: 18)
                    .scaleEffect(ringBreathing ? 1.10 : 0.86)
            }
            .animation(
                reduceMotion ? nil : .easeInOut(duration: 4).repeatForever(autoreverses: true),
                value: ringBreathing
            )
            .accessibilityHidden(true)

            VStack(spacing: 12) {
                Text("Set your phone on the dish")
                    .font(.system(size: 30, weight: .semibold))
                    .multilineTextAlignment(.center)

                Text(model.link.connected ? "Dish found" : "Looking for the dish…")
                    .font(.subheadline)
                    .foregroundStyle(model.link.connected ? Theme.accent : Color.secondary)
            }
            .padding(.top, 44)

            Spacer()
        }
        .padding(.horizontal, 28)
        .accessibilityIdentifier("welcome.waiting")
        .onAppear {
            if !reduceMotion {
                ringBreathing = true
            }
        }
    }
}
