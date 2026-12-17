import SwiftUI

// iPad 版 Fude Sense の入口。起動すると ContentView を表示する。
// Model（AppState）・画面の状態（UIState）・Controller（AppController）を 1 つずつ作り、全部の画面に渡す。
@main
struct FudeSenseApp: App {
    @State private var app: AppState
    @State private var ui: UIState
    @State private var controller: AppController

    init() {
        let app = AppState()
        let ui = UIState()
        _app = State(initialValue: app)
        _ui = State(initialValue: ui)
        _controller = State(initialValue: AppController(app: app, ui: ui))
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(app)
                .environment(ui)
                .environment(controller)
                .onAppear(perform: applyDebugLaunchOptions)
        }
    }

    // 開発用の起動オプション（Debug ビルドだけ）。シミュレーターで画面を確かめるときに使う。
    //   -FSStartStudio YES        タイトル画面を飛ばして書く画面から始める
    //   -FSOrientation landscape  横向きで始める
    //   -FSTab otehon             メニューのタブを選んで始める（brush / paper / analysis / save / otehon）
    //   -FSOpenWindow menu        縦向きのサブウィンドウを開いて始める（menu / inkStone）
    private func applyDebugLaunchOptions() {
        #if DEBUG
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: "FSStartStudio") {
            ui.screen = .studio
        }
        switch defaults.string(forKey: "FSOpenWindow") {
        case "menu": ui.openWindow = .menu
        case "inkStone": ui.openWindow = .inkStone
        default: break
        }
        switch defaults.string(forKey: "FSTab") {
        case "paper": ui.tab = .paper
        case "analysis": ui.tab = .analysis
        case "save": ui.tab = .save
        case "otehon":
            ui.tab = .otehon
            // お手本の見た目を確かめるための例
            app.otehonVisible = true
            app.otehonPlacement = [0: "永", 1: "字", 2: "八", 3: "法"]
            ui.selectedOtehonChar = "永"
        default: break
        }
        if defaults.string(forKey: "FSOrientation") == "landscape",
           let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            scene.requestGeometryUpdate(.iOS(interfaceOrientations: .landscapeRight)) { _ in }
        }
        #endif
    }
}
