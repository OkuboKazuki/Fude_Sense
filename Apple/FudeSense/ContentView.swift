import SwiftUI

// タイトル画面と書く画面を切り替える
struct ContentView: View {
    @Environment(UIState.self) private var ui

    var body: some View {
        Group {
            switch ui.screen {
            case .title: TitleView()
            case .studio: StudioView()
            }
        }
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
    }
}

#Preview("書く画面") {
    let app = AppState()
    let ui = UIState()
    ui.screen = .studio
    return ContentView()
        .environment(app)
        .environment(ui)
        .environment(AppController(app: app, ui: ui))
}
