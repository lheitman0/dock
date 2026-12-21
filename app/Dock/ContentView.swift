import SwiftUI

struct ContentView: View {
    let model: Model

    var body: some View {
        Group {
            if model.onboarded {
                HomeView(model: model)
            } else {
                WelcomeView(model: model)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background.ignoresSafeArea())
        .tint(Theme.accent)
        .preferredColorScheme(.dark)
    }
}
