# AGENTS.md（iPad 版）

このフォルダ（`Apple/`）は、Fude Sense の iPad 版（Apple Pencil 向け）です。Windows 版（`App/FudeCode/`）の決まりは一番上の `AGENTS.md` にあり、ここには iPad 版だけの決まりを書きます。**`Apple/` の中で作業するときは、こちらに従ってください。**

関係するドキュメント:

- `README.md`: 仕様（機能、アーキテクチャ、動作環境、ビルド手順、画面の操作）
- `CHANGES.md`: Windows 版から変えた部分、画面の配置、変更の履歴
- `TECHNICAL.md`: 変更の技術的な仕組み
- `../REQUIREMENTS_APPLE.md`: 要件、方針、作る順番（13.2）、未決事項（14 章）

---

## 1. プロジェクトの概要

- **言語・環境**: Swift 6.0、SwiftUI、C++17（共通コアをつなぐときに使う）。Xcode 27.2。
- **対象**: iPad のみ（`TARGETED_DEVICE_FAMILY = 2`）、iPadOS 18.0 以上（仮）、全画面必須、縦・横の両方。
- **今の範囲**: 画面の骨組み（`REQUIREMENTS_APPLE.md` 13.2 の A-4）。Pencil の入力、墨の描画（Metal）、共通コアはまだつないでいない。一画戻す・一画復元は押せず、解析タブの数値は見本、お手本の書体は仮（ヒラギノ明朝）。

### ファイルの役割

| ファイル | 役割 | Windows 版で近いもの |
|---|---|---|
| `FudeSense/FudeSenseApp.swift` | 入口。`StudioState` を作って全体に渡す。開発用の起動オプション | `WacomMT_Scribble.cpp` |
| `FudeSense/ContentView.swift` | タイトル画面と書く画面の切り替え | `MainView.cpp` |
| `FudeSense/Theme.swift` | 色、`panelBox`、文机の背景 | `RenderUtils.cpp` |
| `FudeSense/Models/StudioState.swift` | 画面の状態と列挙型 | `AppState.h`・`UIState.h`・`AppEnums.h` |
| `FudeSense/Views/StudioView.swift` | 書く画面の配置（縦向き・横向き） | `ScreenLayout.cpp`・`MainView.cpp` |
| `FudeSense/Views/PaperView.swift` | 半紙・下敷き・お手本（`Canvas`） | `CanvasView.cpp` |
| `FudeSense/Views/FloatingMenuView.swift` | 機能のメニュー（タブと中身） | `FloatingMenuView.cpp`・`AnalysisView.cpp` |
| `FudeSense/Views/InkStonePanel.swift` | 硯・墨残量・一画戻す・全消し | `InkStoneView.cpp` |
| `FudeSense/Views/SubWindow.swift` | 半紙の上に開くウィンドウの部品（縦向き） | なし |
| `FudeSense/Views/TitleView.swift` | タイトル画面 | `TitleView.cpp` |

---

## 2. 設計の決まり

### 2.1 状態

- 画面の状態は `StudioState`（`@MainActor @Observable`）1 つにまとめる。`FudeSenseApp` で 1 つだけ作り、`.environment(state)` で渡す。ビューは `@Environment(StudioState.self)` で受け取る。
- 値を書き換えるバインディングが要るときは、`body` の中で `@Bindable var state = state` とする。
- 同時に 1 つしか成り立たない状態は、別々の `Bool` にせず 1 つの値（列挙型や Optional）で持つ。例: 縦向きで開いているウィンドウは `openWindow: SubWindowKind?`。

### 2.2 縦向きと横向き

- 向きは `GeometryReader` の大きさ（幅 ≥ 高さなら横向き）で決める。端末の向きは使わない。
- **部品は共通、並べ方だけ別**。硯・墨残量・ボタン・タブ・半紙などの部品は 1 つだけ作り、`StudioView` で向きごとに並べる。同じ見た目の部品を向きごとに作り分けない。
- 縦向きにしかない部品は、名前を `Portrait` で始める（`PortraitMenuButton`、`PortraitInkStoneWindow` など）。
- 部品の分け方の一覧は `CHANGES.md` の 6 章。部品を足したり分け方を変えたりしたら、そこも直す。

### 2.3 Windows 版に合わせる

- 色・文言・しきい値・大きさは、Windows 版の値をそのまま使う。値を移したときは、出典をコメントに書く（例: `// Windows 版の ScreenLayout.cpp（拡大率 1.0 のとき）`）。
- 色は `Theme` にまとめ、`Color(rgb: 24, 26, 34)` の形で Windows 版の RGB をそのまま書く。
- Windows 版と変えたところ（iPad で使わない機能、iPad 向けの配置など）は、`CHANGES.md` の 1 章に書く。

