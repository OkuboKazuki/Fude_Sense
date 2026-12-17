import SwiftUI

// 右の硯パネル（横向き）。Windows 版の InkStoneView.cpp にあたる。
// 縦向きでは、墨残量・硯・一画戻す・一画復元は右上のボタンから開くサブウィンドウに入れ、
// 「筆跡をすべて消す」は半紙の下に置く（PortraitClearButton）。
struct InkStonePanel: View {
    @Environment(StudioState.self) private var state

    // 拡大率。1.0 が Windows 版の基準の大きさ（ScreenLayout.cpp）
    let scale: CGFloat

    // Windows 版の基準の大きさ（拡大率 1.0）
    static let baseStoneWidth: CGFloat = 210
    private static let baseButtonHeight: CGFloat = 46
    private static let baseSpacing: CGFloat = 12
    private static let baseBadgeHeight: CGFloat = 34
    // 墨残量・硯・ボタン 3 つを縦に並べた高さ
    private static let baseTotalHeight: CGFloat =
        baseBadgeHeight + 8 + baseStoneWidth * 1.34 + 3 * (baseSpacing + baseButtonHeight)
    // 大きくしすぎて半紙が小さくならないよう、拡大は最大 1.5 倍まで
    private static let maxScale: CGFloat = 1.5

    // 画面の高さに収まる拡大率。Windows 版と同じく、上下に余白を残して収まる範囲で大きくする
    static func scale(forHeight height: CGFloat) -> CGFloat {
        min(maxScale, max(1.0, (height - 48) / baseTotalHeight))
    }

    // パネルの幅（硯の左右に 20 ずつ余白）
    static func panelWidth(scale: CGFloat) -> CGFloat {
        baseStoneWidth * scale + 40
    }

    var body: some View {
        // Windows 版と同じく、墨残量・硯・一画戻す・一画復元・全消しを縦に並べ、上下の真ん中に置く。
        // 硯の高さは幅の 1.34 倍で、空きがあっても縦に伸ばさない
        let stoneWidth = Self.baseStoneWidth * scale
        let buttonHeight = Self.baseButtonHeight * scale
        let spacing = Self.baseSpacing * scale
        VStack(spacing: spacing) {
            InkBadge(height: Self.baseBadgeHeight * scale)
                .frame(width: 200 * scale)
                .padding(.bottom, 8 * scale - spacing)
            InkStone(windowsProportions: true)
                .frame(width: stoneWidth, height: stoneWidth * 1.34)
            StoneButton(label: "↩ 一画戻す", enabled: false, height: buttonHeight) {}
            StoneButton(label: "↪ 一画復元", enabled: false, height: buttonHeight) {}
            StoneButton(label: "🗑️ 筆跡をすべて消す", style: .danger, height: buttonHeight) {
                state.showClearConfirm = true
            }
        }
        .frame(width: stoneWidth)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// 縦向きの半紙の下に置く「筆跡をすべて消す」
struct PortraitClearButton: View {
    @Environment(StudioState.self) private var state

    var body: some View {
        StoneButton(label: "🗑️ 筆跡をすべて消す", style: .danger) { state.showClearConfirm = true }
            .frame(maxWidth: 420)
    }
}

// 一画戻す・一画復元。横向きは硯パネル、縦向きは硯のサブウィンドウに置く
struct UndoRedoButtons: View {
    var body: some View {
        HStack(spacing: 10) {
            StoneButton(label: "↩ 一画戻す", enabled: false) {}
            StoneButton(label: "↪ 一画復元", enabled: false) {}
        }
    }
}

// 縦向きの右上。墨残量を小さく表示し、タップすると硯がサブウィンドウで開く
struct PortraitInkButton: View {
    @Environment(StudioState.self) private var state

    var body: some View {
        let open = state.openWindow == .inkStone
        let low = state.isInkLow
        Button { state.toggleWindow(.inkStone) } label: {
            HStack(spacing: 10) {
                // 墨残量（小さなゲージと数字）
                HStack(spacing: 6) {
                    Text(low ? "⚠️" : "💧")
                        .font(.system(size: 14))
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color(rgb: 40, 44, 54))
                        Capsule()
                            .fill(low ? Theme.lowInk : Color(rgb: 110, 160, 230))
                            .frame(width: 44 * state.inkAmount)
                    }
                    .frame(width: 44, height: 6)
                    Text("\(Int((state.inkAmount * 100).rounded()))%")
                        .font(.system(size: 14, weight: .bold).monospacedDigit())
                        .foregroundStyle(low ? Color(rgb: 255, 140, 140) : Theme.text)
                }
                Rectangle().fill(Theme.panelBorder).frame(width: 1, height: 22)
                Text("硯")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(open ? .white : Theme.text)
            }
            .padding(.horizontal, 14)
            .frame(height: 44)
            .panelBox(background: open ? Theme.activeBg : Theme.panel,
                      border: open ? Theme.activeBorder : (low ? Theme.lowInk : Theme.panelBorder), radius: 22)
        }
        .accessibilityLabel("硯。墨残量 \(Int((state.inkAmount * 100).rounded()))%")
    }
}

