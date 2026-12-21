import SwiftUI
import UIKit

struct UnlockRitualView: View {
    let model: Model

    @Environment(\.dismiss) private var dismiss
    @State private var result: UnlockResult?
    @State private var showDishMessage = false
    @State private var ritualID = UUID()

    var body: some View {
        ZStack {
            Theme.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .semibold))
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.white.opacity(0.7))
                    .accessibilityLabel("Close")

                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                Spacer(minLength: 24)

                if let result {
                    resultPage(for: result)
                } else if model.link.docked != true || showDishMessage {
                    dishMessage
                } else {
                    ritual
                }

                Spacer(minLength: 24)
            }
        }
        .preferredColorScheme(.dark)
        .onChange(of: model.link.docked) { _, docked in
            if docked == true {
                showDishMessage = false
            }
        }
    }

    private var ritual: some View {
        VStack(spacing: 28) {
            Text("Type it to unlock")
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(.white)

            PhraseRitual(phrase: unlockPhrase) {
                completeUnlock()
            }
            .id(ritualID)
            .padding(.horizontal, 24)
        }
        .frame(maxWidth: 560)
    }

    private var dishMessage: some View {
        VStack(spacing: 16) {
            Image(systemName: "circle.dashed")
                .font(.system(size: 34, weight: .medium))
                .foregroundStyle(Theme.accent)

            Text("Put it back on the dish")
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)

            Text("Your phone needs to be on the dish before you can unlock.")
                .font(.body)
                .foregroundStyle(.white.opacity(0.62))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: 560)
    }

    @ViewBuilder
    private func resultPage(for result: UnlockResult) -> some View {
        switch result {
        case let .unlocked(focused, milestones):
            VStack(spacing: 24) {
                Text("You focused")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(.white)

                Text(formatRitualDuration(focused))
                    .font(.system(size: 58, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.accent)
                    .monospacedDigit()

                if !milestones.isEmpty {
                    VStack(alignment: .center, spacing: 8) {
                        ForEach(milestones, id: \.self) { milestone in
                            Text(milestone.title)
                                .font(.body.weight(.medium))
                                .foregroundStyle(Theme.accent)
                                .multilineTextAlignment(.center)
                        }
                    }

                    Text(personalNote)
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.62))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }

                Button("Done") {
                    dismiss()
                }
                .font(.body.weight(.semibold))
                .foregroundStyle(.black)
                .frame(minWidth: 132, minHeight: 50)
                .background(Theme.accent, in: Capsule())
                .accessibilityIdentifier("unlock.done")
                .padding(.top, 8)
            }
            .frame(maxWidth: 560)
            .padding(.horizontal, 24)
            .accessibilityIdentifier("unlock.result")

        case .notDocked:
            dishMessage

        case .wrongPhrase:
            ritual
        }
    }

    private func completeUnlock() {
        switch model.unlock(with: unlockPhrase) {
        case let .unlocked(focused, milestones):
            showDishMessage = false
            result = .unlocked(focused: focused, milestones: milestones)
        case .notDocked:
            showDishMessage = true
        case .wrongPhrase:
            ritualID = UUID()
        }
    }
}

struct PhraseRitual: View {
    let phrase: String
    let onComplete: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @FocusState private var inputFocused: Bool
    @State private var typedText = ""
    /// What the hidden field holds; reset to `typedText` after a rejected keystroke so the field never keeps it.
    @State private var fieldText = ""
    @State private var shake = false
    @State private var hasCompleted = false
    private static let maxBurst = 3

    private var normalizedPhrase: String {
        normalizeWhitespace(phrase)
    }

    var body: some View {
        VStack(spacing: 14) {
            phraseDisplay
                .frame(maxWidth: .infinity)
                .keypadShake(shake: shake, reduceMotion: reduceMotion)

            GeometryReader { proxy in
                let progress = normalizedPhrase.isEmpty
                    ? 0
                    : CGFloat(typedText.count) / CGFloat(normalizedPhrase.count)

                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(.white.opacity(0.14))

                    Capsule()
                        .fill(Theme.accent)
                        .frame(width: proxy.size.width * min(1, max(0, progress)))
                }
            }
            .frame(height: 3)

            TextField("", text: $fieldText)
                .onChange(of: fieldText) { _, proposed in
                    guard proposed != typedText else { return }
                    acceptChange(from: typedText, to: proposed)
                    if fieldText != typedText { fieldText = typedText }
                }
                .focused($inputFocused)
                .opacity(0.01)
                .frame(width: 1, height: 1)
                .autocorrectionDisabled(true)
                .textInputAutocapitalization(.never)
                .textContentType(.none)
                .accessibilityIdentifier("ritual.field")
        }
        .onAppear {
            inputFocused = true
        }
    }

    private var phraseDisplay: some View {
        let typed = Text(typedText)
            .foregroundStyle(Theme.accent)
        let remaining = Text(String(normalizedPhrase.dropFirst(typedText.count)))
            .foregroundStyle(.white.opacity(0.24))

        return (typed + remaining)
            .font(.system(size: 32, weight: .semibold, design: .rounded))
            .multilineTextAlignment(.center)
            .lineSpacing(5)
            .accessibilityLabel("\(typedText)\(String(normalizedPhrase.dropFirst(typedText.count)))")
    }

    private func acceptChange(from oldValue: String, to newValue: String) {
        if newValue.count < oldValue.count {
            typedText = normalizeWhitespace(newValue)
            return
        }

        // Fast typing can deliver a few keystrokes in one change; anything longer is a paste.
        let normalized = normalizeWhitespace(newValue)
        guard normalized.count - oldValue.count <= Self.maxBurst else {
            rejectInput()
            return
        }
        // Keep the longest correct prefix; a wrong letter stops there and shakes.
        let correct = zip(normalized, normalizedPhrase)
            .prefix { String($0).caseInsensitiveCompare(String($1)) == .orderedSame }
            .count
        if correct < normalized.count { rejectInput() }
        guard correct > oldValue.count else { return }

        typedText = String(normalizedPhrase.prefix(correct))
        guard typedText.count == normalizedPhrase.count, !hasCompleted else { return }
        hasCompleted = true
        onComplete()
    }

    private func rejectInput() {
        UINotificationFeedbackGenerator().notificationOccurred(.error)
        guard !reduceMotion else { return }

        withAnimation(.easeInOut(duration: 0.06).repeatCount(3, autoreverses: true)) {
            shake = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(.easeOut(duration: 0.08)) {
                shake = false
            }
        }
    }

    private func normalizeWhitespace(_ text: String) -> String {
        text.map { character in
            character.isWhitespace ? " " : String(character)
        }.joined()
    }
}

private extension View {
    @ViewBuilder
    func keypadShake(shake: Bool, reduceMotion: Bool) -> some View {
        if reduceMotion {
            self
        } else {
            self.offset(x: shake ? 8 : 0)
        }
    }
}

private func formatRitualDuration(_ seconds: TimeInterval) -> String {
    let totalMinutes = max(0, Int(seconds / 60))
    let hours = totalMinutes / 60
    let minutes = totalMinutes % 60
    if hours > 0 {
        return "\(hours)h \(minutes)m"
    }
    return "\(minutes)m"
}
