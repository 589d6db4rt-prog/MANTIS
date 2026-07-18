import SwiftUI

struct ResultsOverlay: View {
    @ObservedObject var game: GameState
    let onPlayAgain: () -> Void
    let onExit: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.92).ignoresSafeArea()

            VStack(spacing: 20) {
                if game.phase == .cleared {
                    Text("🐝")
                        .font(.system(size: 56))
                    Text("Cleared!")
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)

                    if game.isSolo {
                        Text("\(game.highScore)")
                            .font(.system(size: 64, weight: .heavy, design: .rounded))
                            .foregroundStyle(.green)
                        Text("cards left in the deck — that's your high score")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    } else if let mvp = game.pendingExemptPlayer {
                        Text("🏆")
                            .font(.system(size: 32))
                        Text(mvp.name)
                            .font(.system(size: 36, weight: .heavy, design: .rounded))
                            .foregroundStyle(.green)
                        Text("most correct guesses (\(mvp.correctGuesses)) — exempt from the shot next round")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }

                } else if game.isSolo {
                    Text("💀")
                        .font(.system(size: 56))
                    Text("You lose")
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)
                    Text("chug your drink before you think about starting again")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)

                } else {
                    Text("💀")
                        .font(.system(size: 56))
                    Text("Deck's out")
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)

                    if let loser = game.playerWithMostWrongGuesses {
                        Text("\(loser.name)")
                            .font(.system(size: 40, weight: .heavy, design: .rounded))
                            .foregroundStyle(.red)
                        Text("most wrong guesses (\(loser.wrongGuesses)) — mystery forfeit drink")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                }

                VStack(spacing: 12) {
                    Button(action: onPlayAgain) {
                        Text("PLAY AGAIN")
                            .font(.headline)
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(Color.green)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                    Button(action: onExit) {
                        Text("Back to start")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.6))
                    }

                    TipJarButton()
                        .padding(.top, 4)
                }
                .padding(.horizontal, 40)
                .padding(.top, 12)
            }
        }
    }
}

#Preview {
    ResultsOverlay(game: {
        let g = GameState()
        g.configure(solo: true, playerNames: [])
        g.phase = .cleared
        return g
    }(), onPlayAgain: {}, onExit: {})
}
