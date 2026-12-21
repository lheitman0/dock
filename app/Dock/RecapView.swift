import Foundation
import SwiftUI
import UIKit

struct RecapView: View {
    let model: Model

    @Environment(\.dismiss) private var dismiss

    private var totals: [(day: Date, seconds: TimeInterval)] {
        model.focus.dailyTotals(weekOf: .now)
    }

    private var total: TimeInterval {
        totals.reduce(0) { $0 + $1.seconds }
    }

    private var shareImage: Image {
        let renderer = ImageRenderer(content: RecapCard(totals: totals, streak: model.focus.streakDays(), total: total))
        renderer.scale = 3
        if let image = renderer.uiImage {
            return Image(uiImage: image)
        }
        return Image(systemName: "chart.bar.fill")
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    RecapCard(totals: totals, streak: model.focus.streakDays(), total: total)

                    ShareLink(item: shareImage, preview: SharePreview("This week", image: shareImage)) {
                        Label("Share this week", systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity)
                    }
                    .accessibilityIdentifier("recap.share")
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.accent)
                    .foregroundStyle(.black)

                    recentSessions
                }
                .padding(20)
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("This week")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                    .accessibilityIdentifier("recap.done")
                }
            }
        }
        .preferredColorScheme(.dark)
        .accessibilityIdentifier("recap.view")
    }

    @ViewBuilder
    private var recentSessions: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent sessions")
                .font(.headline)

            if model.focus.history.isEmpty {
                Text("Your first session will show up here.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 18)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(model.focus.history.prefix(12))) { record in
                        SessionRow(record: record)
                        if record.id != model.focus.history.prefix(12).last?.id {
                            Divider().overlay(Color.white.opacity(0.08))
                        }
                    }
                }
                .padding(.horizontal, 14)
                .background(Color.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
    }
}

private struct SessionRow: View {
    let record: FocusRecord

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(record.start, format: .dateTime.month(.abbreviated).day().year())
                    .font(.subheadline.weight(.medium))
                Spacer(minLength: 8)
                Text(formattedDuration)
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
            }

            HStack(spacing: 5) {
                Text(record.start, format: .dateTime.hour().minute())
                Text("–")
                Text((record.end ?? .now), format: .dateTime.hour().minute())
                if record.endedBy == .emergency {
                    Text("emergency")
                        .font(.caption2.weight(.medium))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Theme.accent.opacity(0.16), in: Capsule())
                        .foregroundStyle(Theme.accent)
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 11)
    }

    private var formattedDuration: String {
        let seconds = (record.end ?? .now).timeIntervalSince(record.start)
        let minutes = max(0, Int(seconds / 60))
        let hours = minutes / 60
        let remainder = minutes % 60
        if hours > 0, remainder > 0 { return "\(hours)h \(remainder)m" }
        if hours > 0 { return "\(hours)h" }
        return "\(remainder)m"
    }
}

private struct RecapCard: View {
    let totals: [(day: Date, seconds: TimeInterval)]
    let streak: Int
    let total: TimeInterval

    private var bestDay: (day: Date, seconds: TimeInterval)? {
        totals.max { $0.seconds < $1.seconds }
    }

    private var maximum: TimeInterval {
        max(1, totals.map { $0.seconds }.max() ?? 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            Text("This week")
                .font(.headline)
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 5) {
                Text(formattedDuration(total))
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.white)
                Text("of your phone on the dish")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            HStack(alignment: .bottom, spacing: 8) {
                ForEach(totals, id: \.day) { item in
                    VStack(spacing: 8) {
                        GeometryReader { proxy in
                            VStack {
                                Spacer(minLength: 0)
                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .fill(Calendar.current.isDateInToday(item.day) ? Theme.accent : Theme.accent.opacity(0.35))
                                    .frame(height: max(8, proxy.size.height * item.seconds / maximum))
                            }
                        }
                        .frame(height: 92)

                        Text(item.day.formatted(.dateTime.weekday(.narrow)))
                            .font(.caption.weight(.medium))
                            .foregroundStyle(Calendar.current.isDateInToday(item.day) ? Theme.accent : .secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }

            HStack(alignment: .firstTextBaseline) {
                Text("\(streak)-day streak")
                    .font(.title3.weight(.semibold))
                Spacer()
                if let bestDay, bestDay.seconds > 0 {
                    Text("Best day: \(bestDay.day.formatted(.dateTime.weekday(.wide))) · \(formattedDuration(bestDay.seconds))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.trailing)
                } else {
                    Text("Best day: —")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.accent.opacity(0.09), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(Theme.accent.opacity(0.12), lineWidth: 1)
        }
    }

    private func formattedDuration(_ seconds: TimeInterval) -> String {
        let minutes = max(0, Int(seconds / 60))
        let hours = minutes / 60
        let remainder = minutes % 60
        if hours > 0, remainder > 0 { return "\(hours)h \(remainder)m" }
        if hours > 0 { return "\(hours)h" }
        return "\(remainder)m"
    }
}