### 2.4 配置の書き方

- 中身の高さに上限を付けるとき、`.frame(maxHeight:)` は使わない。中身が短くても上限まで広がり、余白ができる。`HeightLimit`（`FloatingMenuView.swift`）を使う。
- 中身が収まらないときだけスクロールにするには、`ViewThatFits(in: .vertical) { 中身; ScrollView { 中身 } }` とする。
- 画像を画面いっぱいに敷くときは、大きさを決めるビュー（`Color` など）の `.overlay` に画像を置き、`.clipped()` で切る（`DeskBackground`）。画像に `.scaledToFill()` をかけてそのまま置くと、配置がはみ出す。
- `Canvas` の描画の中では `state` を直接読まない。先に `let` で値を取り出してから使う。

### 2.5 開発用のコード

- 確かめるためだけのコード（起動オプションなど）は `#if DEBUG` の中に書き、配布用（Release）に入れない。起動オプションを足したら、`FudeSenseApp.swift` のコメントと `README.md` の表を直す。

---

## 3. コードの書き方

1. **命名**: Swift の標準に従う（Windows 版の C++ の決まりとは違う）。
   - 型（struct・class・enum・protocol）: UpperCamelCase（`StudioState`、`InkStonePanel`）
   - 関数・プロパティ・列挙型の case: lowerCamelCase（`toggleWindow`、`inkAmount`、`.inkStone`）
   - `m_` のような接頭辞は付けない。
2. **コメント**: 日本語で書く。何をしているかより、**なぜそうしているか**（Windows 版との対応、避けている問題）を書く。型やビューの先頭には、何の部品かと、Windows 版のどのファイルにあたるかを書く。
3. **並行処理**: 画面の状態と処理は `@MainActor` に置く。Swift 6 のコンパイラの警告・エラーを出したままにしない。
4. **プレビュー**: 単独で確かめたい部品には `#Preview` を書いてよい（状態が要るものは `.environment(StudioState())` を付ける）。
5. **ファイルの追加**: ソースは `FudeSense/` の中に置く。フォルダ同期（`PBXFileSystemSynchronizedRootGroup`）なので、置くだけでビルドに入り、`project.pbxproj` を書き換える必要はない。

---

## 4. やってはいけないこと

- **Xcode の Signing & Capabilities で Team を選ばない。** `project.pbxproj` に個人の Team ID が書き込まれる。署名は各自の `Config/Signing.local.xcconfig`（コミットしない）で設定する。
- **`project.pbxproj` に個人の値を入れない。** 共通の設定は `Config/Base.xcconfig` に書く。
- **`Config/Signing.local.xcconfig` と `build/` をコミットしない**（`.gitignore` 済み）。
- **Windows 版（`App/FudeCode/`）を、iPad 版の作業のついでに変えない。** 共通コアの切り出しは、`REQUIREMENTS_APPLE.md` 13.1 の決まり（大きな変更ごとのブランチ、Windows で動かしてからマージ）で別に行う。
- **シミュレーターで書き味や速さを判断しない。** シミュレーターは Mac の CPU で動き、筆圧・傾きも出ない。

---

## 5. ビルドと確認

```bash
# シミュレーター向けにビルドする
cd Apple
xcodebuild -scheme FudeSense -destination 'generic/platform=iOS Simulator' -derivedDataPath build build
```

- 変更したら、まずビルドが通ること（エラー・警告なし）を確かめる。
- 画面の確認は、ユーザーが Xcode の ⌘R でシミュレーターか実機を使って行う。Xcode で実行している間に、ターミナルから同じシミュレーターへアプリを入れ直さない（Xcode が `signal SIGTERM` で止まる）。

---

## 6. ブランチとコミット

- iPad 版の作業は `ipad-version` ブランチで行う。main へのマージは頼まれたときだけ行い、衝突がなければ fast-forward にする。push も頼まれたときだけ。
- コミットは内容ごとに分ける。メッセージは日本語で、先頭に種類を付ける（`feat(ipad):`、`fix(ipad):`、`docs(ipad):`）。
- 画面や動きを変えるコミットをしたら、`CHANGES.md` を合わせて直す（1 章の表・画面の図と説明・4 章の変更の履歴にコミット番号と日付を足す）。仕組みが変わったら `TECHNICAL.md` も直す。
