import SwiftUI

// 左のメニュー（横向き）。Windows 版の FloatingMenuView.cpp・AnalysisView.cpp にあたる。
struct FloatingMenuView: View {
    @Environment(UIState.self) private var ui
    @Environment(AppController.self) private var controller

    var body: some View {
        if ui.isMenuOpen {
            VStack(spacing: 12) {
                MenuTabBar(showsCollapse: true)
                // 中身が収まればその高さのまま（下に黒い空きを作らない）、収まらなければスクロールにする
                ViewThatFits(in: .vertical) {
                    MenuTabContent()
                    ScrollView {
                        MenuTabContent()
                            .padding(.bottom, 8)
                    }
                    .scrollIndicators(.hidden)
                }
            }
            .padding(14)
            .frame(width: 380)
            .panelBox(background: Theme.panel, border: Theme.panelBorder, radius: 14)
        } else {
            // 閉じているときは ≡ だけ（縦向きと同じボタン）。🏠 はメニューを開いたときのタブの並びにだけ出す
            MenuIconButton(isOpen: false) { controller.openMenu() }
        }
    }
}

// 縦向きの左上。普段は小さなボタンだけを出し、タップすると機能のメニューがサブウィンドウで開く
struct PortraitMenuButton: View {
    @Environment(UIState.self) private var ui
    @Environment(AppController.self) private var controller

    var body: some View {
        MenuIconButton(isOpen: ui.openWindow == .menu) { controller.toggleWindow(.menu) }
    }
}

// 機能のメニューを開く ≡ のボタン。縦向き（左上）と横向き（メニューを閉じているとき）で共通
struct MenuIconButton: View {
    let isOpen: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(isOpen ? .white : Theme.text)
                .frame(width: 52, height: 52)
                .panelBox(background: isOpen ? Theme.activeBg : Theme.panel,
                          border: isOpen ? Theme.activeBorder : Theme.panelBorder, radius: 26)
        }
        .accessibilityLabel("機能のメニュー")
    }
}

// 縦向きでサブウィンドウとして開く機能のメニュー
struct PortraitMenuWindow: View {
    @Environment(AppController.self) private var controller
    let maxHeight: CGFloat

    var body: some View {
        // 見出しの段に 🏠 と 5 つのタブを置き、どのタブでも同じ並びにする
        SubWindow(width: 440, onClose: controller.closeWindow) {
            MenuTabBar(showsCollapse: false)
        } content: {
            // 中身が収まればその高さのまま、収まらなければ maxHeight でスクロールにする。
            // .frame(maxHeight:) は中身が短くても maxHeight まで広がり、上下に空きができるので使わない
            HeightLimit(maxHeight: maxHeight) {
                ViewThatFits(in: .vertical) {
                    MenuTabContent()
                    ScrollView {
                        MenuTabContent()
                    }
                    .scrollIndicators(.hidden)
                }
            }
        }
    }
}

// 高さの上限だけを決める枠。中身が短ければ中身の高さになる
struct HeightLimit: Layout {
    let maxHeight: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let height = min(proposal.height ?? maxHeight, maxHeight)
        return subviews.first?.sizeThatFits(ProposedViewSize(width: proposal.width, height: height)) ?? .zero
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: bounds.origin, anchor: .topLeading, proposal: ProposedViewSize(bounds.size))
    }
}

// 🏠 と 5 つのタブ（横向きでは右端に、メニューを閉じる × も出す）
struct MenuTabBar: View {
    @Environment(UIState.self) private var ui
    @Environment(AppController.self) private var controller
    let showsCollapse: Bool

    var body: some View {
        HStack(spacing: 6) {
            IconButton(label: "🏠") {
                controller.goToTitle()
            }
            ForEach(MenuTab.allCases) { tab in
                Button { controller.selectTab(tab) } label: {
                    Text(tab.title)
                        .font(.system(size: 15, weight: ui.tab == tab ? .bold : .regular))
                        .foregroundStyle(ui.tab == tab ? .white : Theme.text)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .panelBox(background: ui.tab == tab ? Theme.activeBg : Theme.card,
                                  border: ui.tab == tab ? Theme.activeBorder : Theme.cardBorder)
                }
            }
            if showsCollapse {
                CloseButton { controller.closeMenu() }
            }
        }
    }
}

// 選んでいるタブの中身
struct MenuTabContent: View {
    @Environment(UIState.self) private var ui

