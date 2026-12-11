# Fude Sense iPad 版

iPad（Apple Pencil）向けの Fude Sense です。SwiftUI で作ります。方針と計画は、リポジトリの一番上にある `REQUIREMENTS_APPLE.md` を見てください。

## フォルダの構成

```text
Apple/
├── FudeSense.xcodeproj/   Xcode のプロジェクト（これを開く）
├── FudeSense/             Swift のソースコード（このフォルダにファイルを置くと自動でプロジェクトに入る）
│   ├── FudeSenseApp.swift アプリの入口
│   └── ContentView.swift  最初の画面（仮）
└── Config/
    ├── Base.xcconfig                    署名などのビルド設定（共通）
    └── Signing.local.xcconfig.example   各自の署名の設定のひな形
```

## 必要なもの

- Apple Silicon の Mac と Xcode（Xcode 27.2 で確認）
- 実機で試すときは iPad と Apple Pencil、Xcode に登録した Apple ID（無料の Personal Team で可）

## 最初の準備（各自 1 回だけ）

実機で動かすには署名の設定が要ります。シミュレーターだけなら、この準備をしなくても動きます。

1. `Config/Signing.local.xcconfig.example` をコピーして、`Config/Signing.local.xcconfig` という名前にします。
2. `DEVELOPMENT_TEAM` に自分の Team ID を入れます。Team ID は Xcode → Settings → Accounts で自分の Apple ID を選び、Team の欄で確かめられます。
3. `BUNDLE_ID_SUFFIX` に自分の名前などを入れます（例：`.taro`）。Bundle Identifier はほかの人と重なってはいけないためです。

`Signing.local.xcconfig` は `.gitignore` に入っているので、コミットされません。

**Xcode の Signing & Capabilities の画面で Team を選ばないでください。** そこで選ぶとプロジェクトのファイル（`project.pbxproj`）に自分の Team ID が書き込まれ、メンバーごとに違う値がコミットされてしまいます。

## 実行のしかた

### Xcode で

1. `Apple/FudeSense.xcodeproj` を開きます。
2. ウィンドウ上部の実行先で、iPad のシミュレーターかつないだ iPad を選びます。
3. **⌘R** で実行します。

### ターミナルで（シミュレーター向けにビルドする）

```bash
cd Apple
xcodebuild -scheme FudeSense -destination 'generic/platform=iOS Simulator' -derivedDataPath build build
```

ビルドしたアプリは `Apple/build/` にできます。このフォルダは `.gitignore` で除外しています。

## 今の設定

| 項目 | 値 | 備考 |
|---|---|---|
| 対応する機種 | iPad のみ | Mac 版は段階 5 で追加する |
| iPadOS の最低バージョン | 18.0 | 仮の値。`REQUIREMENTS_APPLE.md` の未決事項で決める |
| Swift | 6.0 | |
| C++ の規格 | C++17 | 共通コアを読み込むときに使う |
| 画面の向き | 縦・横の両方 | |
