import FamilyControls
import SwiftUI

struct SettingsView: View {
    let model: Model

    @Environment(\.dismiss) private var dismiss
    @State private var showingPicker = false

    var body: some View {
        @Bindable var shield = model.shield

        NavigationStack {
            List {
                Section {
                    AllowedList(selection: shield.allowed)

                    Button("Choose allowed apps") {
                        showingPicker = true
                    }
                    .disabled(model.focus.isFocused || !shield.authorized)

                    if !shield.authorized {
                        Button("Allow Screen Time") {
                            Task { await shield.authorize() }
                        }
                    }
                } header: {
                    Text("Allowed during focus")
                } footer: {
                    VStack(alignment: .leading, spacing: 4) {
                        if !shield.authorized {
                            Text("Screen Time access is off, so nothing is blocked yet.")
                            if let reason = shield.authorizationError {
                                Text("iOS said: \(reason)")
                            }
                        } else if model.focus.isFocused {
                            Text("Everything else is blocked during focus. You can change this when your phone is free.")
                        } else {
                            Text("Everything else is blocked during focus.")
                        }
                    }
                }

                Section {
                    Toggle("Dish glow", isOn: Binding(
                        get: { model.focus.glowEnabled },
                        set: { model.setGlow($0) }
                    ))
                } header: {
                    Text("Glow")
                } footer: {
                    Text("The glow turns on while you are focused.")
                }

                Section {
                    LabeledContent("Unlock phrase") {
                        Text(unlockPhrase)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Emergency unlocks") {
                        Text("\(model.focus.emergencyUnlocksLeft) of \(Focus.emergencyAllowance) left")
                            .monospacedDigit()
                    }
                } header: {
                    Text("Unlock")
                } footer: {
                    Text("Each emergency unlock comes back 30 days after it was used.")
                }

                Section("Dish") {
                    LabeledContent("Bluetooth", value: model.link.connected ? "connected" : "searching")
                    LabeledContent("Phone", value: model.link.docked.map { $0 ? "on the dish" : "lifted" } ?? "unknown")
                }

                Section {
                    NavigationLink {
                        DiagnosticsView(log: model.log)
                    } label: {
                        Label("Diagnostics", systemImage: "waveform.path.ecg")
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                    .accessibilityIdentifier("settings.done")
                }
            }
            .familyActivityPicker(isPresented: $showingPicker, selection: $shield.allowed)
        }
        .preferredColorScheme(.dark)
        .accessibilityIdentifier("settings.view")
    }
}
