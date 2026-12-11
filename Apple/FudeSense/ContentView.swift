import SwiftUI

// タイトル画面と書く画面を切り替える
struct ContentView: View {
    @Environment(StudioState.self) private var state

    var body: some View {
        Group {
            switch state.screen {
            case .title: TitleView()
            case .studio: StudioView()
            }
        }
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
    }
}

#Preview("書く画面") {
    let state = StudioState()
    state.screen = .studio
    return ContentView().environment(state)
}
