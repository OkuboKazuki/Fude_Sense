import SwiftUI

// 書く画面全体。Windows 版の MainView.cpp・ScreenLayout.cpp にあたる。
//
// iPad での配置（Windows 版からの変更点）
// - 横向き: 左にメニュー、中央に半紙、右に硯パネル。Windows 版はメニューが半紙に重なる
//   浮いたパネルだが、iPad は画面が小さいので、メニューを開くと半紙が右へずれる。
// - 縦向き: 半紙を画面いっぱいに広げ、その下に「筆跡をすべて消す」。左上の「機能」ボタンと、右上の墨残量と
//   「硯」のボタンをタップすると、それぞれ半紙の上にサブウィンドウとして開く（同時に開くのは 1 つだけ）。
//   一画戻す・一画復元は硯のサブウィンドウに入れる。
struct StudioView: View {
    @Environment(UIState.self) private var ui
    @Environment(AppController.self) private var controller

    var body: some View {
        @Bindable var ui = ui
        GeometryReader { geo in
            let landscape = geo.size.width >= geo.size.height
            ZStack {
                DeskBackground()

                if landscape {
                    HStack(alignment: .top, spacing: 0) {
                        FloatingMenuView()
                            .padding([.leading, .top, .bottom], 16)
                        PaperView()
                        // 硯は画面の高さに合わせて大きくし、パネルの幅もそれに合わせる
                        let stoneScale = InkStonePanel.scale(forHeight: geo.size.height)
                        InkStonePanel(scale: stoneScale)
                            .frame(width: InkStonePanel.panelWidth(scale: stoneScale))
                            .background(Color.black.opacity(0.18))
                    }
                } else {
                    // 上にボタンの帯、その下に半紙を画面いっぱいに広げ、さらに下に「筆跡をすべて消す」を置く。
                    // 半紙は上下のボタンと重ならないようにする（書いた字がボタンで隠れないため）
                    VStack(spacing: 0) {
                        HStack {
                            PortraitMenuButton()
                            Spacer()
                            PortraitInkButton()
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 12)
                        PaperView(feltPadding: 12)
                        PortraitClearButton()
                            .padding(.horizontal, 16)
                            .padding(.bottom, 14)
                    }

                    // サブウィンドウは「筆跡をすべて消す」も含めた画面全体の上に重ねる
                    SubWindowLayer(isOpen: ui.openWindow == .menu,
                                   alignment: .topLeading,
                                   onDismiss: controller.closeWindow) {
                        PortraitMenuWindow(maxHeight: geo.size.height * 0.62)
                            .padding(.top, 60)
                    }
                    SubWindowLayer(isOpen: ui.openWindow == .inkStone,
                                   alignment: .topTrailing,
                                   onDismiss: controller.closeWindow) {
                        // 硯は横向きと同じ大きさにする（横向きのときの画面の高さ = 短い辺で決める）
                        PortraitInkStoneWindow(
                            scale: InkStonePanel.scale(forHeight: min(geo.size.width, geo.size.height)))
                            .padding(.top, 60)
                    }
                }
            }
        }
        .alert("筆跡をすべて消しますか？", isPresented: $ui.showClearConfirm) {
            Button("キャンセル", role: .cancel) {}
            Button("消す", role: .destructive) {}
        } message: {
            Text("この操作は一画戻すで元に戻せます。")
        }
    }
}
