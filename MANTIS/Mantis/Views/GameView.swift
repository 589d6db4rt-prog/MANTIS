import SwiftUI

struct GameView: View {
    @ObservedObject var game: GameState
    let onExit: () -> Void

    @State private var flashText: String? = nil
    @State private var flashIsGood: Bool = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 4)

    var body: some View {
        VStack(spacing: 24) {
            header

            Text(game.isSolo ? "Your turn" : "\(game.currentPlayer.name)'s guess")
                .font(.title2.bold())
                .foregroundStyle(.white)
                .padding(.top, 8)

            VStack(spacing: 14) {
                LazyVGrid(columns: columns, spacing: 22) {
                    ForEach(0..<4, id: \.self) { i in
                        CardView(
                            slot: game.slots[i],
                            index: i,
                            isActive: i == game.activePosition
                        )
                    }
                }

                RoadView(height: 30, shotSize: 16)

                LazyVGrid(columns: columns, spacing: 22) {
                    ForEach(4..<8, id: \.self) { i in
                        CardView(
                            slot: game.slots[i],
                            index: i,
                            isActive: i == game.activePosition
                        )
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)

            Text("\(game.cardsRemainingInDeck) cards left in the deck")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.5))

            Spacer()

            guessButtons
        }
        .padding(.bottom, 24)
        .overlay {
            if let flashText {
                Text(flashText)
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(flashIsGood ? .green : .red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .transition(.opacity)
                    .allowsHitTesting(false)
            }
        }
        .overlay {
            if game.phase == .crossTheRoad {
                CrossTheRoadOverlay(isSolo: game.isSolo, exemptPlayerName: game.exemptPlayer?.name, onConfirm: {
                    game.confirmCrossedTheRoad()
                }, onDecline: {
                    game.declineCrossedTheRoad()
                })
            } else if game.phase == .cleared || game.phase == .bust {
                ResultsOverlay(game: game, onPlayAgain: {
                    game.startNewGame()
                }, onExit: onExit)
            }
        }
        .onChange(of: game.lastResult) { _, result in
            showFlash(for: result)
        }
    }

    private func showFlash(for result: GuessResult?) {
        guard let result else { return }
        switch result {
        case .correct:
            flashText = "CORRECT"
            flashIsGood = true
        case .wrong:
            flashText = "WRONG — DRINK UP"
            flashIsGood = false
        case .tie:
            flashText = "TIE — DRINK UP"
            flashIsGood = false
        }
        withAnimation(.easeIn(duration: 0.15)) {}
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            withAnimation(.easeOut(duration: 0.2)) {
                flashText = nil
            }
        }
    }

    private var header: some View {
        HStack {
            Button(action: onExit) {
                Image(systemName: "xmark")
                    .foregroundStyle(.white.opacity(0.6))
            }
            Spacer()
            Text("MANTIS")
                .font(.caption.bold())
                .foregroundStyle(.white.opacity(0.4))
                .kerning(2)
            Spacer()
            Color.clear.frame(width: 20)
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
    }

    private var guessButtons: some View {
        HStack(spacing: 16) {
            GuessButton(title: "LOWER", systemImage: "arrow.down", color: .red) {
                game.makeGuess(.lower)
            }
            GuessButton(title: "HIGHER", systemImage: "arrow.up", color: .green) {
                game.makeGuess(.higher)
            }
        }
        .padding(.horizontal, 24)
        .disabled(game.phase != .playing)
        .opacity(game.phase == .playing ? 1 : 0.3)
    }
}

private struct GuessButton: View {
    let title: String
    let systemImage: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: systemImage)
                    .font(.title2.bold())
                Text(title)
                    .font(.headline)
            }
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 22)
            .background(color)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        GameView(game: {
            let g = GameState()
            g.configure(solo: true, playerNames: [])
            return g
        }(), onExit: {})
    }
}
