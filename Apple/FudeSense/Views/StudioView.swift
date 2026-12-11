import SwiftUI

// 書く画面全体。Windows 版の MainView.cpp・ScreenLayout.cpp にあたる。
//
// iPad での配置（Windows 版からの変更点）
// - 横向き: 左にメニュー、中央に半紙、右に硯パネル。Windows 版はメニューが半紙に重なる
//   浮いたパネルだが、iPad は画面が小さいので、メニューを開くと半紙が右へずれる。
// - 縦向き: 中央に半紙、下に硯パネル。メニューは半紙の上に重ねて出す。
struct StudioView: View {
    @Environment(StudioState.self) private var state

    var body: some View {
        @Bindable var state = state
        GeometryReader { geo in
            let landscape = geo.size.width >= geo.size.height
            ZStack {
                DeskBackground()

                if state.isPaperOnly {
                    PaperOnlyView()
                } else if landscape {
                    HStack(alignment: .top, spacing: 0) {
                        FloatingMenuView()
                            .padding([.leading, .top, .bottom], 16)
                        PaperView()
                        InkStonePanel(arrangement: .vertical)
                            .frame(width: 250)
                            .background(Color.black.opacity(0.18))
                    }
                } else {
                    VStack(spacing: 0) {
                        ZStack(alignment: .topLeading) {
                            PaperView()
                            FloatingMenuView(fillsHeight: false)
                                .padding(16)
                        }
                        InkStonePanel(arrangement: .horizontal)
                            .frame(height: 240)
                            .background(Color.black.opacity(0.18))
                    }
                }
            }
        }
        .alert("筆跡をすべて消しますか？", isPresented: $state.showClearConfirm) {
            Button("キャンセル", role: .cancel) {}
            Button("消す", role: .destructive) {}
        } message: {
            Text("この操作は一画戻すで元に戻せます。")
        }
    }
}

// 紙を大きくする表示。メニューと硯パネルを隠し、半紙を画面いっぱいに出す。
// Windows 版は半紙を横に倒すが、iPad は端末ごと回せるので、半紙は立てたまま広げる。
struct PaperOnlyView: View {
    @Environment(StudioState.self) private var state

    var body: some View {
        HStack(spacing: 0) {
            PaperView(feltPadding: 8)
            VStack(spacing: 12) {
                StoneButton(label: "通常表示に戻る") { state.isPaperOnly = false }
                Spacer()
                StoneButton(label: "墨を補充（残り \(Int(state.inkAmount * 100))%）") {
                    state.inkAmount = min(1, state.inkAmount + 0.3)
                }
                StoneButton(label: "筆跡を消す", style: .danger) { state.showClearConfirm = true }
            }
            .padding(12)
            .frame(width: 180)
            .background(Theme.felt)
        }
    }
}
