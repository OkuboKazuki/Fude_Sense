# iPad 版の技術的な説明

iPad 版（`Apple/`、ブランチ `ipad-version`）で行った変更が、技術的にどういう仕組みでできているかをまとめる。何を変えたかの一覧と履歴は `CHANGES.md`、作る順番と方針は `REQUIREMENTS_APPLE.md`（13.2）、ビルドと署名の手順は `README.md` を参照。

- 対象: 画面の骨組み（13.2 の A-4）まで。墨の描画・Pencil の入力・共通コア（C++）はまだつないでいない。
- 環境: Xcode 27.2、iPadOS 27.2 のシミュレーター。

---

## 1. プロジェクトの構成

### 1.1 設定

| 項目 | 値 | 理由 |
|---|---|---|
| 言語 | Swift 6.0（`SWIFT_VERSION = 6.0`） | 並行処理の安全性をコンパイラが検査する。画面の状態は `@MainActor` に置く |
| C++ | C++17（`CLANG_CXX_LANGUAGE_STANDARD = c++17`） | 共通コア（Windows 版から切り出す C++）を後でつなぐため（`REQUIREMENTS_APPLE.md` 7.5） |
| 対象の機種 | iPad のみ（`TARGETED_DEVICE_FAMILY = 2`） | Mac 版は後で別に作る |
| 最低の OS | iPadOS 18.0（仮） | 低い機種への対応（10.1）が決まったら見直す |
| 全画面 | `UIRequiresFullScreen = YES` | Split View・Slide Over で半紙が細くならないようにする |

### 1.2 Xcode のプロジェクトファイル

- `FudeSense.xcodeproj/project.pbxproj` は手で書いている（ID は `F5000000…` で始まる）。
- `objectVersion = 77` の **フォルダ同期（`PBXFileSystemSynchronizedRootGroup`）** を使う。`FudeSense/` フォルダの中にファイルを置くだけでビルドに入るので、ファイルを足すたびにプロジェクトファイルを書き換えなくてよい。複数人で作業しても、プロジェクトファイルの衝突が起きにくい。

### 1.3 署名の設定を各自に分ける

- 署名の Team ID と Bundle Identifier の末尾は、メンバーごとに違う。これをプロジェクトファイルに入れると、人が変わるたびに差分が出る。
- そこで `Config/Base.xcconfig` を全員で共有し、最後に `#include? "Signing.local.xcconfig"` で各自のファイルを読む。`#include?` の `?` は「ファイルがなくてもエラーにしない」という意味。
- `Signing.local.xcconfig` は `.gitignore` に入れてあるのでコミットされない。見本は `Signing.local.xcconfig.example`。
- Xcode の画面で Team を選ぶと、プロジェクトファイルに `DEVELOPMENT_TEAM` が書き込まれてしまうので、画面では選ばない（`README.md`）。

### 1.4 ファイルの並び

```text
Apple/FudeSense/
├── FudeSenseApp.swift        # 入口。Model・画面の状態・Controller を作り、開発用の起動オプションを読む
├── ContentView.swift         # タイトル画面と書く画面の切り替え
├── Theme.swift               # 色（Windows 版と同じ RGB）、パネルの枠、文机の背景、Model の種類の見た目
├── Models/                   # [Model] SwiftUI を読み込まないデータ
│   ├── AppEnums.swift        # 筆・下敷き・罫線の配色・書体の種類（Windows 版の AppEnums.h）
│   └── AppState.swift        # 筆・紙・墨・お手本のデータ（Windows 版の AppState.h）
├── Controllers/
│   └── AppController.swift   # [Controller] 画面の操作（Windows 版の AppController.cpp）
├── Views/
│   ├── UIState.swift         # [View] 画面の状態（Windows 版の UIState.h）
│   ├── TitleView.swift       # タイトル画面
│   ├── StudioView.swift      # 書く画面の配置（縦向き・横向き）
│   ├── PaperView.swift       # 半紙・下敷き・お手本（Canvas で描く）
│   ├── FloatingMenuView.swift# 機能のメニュー（タブと中身）
│   ├── InkStonePanel.swift   # 硯・墨残量・一画戻す・全消し
│   └── SubWindow.swift       # 半紙の上に開くサブウィンドウの部品
└── Resources/                # desk_texture.jpg・title_logo.png（Windows 版と同じ画像）
```

---

## 2. 状態の持ち方（MVC）

### 2.1 3 つに分ける

Windows 版と同じ MVC にしている。

| 型 | 層 | 持つもの | Windows 版 |
|---|---|---|---|
| `AppState` | Model | 筆・紙・墨・お手本のデータと、そのデータだけで決まる計算 | `Models/AppState.h` |
| `UIState` | View | どの画面か、開いているタブ・ウィンドウ、確認の表示、選んでいるお手本の候補 | `Views/UIState.h` |
| `AppController` | Controller | View からの操作を受けて、`AppState` と `UIState` を変える関数 | `Controllers/AppController.cpp` |

