import SwiftUI

// iPad 版 Fude Sense の入口。起動すると ContentView を表示する。
@main
struct FudeSenseApp: App {
    @State private var state = StudioState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(state)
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
            state.screen = .studio
        }
        switch defaults.string(forKey: "FSOpenWindow") {
        case "menu": state.openWindow = .menu
        case "inkStone": state.openWindow = .inkStone
        default: break
        }
        switch defaults.string(forKey: "FSTab") {
        case "paper": state.tab = .paper
        case "analysis": state.tab = .analysis
        case "save": state.tab = .save
        case "otehon":
            state.tab = .otehon
            // お手本の見た目を確かめるための例
            state.otehonVisible = true
            state.otehonPlacement = [0: "永", 1: "字", 2: "八", 3: "法"]
            state.selectedOtehonChar = "永"
        default: break
        }
        if defaults.string(forKey: "FSOrientation") == "landscape",
           let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            scene.requestGeometryUpdate(.iOS(interfaceOrientations: .landscapeRight)) { _ in }
        }
        #endif
    }
}
