import SwiftUI

enum Route {
    case start
    case modeSelect
    case playerSetup
    case game
}

struct ContentView: View {
    @StateObject private var game = GameState()
    @State private var route: Route = .start

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 15/255, green: 31/255, blue: 22/255), Color(red: 11/255, green: 14/255, blue: 12/255)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            switch route {
            case .start:
                StartView {
                    route = .modeSelect
                }
            case .modeSelect:
                ModeSelectView(
                    onSolo: {
                        game.configure(solo: true, playerNames: [])
                        route = .game
                    },
                    onCoop: {
                        route = .playerSetup
                    }
                )
            case .playerSetup:
                PlayerSetupView { names in
                    game.configure(solo: false, playerNames: names)
                    route = .game
                }
            case .game:
                GameView(game: game) {
                    route = .start
                }
            }
        }
        .animation(.easeInOut, value: route)
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
