import SwiftUI

// 右の硯パネル。Windows 版の InkStoneView.cpp にあたる。
// 横向きでは右に縦に並べ、縦向きでは画面の下に横に並べる。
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
            HStack(spacing: 14) {
                VStack(spacing: 10) {
                    InkBadge()
                    InkStone()
                }
                .frame(width: 300)
                VStack(spacing: 10) {
                    buttons
                }
            }
            .padding(16)
        }
    }

    @ViewBuilder
    private var buttons: some View {
        HStack(spacing: 10) {
            StoneButton(label: "↩ 一画戻す", enabled: false) {}
            StoneButton(label: "↪ 一画復元", enabled: false) {}
        }
        StoneButton(label: "🗑️ 筆跡をすべて消す", style: .danger) { state.showClearConfirm = true }
        StoneButton(label: "🖼️ 紙を大きくする") { state.isPaperOnly = true }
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