```swift
@MainActor
@Observable
final class AppState { … }
```

- 3 つとも `@Observable` を付ける。ビューが **実際に読んだ項目だけ** を SwiftUI が追いかけ、その項目が変わったビューだけを描き直す。Controller が「描き直して」と指示する必要はない。
- `@MainActor` は「画面の処理をするメインスレッドだけで触る」という印。Swift 6 では、これがないと別スレッドから触るコードがコンパイルエラーになる。
- **Model は SwiftUI を読み込まない**（`import Foundation`・`Observation` だけ）。共通コア（C++）や Mac 版に入れ替えやすくするため。線の色（`GridColorTheme.lineColor`）・書体名（`OtehonFont.fontName`）・見本の線の太さ（`BrushKind.sampleWidth`）のような見た目の値は、`Theme.swift` で Model の型を `extension` して持たせる。
- `AppController` は `AppState` と `UIState` を参照するだけで、自分では表示に関わる値を持たない。`@Observable` を付けているのは `.environment(...)` で渡すためで、参照には `@ObservationIgnored` を付けて追跡の対象から外している。

### 2.2 全体への渡し方

```swift
init() {
    let app = AppState()
    let ui = UIState()
    _app = State(initialValue: app)
    _ui = State(initialValue: ui)
    _controller = State(initialValue: AppController(app: app, ui: ui))
}
```

- `FudeSenseApp` で 3 つを 1 つずつ作り、`.environment(app)`・`.environment(ui)`・`.environment(controller)` で全部のビューに渡す。Controller は同じ `AppState`・`UIState` を参照する必要があるので、`init` の中で作って渡す。
- 各ビューは、使うものだけを `@Environment(AppState.self) private var app` のように受け取る。引数で順に渡していく必要がない。
- ボタンが押されたら `controller.selectBrush(kind)` のように Controller を呼ぶ。View から値を直接書き換えない。
- 例外として、スライダーや文字の入力欄のように値をそのまま結び付けるだけのものは、`body` の中で `@Bindable var app = app` としてから `$app.hardness` のようにバインドする。これを全部 Controller の関数にすると、関数が増えるだけで得るものがないため。

### 2.3 サブウィンドウは 1 つの値で持つ

```swift
var openWindow: SubWindowKind?   // nil・.menu・.inkStone
```

- 「機能のメニューが開いているか」「硯が開いているか」を別々の `Bool` にすると、両方が開いた状態が作れてしまう。1 つの値にすると、**同時に開けるのは 1 つだけ** という決まりが型で守られる。
- `UIState.openWindow` に持ち、`AppController.toggleWindow(_:)` で変える。同じものをもう一度押すと閉じ、別のものを押すと切り替える。

---

## 3. 画面の配置

### 3.1 縦向きと横向きの判定

```swift
GeometryReader { geo in
    let landscape = geo.size.width >= geo.size.height
    …
}
```

- 端末の向きではなく、**実際に使える画面の大きさ** で決める。回転の途中や、将来ウィンドウの大きさが変わる場合も、同じ考え方で正しく並ぶ。

### 3.2 部品は共通、並べ方だけ別

- 硯・墨残量・ボタン・タブ・半紙などの部品は、縦向きと横向きで同じものを使う。`StudioView` の中で、どこにどう並べるかだけを向きごとに書く（詳しくは `CHANGES.md` の 6 章）。
- こうすると、見た目を 1 か所直せば両方の向きに反映される。

### 3.3 文机の背景がはみ出す問題

```swift
Color(rgb: 120, 80, 50)
    .overlay { Image(uiImage: image).resizable().scaledToFill() }
    .clipped()
    .ignoresSafeArea()
```

- 画像に `.scaledToFill()` をかけてそのまま置くと、画像の大きさ（画面より大きい）が配置の大きさになり、画面全体が横にはみ出した。
- 大きさを決めるのは `Color`（画面の大きさに合わせて広がる）にし、画像は `.overlay` で上に重ねて、はみ出した分を `.clipped()` で切る。**配置の大きさは画面のまま、見た目だけ画面いっぱい** になる。

### 3.4 システムの表示を隠す

- `ContentView` で `.statusBarHidden()`（時刻などの帯）と `.persistentSystemOverlays(.hidden)`（下のホームバー）を指定し、半紙に使える面積を増やす。

---

## 4. 半紙（`PaperView`）

### 4.1 Canvas で描く