    var body: some View {
        switch ui.tab {
        case .brush: BrushTab()
        case .paper: PaperTab()
        case .analysis: AnalysisTab()
        case .save: SaveTab()
        case .otehon: OtehonTab()
        }
    }
}

// メニューの見出しの小さなボタン（🏠）
struct IconButton: View {
    let label: String
    var width: CGFloat = 44
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.text)
                .frame(width: width, height: 44)
                .panelBox()
        }
    }
}

struct SectionTitle: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 15, weight: .bold))
            .foregroundStyle(Theme.text)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - 筆

struct BrushTab: View {
    @Environment(AppState.self) private var app
    @Environment(AppController.self) private var controller

    var body: some View {
        @Bindable var app = app
        VStack(spacing: 10) {
            ForEach(BrushKind.allCases) { kind in
                let active = app.brush == kind
                Button { controller.selectBrush(kind) } label: {
                    HStack(spacing: 14) {
                        Capsule()
                            .fill(active ? Color(rgb: 110, 195, 255) : Color(rgb: 175, 180, 192))
                            .frame(width: 44, height: kind.sampleWidth * 1.8 + 2)
                            .frame(width: 56)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(kind.name)
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(active ? .white : Color(rgb: 238, 242, 248))
                            Text(kind.detail)
                                .font(.system(size: 13))
                                .foregroundStyle(active ? Color(rgb: 185, 218, 255) : Color(rgb: 160, 166, 178))
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 12)
                    .frame(height: 68)
                    .panelBox(background: active ? Color(rgb: 42, 64, 98) : Color(rgb: 34, 37, 46),
                              border: active ? Color(rgb: 85, 140, 220) : Color(rgb: 50, 54, 66))
                }
            }

            VStack(spacing: 8) {
                HStack {
                    Text("筆の硬さ（感度補正）")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Theme.text)
                    Spacer()
                    Text(String(format: "%.2f (%@)", app.hardness, app.hardnessLabel))
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Theme.accent)
                }
                Slider(value: $app.hardness, in: 0.1...2.0)
                HStack {
                    Text("0.1 (極軟)")
                    Spacer()
                    Text("2.0 (極硬)")
                }
                .font(.system(size: 12))
                .foregroundStyle(Theme.subText)
            }
            .padding(14)
            .panelBox()
        }
    }
}

// MARK: - 紙

struct PaperTab: View {
    @Environment(AppState.self) private var app
    @Environment(AppController.self) private var controller
    private let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    var body: some View {
        VStack(spacing: 12) {
            SectionTitle(text: "下敷き・升目ガイド")
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(GridPattern.allCases) { pattern in
                    let active = app.gridPattern == pattern
                    Button { controller.selectGridPattern(pattern) } label: {
                        VStack(spacing: 2) {
                            Text(pattern.name)
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(active ? .white : Color(rgb: 248, 250, 255))
                            Text(pattern.detail)
                                .font(.system(size: 12))
                                .foregroundStyle(active ? Color(rgb: 175, 215, 255) : Color(rgb: 190, 196, 210))
                        }
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .panelBox(background: active ? Theme.activeBg : Color(rgb: 48, 52, 64),
                                  border: active ? Theme.activeBorder : Color(rgb: 78, 86, 104))
                    }
                }
            }

            SectionTitle(text: "下敷き・罫線の配色")
                .padding(.top, 6)
            HStack(spacing: 10) {
                ForEach(GridColorTheme.allCases) { theme in
                    let active = app.gridColor == theme
                    Button { controller.selectGridColor(theme) } label: {
                        HStack(spacing: 6) {
                            Rectangle().fill(theme.lineColor).frame(width: 14, height: 3)
                            Text(theme.name)
                                .font(.system(size: 15, weight: active ? .bold : .regular))
                                .foregroundStyle(active ? .white : Theme.text)
                        }
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .panelBox(background: active ? Theme.activeBg : Theme.card,
                                  border: active ? Theme.activeBorder : Theme.cardBorder)
                    }
                }
            }
        }
    }
}

// MARK: - 解析（仮の値）

struct AnalysisTab: View {
    @Environment(AppState.self) private var app

