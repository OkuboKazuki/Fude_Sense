// xcode: set sdk=iOS

import SwiftUI

// 仮の最初の画面。iPad 版の画面はここから作っていく。
struct ContentView: View {
    var body: some View {
        VStack(spacing: 16) {
            Text("Fude Sense")
                .font(.system(size: 48, weight: .bold, design: .serif))
            Text("iPad 版（準備中）")
                .font(.title3)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.97, green: 0.95, blue: 0.90))
    }
}

#Preview {
    ContentView()
}
