import SwiftUI

// タイトル画面。Windows 版の TitleView.cpp にあたる。押すと書く画面へ進む。
struct TitleView: View {
    @Environment(AppController.self) private var controller
    @State private var breathe = false

    var body: some View {
        ZStack {
            // Windows 版と同じ白い地
            Color.white.ignoresSafeArea()

            VStack(spacing: 36) {
                if let logo = UIImage(named: "title_logo.png") {
                    Image(uiImage: logo)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 560)
                } else {
                    Text("Fude Sense")
                        .font(.system(size: 64, weight: .bold, design: .serif))
                        .foregroundStyle(Theme.felt)
                }
                Text("— タップして硯へ向かう —")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(Color(rgb: 90, 94, 104))
                    .opacity(breathe ? 1.0 : 0.35)
            }
            .padding(40)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.35)) { controller.enterStudio() }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                breathe = true
            }
        }
    }
}
