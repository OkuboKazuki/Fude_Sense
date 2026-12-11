import SwiftUI

// 右の硯パネル。Windows 版の InkStoneView.cpp にあたる。
// 横向きでは右に縦に並べる。縦向きでは、墨残量・硯・一画戻す・一画復元は右上のボタンから開く
// サブウィンドウに移し、画面の下には「筆跡をすべて消す」だけを置く。
struct InkStonePanel: View {
    enum Arrangement { case vertical, horizontal }

    @Environment(StudioState.self) private var state
    let arrangement: Arrangement

    var body: some View {
        switch arrangement {
        case .vertical:
            VStack(spacing: 14) {
                InkBadge()
                InkStone()
                    .frame(maxHeight: .infinity)
                buttons
            }
            .padding(16)
        case .horizontal:
            clearButton
                .padding(16)
        }
    }

    @ViewBuilder
    private var buttons: some View {
        UndoRedoButtons()
        clearButton
    }

    private var clearButton: some View {
        StoneButton(label: "🗑️ 筆跡をすべて消す", style: .danger) { state.showClearConfirm = true }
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
        .frame(height: 50)
    }
}

// 硯。上の墨池を押すと墨を補充し、下の磨り面は筆をしごく場所（今は見た目だけ）
struct InkStone: View {
    @Environment(StudioState.self) private var state

    var body: some View {
        VStack(spacing: 10) {
            // 墨池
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
            .frame(maxHeight: .infinity)
            .layoutPriority(1)

            // 磨り面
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
            .frame(maxHeight: .infinity)
        }
        .padding(12)
        .panelBox(background: Color(rgb: 26, 28, 34), border: Color(rgb: 48, 52, 62))
        .frame(minHeight: 160)
    }
}

struct StoneButton: View {
    enum Style { case normal, danger }

    let label: String
    var style: Style = .normal
    var enabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(foreground)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, minHeight: 56)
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