- 毛氈・半紙・下敷きの罫線・お手本は、ビューを並べるのではなく `Canvas` で直接描く。線や升目の数が多くても、ビューの数が増えないので軽い。
- `Canvas` の描画の中では `app` を直接読まず、先に `let pattern = app.gridPattern` のように値を取り出してから使う。描画の中で状態を読むと、SwiftUI がどの項目に依存しているかを正しく追えなくなるため。

### 4.2 半紙の比率（`fitHanshi`）

- 半紙は 242 × 333 mm。与えられた枠の中で、この比率を保てる一番大きな四角を中央に置く。幅で決めた高さが枠に入らなければ、高さで決め直す。

### 4.3 升目（`GridGeometry`）

- Windows 版の `ScreenLayout.cpp`（`LayoutGridGeometry`）と同じ計算。余白は半紙の短い辺の 1/48（最低 6）。
- 升目は **書く順** に並べる。縦書きなので右の列から左の列へ、各列は上から下へ。お手本の「升目の番号」もこの順番。
- 下敷きの種類で描き方を変える（十字の線、2 段の点線、田の字の各升目の十字など）。

---

## 5. サブウィンドウ（縦向き）

### 5.1 2 つの部品

| 部品 | 役目 |
|---|---|
| `SubWindow` | 枠。見出しの段（文字・タブの並び・空など）と、右端の ×、中身を並べる |
| `SubWindowLayer` | 開いている間、画面全体に薄い幕（黒の 12%）をかけ、その上にウィンドウを置く。幕をタップすると閉じる |

- 幕は「筆跡をすべて消す」も含めた画面全体にかける。開いている間に全消しを押してしまうことがない。

### 5.2 見出しの段を差し替えられるようにする

```swift
struct SubWindow<Header: View, Content: View>: View { … }

extension SubWindow where Header == SubWindowTitle {
    init(title: String, …)   // 見出しが文字だけのとき
}
```

- 見出しの段に、文字だけでなく任意のビューを置けるよう、見出しも型の引数（ジェネリクス）にした。機能のメニューでは 🏠 と 5 つのタブを、硯では何も置かず（`Spacer`）× だけにしている。
- `where Header == SubWindowTitle` の `init` を足すと、文字だけの見出しは `SubWindow(title: "見本", …)` と短く書ける。

### 5.3 共通のボタン

- `MenuIconButton`（≡、52×52 の円）と `CloseButton`（×、36×36 の円）を部品にし、縦向き・横向きの両方で使う。

---

## 6. 中身の高さに合わせる（黒い余白の問題）

### 6.1 起きていたこと

機能のメニューで、中身が短いタブ（筆など）の上下に黒い余白ができていた。

```swift
// 以前のコード
ViewThatFits(in: .vertical) { … }
    .frame(maxHeight: maxHeight)
```

- `.frame(maxHeight:)` は「最大でこの高さ」という意味に見えるが、実際は **親から与えられた高さを、上限まで受け入れて広がる** 枠になる。中身が短くても枠は上限（画面の高さの 62%）まで広がり、中身はその真ん中に置かれた。
- これは `.frame(maxWidth: .infinity)` で「横いっぱいに広げる」のと同じ仕組み。

### 6.2 直し方: `HeightLimit`（縦向き）

SwiftUI の `Layout` プロトコルで、高さの上限だけを決める小さな配置を作った。

```swift
struct HeightLimit: Layout {
    let maxHeight: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let height = min(proposal.height ?? maxHeight, maxHeight)
        // 中身に「最大でこの高さ」と伝え、中身が答えた大きさをそのまま自分の大きさにする
        return subviews.first?.sizeThatFits(ProposedViewSize(width: proposal.width, height: height)) ?? .zero
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: bounds.origin, anchor: .topLeading, proposal: ProposedViewSize(bounds.size))
    }
}
```

- SwiftUI の配置は「親が大きさを **提案** し、子が自分の大きさを **答える**」というやり取りで決まる。`HeightLimit` は、提案を上限で切ってから中身に渡し、中身の答えをそのまま使う。だから中身が短ければ短いまま、長ければ上限で止まる。

### 6.3 `ViewThatFits` でスクロールを切り替える

```swift
ViewThatFits(in: .vertical) {
    MenuTabContent()                  // 1. 収まるならそのまま
    ScrollView { MenuTabContent() }   // 2. 収まらなければスクロール
}
```

- `ViewThatFits` は、並べた候補を上から試し、与えられた高さに収まる最初のものを使う。
- 中身が収まるタブは中身の高さのまま、長いタブ（解析）だけ `ScrollView` になる。`ScrollView` は与えられた高さいっぱいに広がるので、上限の高さでスクロールする。
- 横向きの左のメニューも同じ仕組みで、画面の高さを上限にしている（下に黒い空きを作らない）。

---

