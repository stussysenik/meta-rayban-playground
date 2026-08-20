#if DEBUG

import SwiftUI

struct DebugMenuView: View {
    var debugMenuViewModel: DebugMenuViewModel

    var body: some View {
        HStack {
            Spacer()
            VStack {
                Spacer()
                Button {
                    debugMenuViewModel.showDebugMenu = true
                } label: {
                    Image(systemName: "ladybug.fill")
                        .foregroundStyle(.white)
                        .padding()
                        .background(.secondary)
                        .clipShape(Circle())
                        .shadow(radius: 4)
                }
                .accessibilityIdentifier("debug_menu_button")
                Spacer()
            }
            .padding(.trailing)
        }
    }
}

#endif