    var body: some View {
        VStack(spacing: 12) {
            Button {} label: {
                Text("📂 運筆アーカイブを読み込んで解析 (JSON / CSV)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color(rgb: 240, 220, 170))
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .panelBox(background: Color(rgb: 44, 38, 26), border: Color(rgb: 96, 80, 44))
            }

            replayBox
            metricsBox
            compassBox
            graphBox
        }
    }

    private var replayBox: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("運筆プロセス再現（筆圧可視化＆解析）")
                Spacer()
                Text("0.00s / 0.00s (筆記待ち)")
            }
            .font(.system(size: 12))
            .foregroundStyle(Theme.subText)

            Capsule().fill(Color(rgb: 40, 44, 54)).frame(height: 10)

            HStack(spacing: 6) {
                smallButton("↺")
                smallButton("⏮")
                Text("▶ 運筆再生")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(Color(rgb: 36, 120, 200), in: RoundedRectangle(cornerRadius: 8))
                smallButton("⏭")
                ForEach(["0.5x", "1.0x", "2.0x"], id: \.self) { speed in
                    Text(speed)
                        .font(.system(size: 12))
                        .foregroundStyle(speed == "1.0x" ? .white : Theme.subText)
                        .frame(width: 40, height: 34)
                        .panelBox(background: speed == "1.0x" ? Theme.activeBg : Theme.card,
                                  border: speed == "1.0x" ? Theme.activeBorder : Theme.cardBorder, radius: 6)
                }
            }
        }
        .padding(12)
        .panelBox(background: Color(rgb: 26, 28, 34), border: Color(rgb: 96, 80, 44))
    }

    private func smallButton(_ label: String) -> some View {
        Text(label)
            .font(.system(size: 14))
            .foregroundStyle(Theme.text)
            .frame(width: 36, height: 40)
            .panelBox(radius: 6)
    }

    private var metricsBox: some View {
        HStack {
            metric("筆圧 (圧)", "0%", Color(rgb: 90, 190, 255))
            metric("高度角 (傾)", "0°", Color(rgb: 240, 200, 80))
            metric("速度 (px/s)", "0", Color(rgb: 240, 200, 80))
            metric("墨残量", "\(Int(app.inkAmount * 100))%", Theme.textStrong)
            metric("総画数", "0 画", Color(rgb: 200, 140, 255))
        }
        .padding(.vertical, 12)
        .panelBox(background: Color(rgb: 26, 28, 34))
    }

    private func metric(_ title: String, _ value: String, _ color: Color) -> some View {
        VStack(spacing: 6) {
            Text(title).font(.system(size: 11, weight: .semibold)).foregroundStyle(Theme.text)
            Text(value).font(.system(size: 20, weight: .bold)).foregroundStyle(color)
        }
        .frame(maxWidth: .infinity)
    }

    private var compassBox: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("筆姿勢・傾きレーダー（方位＆高度角）")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.text)
            HStack(spacing: 24) {
                ZStack {
                    ForEach([1.0, 0.66, 0.33], id: \.self) { s in
                        Circle().stroke(Color(rgb: 60, 66, 80), lineWidth: 1).frame(width: 110 * s, height: 110 * s)
                    }
                    Rectangle().fill(Color(rgb: 60, 66, 80)).frame(width: 1, height: 120)
                    Rectangle().fill(Color(rgb: 60, 66, 80)).frame(width: 120, height: 1)
                }
                .frame(width: 120, height: 120)
                VStack(alignment: .leading, spacing: 10) {
                    Text("方位角:  —").foregroundStyle(Theme.text)
                    Text("高度角:  —").foregroundStyle(Theme.text)
                    Text("状態:  待機中").foregroundStyle(Theme.subText)
                }
                .font(.system(size: 14))
            }
            .frame(maxWidth: .infinity)
        }
        .padding(12)
        .panelBox(background: Color(rgb: 26, 28, 34))
    }

    private var graphBox: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("運筆波形（筆圧・速度推移）")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.text)
            ZStack {
                RoundedRectangle(cornerRadius: 4).fill(Color(rgb: 12, 13, 17))
                Text("書くと、ここに筆圧と速度の波形が出ます")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.subText)
            }
            .frame(height: 120)
        }
        .padding(12)
        .panelBox(background: Color(rgb: 26, 28, 34))
    }
}

// MARK: - 保存

struct SaveTab: View {
    var body: some View {
        VStack(spacing: 12) {
            saveButton("🖼️ 作品画像を保存（写真 / 共有）")
            saveButton("📋 クリップボードにコピー")
            saveButton("💾 運筆アーカイブ保存 (JSON)")
                .padding(.top, 6)
            saveButton("📊 運筆データ出力 (CSV / 研究用)")
        }
    }