// 縦向きでサブウィンドウとして開く硯。墨残量のバッジ（なぞって調整）、墨池・磨り面、
// 一画戻す・一画復元をまとめる
struct PortraitInkStoneWindow: View {
    @Environment(StudioState.self) private var state

    var body: some View {
        SubWindow(title: "硯", width: 320, onClose: state.closeWindow) {
            VStack(spacing: 12) {
                InkBadge()
                InkStone()
                    .frame(height: 300)
                UndoRedoButtons()
            }
        }
    }
}

// 墨残量のバッジ。左右になぞると残量を直接変えられる（Windows 版と同じ）
struct InkBadge: View {
    @Environment(StudioState.self) private var state
    var height: CGFloat = 50

    var body: some View {
        let low = state.isInkLow
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(low ? Color(rgb: 52, 22, 25) : Color(rgb: 24, 28, 36))
                Capsule()
                    .fill(low ? Color(rgb: 104, 36, 40) : Color(rgb: 38, 64, 104))
                    .frame(width: max(24, geo.size.width * state.inkAmount))
                Text("\(low ? "⚠️" : "💧") 墨残量: \(Int((state.inkAmount * 100).rounded()))%")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(low ? Color(rgb: 255, 140, 140) : Color(rgb: 225, 235, 250))
                    .frame(maxWidth: .infinity)
            }
            .overlay(Capsule().stroke(low ? Theme.lowInk : Color(rgb: 46, 54, 70), lineWidth: 1))
            .contentShape(Capsule())
            .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                state.inkAmount = min(1, max(0, value.location.x / geo.size.width))
            })
        }
        .frame(height: height)
    }
}

// 硯。上の墨池を押すと墨を補充し、下の磨り面は筆をしごく場所（今は見た目だけ）
struct InkStone: View {
    @Environment(StudioState.self) private var state
    // true なら Windows 版の比率で墨池と磨り面を分ける（横向き）。
    // 墨池は上から高さの 38% まで、磨り面は 40% から下まで（ScreenLayout.cpp の rInkPool・rInkLand）
    var windowsProportions = false

    var body: some View {
        Group {
            if windowsProportions {
                GeometryReader { geo in
                    let h = geo.size.height
                    VStack(spacing: h * 0.02) {
                        pool.frame(height: max(0, h * 0.38 - 12))
                        land.frame(height: max(0, h * 0.60 - 12))
                    }
                    .padding(12)
                }
            } else {
                VStack(spacing: 10) {
                    pool
                        .frame(maxHeight: .infinity)
                        .layoutPriority(1)
                    land
                        .frame(maxHeight: .infinity)
                }
                .padding(12)
                .frame(minHeight: 160)
            }
        }
        .background(RoundedRectangle(cornerRadius: 8).fill(Color(rgb: 26, 28, 34)))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color(rgb: 48, 52, 62), lineWidth: 1))
    }

    // 墨池。押すと墨を補充する
    private var pool: some View {
        Button {
            withAnimation(.easeOut(duration: 0.25)) {
                state.inkAmount = min(1, state.inkAmount + 0.3)
            }
        } label: {
            GeometryReader { geo in
                ZStack(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: 6).fill(Color(rgb: 10, 11, 14))
                    Rectangle()
                        .fill(Color(rgb: 4, 5, 7))
                        .frame(height: geo.size.height * state.inkAmount)
                        .overlay(alignment: .top) {
                            Rectangle().fill(Color(rgb: 80, 110, 150)).frame(height: 2)
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color(rgb: 36, 40, 50), lineWidth: 1))
            }
        }
    }

    // 磨り面。筆をしごく場所（今は見た目だけ）
    private var land: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6).fill(Color(rgb: 20, 22, 28))
            VStack(spacing: 9) {
                ForEach(0..<8, id: \.self) { _ in
                    Rectangle().fill(Color(rgb: 30, 33, 42)).frame(height: 1)
                }
            }
            .padding(.horizontal, 10)
        }
        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color(rgb: 38, 42, 52), lineWidth: 1))
        .clipped()
    }
}

struct StoneButton: View {
    enum Style { case normal, danger }

    let label: String
    var style: Style = .normal
    var enabled = true
    var height: CGFloat = 56
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(foreground)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, minHeight: height)
                .panelBox(background: background, border: border)
        }
        .disabled(!enabled)
    }

    private var background: Color {
        if !enabled { return Theme.disabledBg }
        return style == .danger ? Theme.dangerBg : Theme.buttonBg
    }

    private var border: Color {
        if !enabled { return Theme.disabledBorder }
        return style == .danger ? Theme.dangerBorder : Theme.buttonBorder
    }

    private var foreground: Color {
        if !enabled { return Theme.disabledText }
        return style == .danger ? Theme.dangerText : Theme.buttonText
    }
}
