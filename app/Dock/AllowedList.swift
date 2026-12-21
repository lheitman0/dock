import FamilyControls
import SwiftUI

struct AllowedList: View {
    let selection: FamilyActivitySelection

    var body: some View {
        if selection.applicationTokens.isEmpty, selection.webDomainTokens.isEmpty {
            Text("Only Phone works during focus")
                .foregroundStyle(.secondary)
        }

        ForEach(Array(selection.applicationTokens), id: \.self) { token in
            Label(token)
        }

        ForEach(Array(selection.webDomainTokens), id: \.self) { token in
            Label(token)
        }
    }
}
