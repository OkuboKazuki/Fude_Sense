import SwiftUI

// 半紙の上に重ねて開くサブウィンドウ（縦向きで使う）。
// 左上の機能のメニューと、右上の硯（墨池・磨り面・一画戻す・一画復元）が、この枠で開く。
// 半紙を隠しすぎないよう、同時に開けるのは 1 つだけ（StudioState.openWindow）。

// サブウィンドウの枠。見出し・閉じるボタン・中身を並べる
struct SubWindow<Content: View>: View {
    let title: String
    var width: CGFloat = 380
    let onClose: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text(title)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Theme.textStrong)
                Spacer()
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Theme.text)
                        .frame(width: 36, height: 36)
                        .panelBox(radius: 18)
                }
                .accessibilityLabel("閉じる")
            }
            content
        }
        .padding(14)
        .frame(width: width)
        .panelBox(background: Theme.panel, border: Theme.panelBorder, radius: 14)
        .shadow(color: .black.opacity(0.35), radius: 16, y: 6)
    }
}

// サブウィンドウを開いている間、半紙の上に重ねる層。
// ウィンドウの外側をタップすると閉じる。
struct SubWindowLayer<Window: View>: View {
    let isOpen: Bool
    let alignment: Alignment
    let onDismiss: () -> Void
    @ViewBuilder let window: Window

    var body: some View {
        if isOpen {
            ZStack(alignment: alignment) {
                // 外側のタップを受ける薄い幕。半紙が見えるよう、ごく薄くする
                Color.black.opacity(0.12)
                    .contentShape(Rectangle())
                    .onTapGesture(perform: onDismiss)
                window
                    .padding(16)
            }
            .transition(.opacity)
        }
    }
}

#Preview("サブウィンドウ") {
    ZStack {
        Theme.paper
        SubWindowLayer(isOpen: true, alignment: .topLeading, onDismiss: {}) {
            SubWindow(title: "見本", onClose: {}) {
                Text("ここに中身が入ります")
                    .foregroundStyle(Theme.text)
                    .frame(maxWidth: .infinity, minHeight: 120)
                    .panelBox()
            }
        }
    }
}
