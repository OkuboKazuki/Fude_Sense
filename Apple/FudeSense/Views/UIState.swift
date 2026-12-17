import Observation

// 画面の状態（どの画面か、開いているタブやウィンドウ、確認の表示など）。
// Windows 版の Views/UIState.h にあたる。筆・紙・墨などのデータは AppState に置く。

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

@MainActor
@Observable
final class UIState {
    var screen: AppScreen = .title

    // 左のメニュー（横向き）
    var isMenuOpen = true
    var tab: MenuTab = .brush

    // 縦向きで開いているサブウィンドウ（nil なら何も開いていない）
    var openWindow: SubWindowKind?

    // 全消しの確認
    var showClearConfirm = false

    // お手本の候補から選んでいる文字
    var selectedOtehonChar: String?
}
