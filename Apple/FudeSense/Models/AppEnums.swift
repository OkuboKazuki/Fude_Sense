import Foundation

// 筆・紙・お手本の種類。Windows 版の Models/AppEnums.h にあたる。
// Model なので SwiftUI を読み込まない。色・線の太さ・書体名など見た目に関わる値は、
// View 側（Theme.swift）で拡張して持たせる。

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
}