## 7. 硯の大きさ

### 7.1 Windows 版と同じ比率

Windows 版の `ScreenLayout.cpp` の基準の大きさ（拡大率 1.0）を移した。

| 部品 | 基準の大きさ |
|---|---|
| 硯 | 幅 210、高さは幅の 1.34 倍 |
| 墨池 | 硯の上から高さの 38% まで（ふちは 12） |
| 磨り面 | 硯の高さの 40% から下まで |
| 墨残量のバッジ | 幅 200、高さ 34。硯の 8 上 |
| ボタン | 高さ 46、間隔 12 |

- `InkStone` の中では `GeometryReader` で自分の高さを取り、墨池と磨り面の高さを比率から計算する。

### 7.2 拡大率の決め方

```swift
static func scale(forHeight height: CGFloat) -> CGFloat {
    min(maxScale, max(1.0, (height - 48) / baseTotalHeight))
}
```

- `baseTotalHeight` は、拡大率 1.0 のときの墨残量・硯・ボタン 3 つを縦に並べた高さ。上下に余白（合計 48）を残して画面の高さに収まる倍率を出し、1.0〜1.5 倍の範囲に収める。
- Windows 版の上限は 1.8 倍だが、iPad では右のパネルが広がるぶん半紙が小さくなるので、1.5 倍にした。
- 右のパネルの幅は `panelWidth(scale:)`（硯の幅 + 左右 20 ずつ）で、拡大率に合わせて変える。
- **縦向きの硯のウィンドウも同じ倍率** にする。倍率は「横向きにしたときの画面の高さ」= 画面の短い辺（`min(幅, 高さ)`）で決める。こうすると、向きを変えても硯の大きさが変わらない。

---

## 8. 開発用の仕組み

### 8.1 起動オプション（Debug ビルドだけ）

`FudeSenseApp.swift` の `applyDebugLaunchOptions()` で読む。`#if DEBUG` の中にあるので、配布用（Release）には入らない。

| オプション | 動き |
|---|---|
| `-FSStartStudio YES` | タイトル画面を飛ばして書く画面から始める |
| `-FSOrientation landscape` | 横向きで始める（`requestGeometryUpdate`） |
| `-FSTab paper` など | メニューのタブを選んで始める（brush / paper / analysis / save / otehon。otehon はお手本の例も置く） |
| `-FSOpenWindow menu` など | 縦向きのサブウィンドウを開いて始める（menu / inkStone） |

- 起動オプションは `UserDefaults` から読める（`-キー 値` の形で渡すと、その起動の間だけ設定として見える）。Xcode では Scheme → Edit Scheme → Run → Arguments に書く。

### 8.2 プレビュー

- `#Preview` を書いたファイルは、Xcode で開いて ⌥⌘↩ を押すと、アプリを起動せずに見た目を確かめられる（`ContentView.swift`・`SubWindow.swift` にある）。

---

## 9. よくある問題

| 症状 | 原因 | 対処 |
|---|---|---|
| Xcode に `Thread 1: signal SIGTERM` と出て止まる | Xcode で実行中のアプリを、外から終わらせた（ターミナルからの入れ直し、アプリを上にスワイプ、シミュレーターを閉じたなど）。不具合ではない | ■ で止めるか、もう一度 ⌘R。確かめるときは Xcode の ⌘R だけで実行する |
| シミュレーターで文字の入力欄を押してもキーボードが出ない | Mac のキーボードがつながっている扱いになっている | ⌘K（I/O → Keyboard → Toggle Software Keyboard）。Mac のキーボードで打っても入力される |
| シミュレーターで書き味や速さを確かめられない | シミュレーターは Mac の CPU で動き、筆圧・傾きも出ない | 配置と動作の確認だけに使い、書き味・速さは実機で確かめる |
| ファイルを足したのにビルドに入らない | `FudeSense/` フォルダの外に置いた | フォルダ同期の対象は `FudeSense/` の中だけ |

---

## 10. これからの技術的な課題

- **Pencil の入力**: SwiftUI のジェスチャーでは筆圧・傾き・間引かれた点（`coalescedTouches`）が取れないので、受け取る部分だけ UIKit の `UIView` で作り、`UIViewRepresentable` で半紙の上に重ねる予定。
- **半紙の表示**: 墨の画素を Metal で画面に出す（13.2 の A-2）。今の `Canvas` は下敷きとお手本だけに使う。
- **Swift から C++ を呼ぶ**: 共通コアをつなぐ前に、Swift の C++ 相互運用で小さな C++ を呼ぶ実験をする（13.2 の A-3）。
- **お手本の書体**: 今は仮にヒラギノ明朝。アプリに入れてよい書体を決める（`REQUIREMENTS_APPLE.md` 9 章）。
