import Observation

// 画面の操作を受けて、AppState（データ）と UIState（画面の状態）を変える。
// Windows 版の Controllers/AppController.cpp にあたる。
//
// View はボタンなどが押されたら、ここの関数を呼ぶ。値を直接書き換えない。
// ただしスライダーや文字の入力欄のように、値をそのまま結び付けるだけのもの
// （筆の硬さ、お手本の透過度、お手本の文字）は、View から AppState にバインドしてよい。
// SwiftUI は状態が変わると画面を自動で描き直すので、描き直しの指示は出さない。
@MainActor
@Observable
final class AppController {
    @ObservationIgnored let app: AppState
    @ObservationIgnored let ui: UIState

    init(app: AppState, ui: UIState) {
        self.app = app
        self.ui = ui
    }

    // MARK: - 画面の切り替え

    func enterStudio() {
        ui.screen = .studio
    }

    // 🏠。開いているウィンドウを閉じてからタイトル画面へ戻る
    func goToTitle() {
        closeWindow()
        ui.screen = .title
    }

    // MARK: - 機能のメニュー

    // 横向きの左のメニューを開く・閉じる
    func openMenu() {
        ui.isMenuOpen = true
    }

    func closeMenu() {
        ui.isMenuOpen = false
    }

    func selectTab(_ tab: MenuTab) {
        ui.tab = tab
    }

    // MARK: - 縦向きのサブウィンドウ

    // 開いているものをもう一度押したら閉じる。
    // 別のものを開くと、前のものは閉じる（同時に開くのは 1 つだけ）
    func toggleWindow(_ kind: SubWindowKind) {
        ui.openWindow = (ui.openWindow == kind) ? nil : kind
    }

    func closeWindow() {
        ui.openWindow = nil
    }

    // MARK: - 筆・紙

    func selectBrush(_ brush: BrushKind) {
        app.brush = brush
    }

    func selectGridPattern(_ pattern: GridPattern) {
        app.gridPattern = pattern
    }

    func selectGridColor(_ color: GridColorTheme) {
        app.gridColor = color
    }

    // MARK: - 硯

    // 墨池を押したとき。今は一定量を補う（Pencil の筆圧に応じた量は Pencil の入力を作ってから）
    func refillInk() {
        app.setInk(app.inkAmount + 0.3)
    }

    // 墨残量のバッジをなぞったとき
    func setInkAmount(_ amount: Double) {
        app.setInk(amount)
    }

    // 「筆跡をすべて消す」。消す前に確認を出す
    func requestClearAll() {
        ui.showClearConfirm = true
    }

    // MARK: - お手本

    func toggleOtehonVisible() {
        app.otehonVisible.toggle()
    }

    func selectOtehonFont(_ font: OtehonFont) {
        app.otehonFont = font
    }

    func selectOtehonChar(_ char: String) {
        ui.selectedOtehonChar = char
    }

    // 升目を押したとき。選んでいる文字を置き、同じ文字ならもう一度で消す
    func placeOtehon(at cell: Int) {
        guard let char = ui.selectedOtehonChar else { return }
        app.toggleOtehon(char, at: cell)
    }
}
