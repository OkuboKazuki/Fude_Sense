import SwiftUI

// 半紙の升目の位置。Windows 版の ScreenLayout.cpp（LayoutGridGeometry）と同じ計算。
struct GridGeometry {
    let border: CGRect
    let cols: Int
    let rows: Int
    let cells: [CGRect]   // 書く順（右の列から左の列へ、上から下へ）

    init(paper: CGRect, pattern: GridPattern) {
        // 余白は半紙の短辺から決める
        let margin = max(6, min(paper.width, paper.height) / 48)
        let border = pattern == .none ? paper : paper.insetBy(dx: margin, dy: margin)
        self.border = border
        cols = pattern.cols
        rows = pattern.rows

        var cells: [CGRect] = []
        let cellW = border.width / CGFloat(cols)
        let cellH = border.height / CGFloat(rows)
        for i in 0..<cols {
            let col = cols - 1 - i   // 縦書きは右列から左列へ
            for row in 0..<rows {
                cells.append(CGRect(x: border.minX + cellW * CGFloat(col),
                                    y: border.minY + cellH * CGFloat(row),
                                    width: cellW, height: cellH))
            }
        }
        self.cells = cells
    }
}

// 半紙の縦横比（242 × 333 mm）を保って、rect の中央に置く
func fitHanshi(in rect: CGRect) -> CGRect {
    let ratio: CGFloat = 242.0 / 333.0
    var w = rect.width
    var h = w / ratio
    if h > rect.height {
        h = rect.height
        w = h * ratio
    }
    return CGRect(x: rect.midX - w / 2, y: rect.midY - h / 2, width: w, height: h)
}

// 毛氈と半紙、下敷きの罫線、お手本を描く。墨はまだ描かない。
struct PaperView: View {
    @Environment(StudioState.self) private var state
    var feltPadding: CGFloat = 18

    var body: some View {
        // Canvas の中では状態を直接読まず、値を取り出してから渡す
        let pattern = state.gridPattern
        let lineColor = state.gridColor.lineColor
        let otehonVisible = state.otehonVisible
        let placement = state.otehonPlacement
        let fontName = state.otehonFont.fontName
        let opacity = state.otehonOpacity
        let pad = feltPadding

        Canvas { ctx, size in
            let area = CGRect(origin: .zero, size: size).insetBy(dx: pad + 12, dy: pad + 12)
            let paper = fitHanshi(in: area)
            let felt = paper.insetBy(dx: -pad, dy: -pad)

            ctx.fill(Path(felt), with: .color(Theme.felt))
            ctx.fill(Path(paper), with: .color(Theme.paper))

            let grid = GridGeometry(paper: paper, pattern: pattern)
            if pattern != .none {
                drawGrid(&ctx, grid: grid, pattern: pattern, color: lineColor)
            }
            if otehonVisible {
                for (index, char) in placement where index < grid.cells.count {
                    let cell = grid.cells[index]
                    let text = Text(char)
                        .font(.custom(fontName, size: min(cell.width, cell.height) * 0.78))
                        .foregroundStyle(Color.black.opacity(opacity))
                    ctx.draw(text, at: CGPoint(x: cell.midX, y: cell.midY))
                }
            }
        }
    }

    // Windows 版の CanvasView::DrawGrid と同じ罫線
    private func drawGrid(_ ctx: inout GraphicsContext, grid: GridGeometry, pattern: GridPattern, color: Color) {
        let b = grid.border
        let solid = StrokeStyle(lineWidth: 1)
        ctx.stroke(Path(b), with: .color(color), style: solid)

        var inner = Path()
        for c in 1..<max(grid.cols, 1) where grid.cols > 1 {
            let x = b.minX + b.width * CGFloat(c) / CGFloat(grid.cols)
            inner.move(to: CGPoint(x: x, y: b.minY))
            inner.addLine(to: CGPoint(x: x, y: b.maxY))
        }
        for r in 1..<max(grid.rows, 1) where grid.rows > 1 {
            let y = b.minY + b.height * CGFloat(r) / CGFloat(grid.rows)
            inner.move(to: CGPoint(x: b.minX, y: y))
            inner.addLine(to: CGPoint(x: b.maxX, y: y))
        }
        ctx.stroke(inner, with: .color(color), style: solid)

        switch pattern {
        case .cross1:
            // 1字用。マス中央の十字と、四分割の位置の目印
            var p = Path()
            p.move(to: CGPoint(x: b.midX, y: b.minY)); p.addLine(to: CGPoint(x: b.midX, y: b.maxY))
            p.move(to: CGPoint(x: b.minX, y: b.midY)); p.addLine(to: CGPoint(x: b.maxX, y: b.midY))
            for (fx, fy) in [(0.25, 0.25), (0.75, 0.25), (0.75, 0.75), (0.25, 0.75)] {
                addCross(&p, at: CGPoint(x: b.minX + b.width * fx, y: b.minY + b.height * fy), size: 8)
            }
            ctx.stroke(p, with: .color(color), style: solid)
        case .div2:
            // 字の中心を示す点線
            var p = Path()
            p.move(to: CGPoint(x: b.midX, y: b.minY)); p.addLine(to: CGPoint(x: b.midX, y: b.maxY))
            ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: 1, dash: [2, 3]))
        case .grid4:
            // 各マスの中心の目印
            var p = Path()
            for cell in grid.cells {
                addCross(&p, at: CGPoint(x: cell.midX, y: cell.midY), size: 10)
            }
            ctx.stroke(p, with: .color(color), style: solid)
        default:
            break
        }
    }

    private func addCross(_ p: inout Path, at c: CGPoint, size: CGFloat) {
        p.move(to: CGPoint(x: c.x - size, y: c.y)); p.addLine(to: CGPoint(x: c.x + size, y: c.y))
        p.move(to: CGPoint(x: c.x, y: c.y - size)); p.addLine(to: CGPoint(x: c.x, y: c.y + size))
    }
}
