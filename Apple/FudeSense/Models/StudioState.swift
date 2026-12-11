import SwiftUI
import Observation

// Windows 版の Models/AppEnums.h・AppState.h にあたる画面の状態。
// 今は画面の見た目を確かめるための仮のもので、共通コア（C++）とはまだつないでいない。

enum AppScreen {
    case title
    case studio
}

// 縦向きで半紙の上に開くサブウィンドウの種類。同時に開けるのは 1 つだけ
enum SubWindowKind {
    case menu       // 左上の機能のメニュー
    case inkStone   // 右上の硯（墨池・磨り面・一画戻す・一画復元）
}

enum MenuTab: CaseIterable, Identifiable {
    case brush, paper, analysis, save, otehon
    var id: Self { self }

    var title: String {
        switch self {
        case .brush: "筆"
        case .paper: "紙"
        case .analysis: "解析"
        case .save: "保存"
        case .otehon: "手本"
        }
    }
}

enum BrushKind: CaseIterable, Identifiable {
    case small, medium, large
    var id: Self { self }

    var name: String {
        switch self {
        case .small: "小筆"
        case .medium: "中筆"
        case .large: "大筆"
        }
    }

    var detail: String {
        switch self {
        case .small: "かな・名入れ・細線"
        case .medium: "標準的な楷書・行書"
        case .large: "作品・力強い大字"
        }
    }

    // メニューのカードに描く見本の線の太さ
    var sampleWidth: CGFloat {
        switch self {
        case .small: 2
        case .medium: 4
        case .large: 7
        }
    }
}

enum GridPattern: CaseIterable, Identifiable {
    case none, cross1, div2, grid4, grid6, grid8
    var id: Self { self }

    var name: String {
        switch self {
        case .none: "なし"
        case .cross1: "1字 (十字)"
        case .div2: "2文字 (2段)"
        case .grid4: "4文字 (田)"
        case .grid6: "6文字 (2x3)"
        case .grid8: "8文字 (2x4)"
        }
    }

    var detail: String {
        switch self {
        case .none: "無地半紙"
        case .cross1: "中心ガイド"
        case .div2: "二文字熟語"
        case .grid4: "四字熟語"
        case .grid6: "六文字配列"
        case .grid8: "八文字配列"
        }
    }

    // 半紙を縦に置いたときの列数・行数（PaperModel::GetGridDivision と同じ）
    var cols: Int {
        switch self {
        case .grid4, .grid6, .grid8: 2
        default: 1
        }
    }

    var rows: Int {
        switch self {
        case .div2, .grid4: 2
        case .grid6: 3
        case .grid8: 4
        default: 1
        }
    }
}

enum GridColorTheme: CaseIterable, Identifiable {
    case red, white, inkGray
    var id: Self { self }

    var name: String {
        switch self {
        case .red: "朱赤"
        case .white: "白線"
        case .inkGray: "薄墨"
        }
    }

    var lineColor: Color {
        switch self {
        case .red: Color(rgb: 228, 90, 90)
        case .white: Color(rgb: 220, 222, 230)
        case .inkGray: Color(rgb: 160, 165, 175)
        }
    }
}

enum OtehonFont: CaseIterable, Identifiable {
    case kaisho, kyokasho, gyosho
    var id: Self { self }

    var name: String {
        switch self {
        case .kaisho: "楷書"
        case .kyokasho: "教科書体"
        case .gyosho: "行書"
        }
    }

    // 仮の書体。アプリに入れてよい書体が決まったら差し替える（REQUIREMENTS_APPLE.md 9 章）
    var fontName: String {
        switch self {
        case .kaisho: "HiraMinProN-W6"
        case .kyokasho: "HiraMinProN-W3"
        case .gyosho: "HiraMinProN-W3"
        }
    }
}

@MainActor
@Observable
final class StudioState {
    var screen: AppScreen = .title

    // 左のメニュー（横向き）
    var isMenuOpen = true
    var tab: MenuTab = .brush

    // 縦向きで開いているサブウィンドウ（nil なら何も開いていない）
    var openWindow: SubWindowKind?

    // 筆
    var brush: BrushKind = .medium
    var hardness: Double = 1.0

    // 紙
    var gridPattern: GridPattern = .grid4
    var gridColor: GridColorTheme = .red

    // 硯
    var inkAmount: Double = 1.0

    // 全消しの確認
    var showClearConfirm = false

    // お手本
    var otehonVisible = false
    var otehonFont: OtehonFont = .kaisho
    var otehonOpacity: Double = 0.35
    var otehonText = "永字八法"
    var selectedOtehonChar: String?
    var otehonPlacement: [Int: String] = [:]   // 升目の番号 → 置いた文字

    // Windows 版の FloatingMenuView.cpp と同じしきい値
    var hardnessLabel: String {
        if hardness < 0.3 { return "超極軟" }
        if hardness < 0.7 { return "柔らかめ" }
        if hardness > 1.2 { return "硬め" }
        return "標準"
    }

    var isInkLow: Bool { inkAmount < 0.25 }

    // お手本の候補（入力した文字を最大 8 文字まで）
    var otehonCandidates: [String] {
        Array(otehonText.filter { !$0.isWhitespace }.prefix(8)).map(String.init)
    }

    // サブウィンドウを開く。開いているものをもう一度押したら閉じる。
    // 別のものを開くと、前のものは閉じる（同時に開くのは 1 つだけ）
    func toggleWindow(_ kind: SubWindowKind) {
        openWindow = (openWindow == kind) ? nil : kind
    }

    func closeWindow() {
        openWindow = nil
    }

    // 升目を押したとき。選んでいる文字を置き、同じ文字ならもう一度で消す
    func toggleOtehon(at cell: Int) {
        guard let char = selectedOtehonChar else { return }
        if otehonPlacement[cell] == char {
            otehonPlacement[cell] = nil
        } else {
            otehonPlacement[cell] = char
        }
    }
}