    private func saveButton(_ label: String) -> some View {
        Button {} label: {
            Text(label)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Theme.buttonText)
                .frame(maxWidth: .infinity, minHeight: 60)
                .panelBox(background: Theme.buttonBg, border: Theme.buttonBorder)
        }
    }
}

// MARK: - 手本

struct OtehonTab: View {
    @Environment(AppState.self) private var app
    @Environment(UIState.self) private var ui
    @Environment(AppController.self) private var controller

    var body: some View {
        @Bindable var app = app
        VStack(spacing: 12) {
            Button { controller.toggleOtehonVisible() } label: {
                Text(app.otehonVisible ? "✓ お手本表示" : "お手本表示")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(app.otehonVisible ? .white : Theme.text)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .panelBox(background: app.otehonVisible ? Theme.activeBg : Theme.card,
                              border: app.otehonVisible ? Theme.activeBorder : Theme.cardBorder)
            }

            HStack(alignment: .top, spacing: 12) {
                cellMap
                VStack(spacing: 8) {
                    HStack(spacing: 6) {
                        ForEach(OtehonFont.allCases) { font in
                            let active = app.otehonFont == font
                            Button { controller.selectOtehonFont(font) } label: {
                                Text(font.name)
                                    .font(.system(size: 13, weight: active ? .bold : .regular))
                                    .foregroundStyle(active ? .white : Theme.text)
                                    .frame(maxWidth: .infinity, minHeight: 40)
                                    .panelBox(background: active ? Theme.activeBg : Theme.card,
                                              border: active ? Theme.activeBorder : Theme.cardBorder, radius: 6)
                            }
                        }
                    }
                    Text("下の文字を選び、左の升目を押すと配置します（複数可）。同じ字をもう一度押すと消去")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.subText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("書きたい文字を入力（日本語入力で変換・確定）")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.subText)
                TextField("例：永字八法", text: $app.otehonText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 18))
                    .foregroundStyle(Theme.textStrong)
                    .padding(10)
                    .panelBox(background: Color(rgb: 16, 18, 22))
            }

            HStack(spacing: 6) {
                ForEach(Array(app.otehonCandidates.enumerated()), id: \.offset) { _, char in
                    let active = ui.selectedOtehonChar == char
                    Button { controller.selectOtehonChar(char) } label: {
                        Text(char)
                            .font(.custom(app.otehonFont.fontName, size: 22))
                            .foregroundStyle(active ? .white : Theme.textStrong)
                            .frame(width: 38, height: 44)
                            .panelBox(background: active ? Theme.activeBg : Theme.card,
                                      border: active ? Theme.activeBorder : Theme.cardBorder, radius: 6)
                    }
                }
                Spacer(minLength: 0)
            }

            VStack(spacing: 6) {
                HStack {
                    Text("お手本の透過度（濃淡）")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Theme.text)
                    Spacer()
                    Text("\(Int(app.otehonOpacity * 100))%")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Theme.accent)
                }
                Slider(value: $app.otehonOpacity, in: 0.05...0.9)
            }
            .padding(12)
            .panelBox()
        }
    }

    // 升目のミニマップ。今の下敷きの升目を縮小したもの
    private var cellMap: some View {
        let mapRect = fitHanshi(in: CGRect(x: 0, y: 0, width: 130, height: 150))
        let grid = GridGeometry(paper: CGRect(origin: .zero, size: mapRect.size), pattern: app.gridPattern)
        return ZStack(alignment: .topLeading) {
            Rectangle().fill(Theme.paper)
            ForEach(Array(grid.cells.enumerated()), id: \.offset) { index, cell in
                Button { controller.placeOtehon(at: index) } label: {
                    ZStack {
                        Rectangle().stroke(app.gridColor.lineColor, lineWidth: 1)
                        if let char = app.otehonPlacement[index] {
                            Text(char)
                                .font(.custom(app.otehonFont.fontName, size: min(cell.width, cell.height) * 0.6))
                                .foregroundStyle(.black)
                        } else {
                            Text("\(index + 1)")
                                .font(.system(size: 11))
                                .foregroundStyle(Color(rgb: 150, 150, 160))
                        }
                    }
                    .contentShape(Rectangle())
                }
                .frame(width: cell.width, height: cell.height)
                .offset(x: cell.minX, y: cell.minY)
            }
        }
        .frame(width: mapRect.width, height: mapRect.height)
    }
}
