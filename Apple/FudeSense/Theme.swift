import SwiftUI

// Windows 版（Views/RenderUtils.cpp・InkStoneView.cpp など）と同じ配色。
extension Color {
    init(rgb r: Int, _ g: Int, _ b: Int) {
        self.init(red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255)
    }
}

enum Theme {
    // 半紙の下の毛氈・画面の地
    static let felt = Color(rgb: 24, 26, 34)
    static let paper = Color(rgb: 253, 252, 249)

    // メニュー・パネル
    static let panel = Color(rgb: 22, 24, 30)
    static let panelBorder = Color(rgb: 48, 52, 64)
    static let card = Color(rgb: 32, 35, 42)
    static let cardBorder = Color(rgb: 48, 52, 64)
    static let activeBg = Color(rgb: 42, 68, 108)
    static let activeBorder = Color(rgb: 85, 145, 235)

    // 文字
    static let text = Color(rgb: 225, 230, 240)
    static let textStrong = Color(rgb: 248, 250, 255)
    static let subText = Color(rgb: 140, 146, 160)
    static let accent = Color(rgb: 110, 180, 255)

    // 硯パネルのボタン
    static let buttonBg = Color(rgb: 30, 36, 46)
    static let buttonBorder = Color(rgb: 54, 62, 78)
    static let buttonText = Color(rgb: 215, 226, 245)
    static let disabledBg = Color(rgb: 24, 26, 32)
    static let disabledBorder = Color(rgb: 40, 44, 54)
    static let disabledText = Color(rgb: 96, 102, 116)
    static let dangerBg = Color(rgb: 42, 30, 32)
    static let dangerBorder = Color(rgb: 74, 48, 52)
    static let dangerText = Color(rgb: 230, 185, 185)
    static let lowInk = Color(rgb: 240, 75, 75)
}

// Windows 版の角の丸い箱（Box）にあたる見た目
struct PanelBox: ViewModifier {
    var background: Color = Theme.card
    var border: Color = Theme.cardBorder
    var radius: CGFloat = 8
    var lineWidth: CGFloat = 1

    func body(content: Content) -> some View {
        content
            .background(background, in: RoundedRectangle(cornerRadius: radius))
            .overlay(RoundedRectangle(cornerRadius: radius).stroke(border, lineWidth: lineWidth))
    }
}

extension View {
    func panelBox(background: Color = Theme.card, border: Color = Theme.cardBorder,
                  radius: CGFloat = 8, lineWidth: CGFloat = 1) -> some View {
        modifier(PanelBox(background: background, border: border, radius: radius, lineWidth: lineWidth))
    }
}

// 文机の背景（Windows 版と同じ desk_texture.jpg）
// 画像を画面いっぱいに広げても、配置の大きさは画面のまま（はみ出した分は切る）
struct DeskBackground: View {
    var body: some View {
        Color(rgb: 120, 80, 50)
            .overlay {
                if let image = UIImage(named: "desk_texture.jpg") {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                }
            }
            .clipped()
            .ignoresSafeArea()
    }
}

// MARK: - Model の種類の見た目
// Model（AppEnums.swift）は SwiftUI を読み込まないので、色・線の太さ・書体名はここで持たせる

extension BrushKind {
    // メニューのカードに描く見本の線の太さ
    var sampleWidth: CGFloat {
        switch self {
        case .small: 2
        case .medium: 4
        case .large: 7
        }
    }
}

extension GridColorTheme {
    var lineColor: Color {
        switch self {
        case .red: Color(rgb: 228, 90, 90)
        case .white: Color(rgb: 220, 222, 230)
        case .inkGray: Color(rgb: 160, 165, 175)
        }
    }
}

extension OtehonFont {
    // 仮の書体。アプリに入れてよい書体が決まったら差し替える（REQUIREMENTS_APPLE.md 9 章）
    var fontName: String {
        switch self {
        case .kaisho: "HiraMinProN-W6"
        case .kyokasho: "HiraMinProN-W3"
        case .gyosho: "HiraMinProN-W3"
        }
    }
}
