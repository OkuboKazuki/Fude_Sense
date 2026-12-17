import Foundation
import Observation

// 筆・紙・墨・お手本のデータ。Windows 版の Models/AppState.h にあたる。
// Model なので SwiftUI を読み込まない。画面の状態（開いているタブやウィンドウなど）は
// UIState に、操作（ボタンを押したときの処理）は AppController に置く。
// 今は画面の見た目を確かめるための仮のもので、共通コア（C++）とはまだつないでいない。
@MainActor
@Observable
final class AppState {
    // 筆
    var brush: BrushKind = .medium
    var hardness: Double = 1.0

    // 紙
    var gridPattern: GridPattern = .grid4
    var gridColor: GridColorTheme = .red

    // 墨の残量（0〜1）
    var inkAmount: Double = 1.0

    // お手本
    var otehonVisible = false
    var otehonFont: OtehonFont = .kaisho
    var otehonOpacity: Double = 0.35
    var otehonText = "永字八法"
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

    // 墨の残量を 0〜1 に収めて設定する
    func setInk(_ amount: Double) {
        inkAmount = min(1, max(0, amount))
    }

    // 升目に文字を置く。同じ文字がすでに置いてあれば消す
    func toggleOtehon(_ char: String, at cell: Int) {
        if otehonPlacement[cell] == char {
            otehonPlacement[cell] = nil
        } else {
            otehonPlacement[cell] = char
        }
    }
}
