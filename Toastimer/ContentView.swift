import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            ModeSelectionView()
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
