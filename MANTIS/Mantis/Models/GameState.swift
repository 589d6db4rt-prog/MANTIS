import Foundation

enum GamePhase {
    case setup
    case playing
    case crossTheRoad      // prompt to take a shot before continuing past card 4
    case cleared            // reached the end of the row — success
    case bust                // deck ran out before the row was cleared
}

final class GameState: ObservableObject {

    // MARK: - Board layout
    // Row 1: 7 8 7 8   Row 2: 8 7 8 7 — fixed starting values for each position.
    static let baseRanks = [7, 8, 7, 8, 8, 7, 8, 7]

    let totalSlots = 8
    let checkpointSlotIndex = 4   // card #5 — the save point

    // MARK: - Published state
    @Published var players: [Player] = [Player(name: "You")]
    @Published var currentPlayerIndex: Int = 0
    @Published var deck = Deck()
    @Published var slots: [SlotCard] = GameState.baseRanks.map { SlotCard.placeholder($0) }
    @Published var activePosition: Int = 0
    @Published var checkpoint: Int = 0
    @Published var phase: GamePhase = .setup
    @Published var lastResult: GuessResult? = nil
    @Published var isSolo: Bool = true
    @Published var crossroadOffered: Bool = false   // the shot offer only ever comes once per game

    // Co-op reward: whoever has the most correct guesses when the board is
    // cleared earns an exemption from the shot on the *next* game's cross
    // the road moment. `pendingExemptPlayerID` is set the instant a game is
    // cleared; it becomes `exemptPlayerID` for the following game only.
    @Published var exemptPlayerID: UUID? = nil
    @Published var pendingExemptPlayerID: UUID? = nil

    var currentPlayer: Player {
        players[currentPlayerIndex]
    }

    var cardsRemainingInDeck: Int {
        deck.remainingCount
    }

    // MARK: - Setup

    func configure(solo: Bool, playerNames: [String]) {
        isSolo = solo
        if solo {
            players = [Player(name: "You")]
        } else {
            let cleaned = playerNames
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
            players = cleaned.isEmpty
                ? [Player(name: "Player 1"), Player(name: "Player 2")]
                : cleaned.map { Player(name: $0) }
        }
        pendingExemptPlayerID = nil
        exemptPlayerID = nil
        startNewGame()
    }

    func startNewGame() {
        deck = Deck()
        slots = GameState.baseRanks.map { SlotCard.placeholder($0) }
        currentPlayerIndex = 0
        activePosition = 0
        checkpoint = 0
        lastResult = nil
        crossroadOffered = false
        for i in players.indices {
            players[i].wrongGuesses = 0
            players[i].correctGuesses = 0
        }

        // Carry the previous game's MVP exemption into this game, then clear
        // the pending slot so it doesn't roll forward again after this.
        exemptPlayerID = pendingExemptPlayerID
        pendingExemptPlayerID = nil

        phase = .playing
    }

    // MARK: - Gameplay

    func makeGuess(_ direction: GuessDirection) {
        guard phase == .playing else { return }
        guard let drawn = deck.draw() else {
            phase = .bust
            return
        }

        let refRank = slots[activePosition].rank

        let result: GuessResult
        if drawn.rank == refRank {
            result = .tie
        } else if (drawn.rank > refRank && direction == .higher) ||
                    (drawn.rank < refRank && direction == .lower) {
            result = .correct
        } else {
            result = .wrong
        }
        lastResult = result

        // The drawn card always replaces whatever is currently shown at this
        // position — win or lose — and stays there until this position gets
        // redrawn again some other time.
        slots[activePosition] = SlotCard(rank: drawn.rank, suit: drawn.suit)

        switch result {
        case .correct:
            players[currentPlayerIndex].correctGuesses += 1
            let justCleared = activePosition
            activePosition += 1

            if activePosition >= totalSlots {
                phase = .cleared
                if !isSolo {
                    pendingExemptPlayerID = playerWithMostCorrectGuesses?.id
                }
                return
            }

            // Just cleared card #4 (end of row 1) for the first time — pause
            // for the shot before moving on to card #5. This offer only ever
            // comes once per game: decline it and every future run through
            // this stretch is do-or-die, no second chance.
            if justCleared == 3 && checkpoint == 0 && !crossroadOffered {
                crossroadOffered = true
                phase = .crossTheRoad
                return
            }

            advanceTurn()

        case .wrong, .tie:
            players[currentPlayerIndex].wrongGuesses += 1
            activePosition = checkpoint
            advanceTurn()
        }

        if deck.isEmpty && phase == .playing {
            phase = .bust
        }
    }

    /// Called when the group confirms the shot has been taken — the save
    /// point locks in immediately, before card #5 is even guessed.
    func confirmCrossedTheRoad() {
        checkpoint = checkpointSlotIndex
        exemptPlayerID = nil
        phase = .playing
    }

    /// Called when the group declines the shot ("coward" option) — no save,
    /// checkpoint stays exactly where it was (card 1, on a fresh game).
    func declineCrossedTheRoad() {
        exemptPlayerID = nil
        phase = .playing
    }

    private func advanceTurn() {
        currentPlayerIndex = (currentPlayerIndex + 1) % players.count
    }

    // MARK: - Results

    var playerWithMostWrongGuesses: Player? {
        players.max(by: { $0.wrongGuesses < $1.wrongGuesses })
    }

    var playerWithMostCorrectGuesses: Player? {
        players.max(by: { $0.correctGuesses < $1.correctGuesses })
    }

    var exemptPlayer: Player? {
        guard let exemptPlayerID else { return nil }
        return players.first(where: { $0.id == exemptPlayerID })
    }

    var pendingExemptPlayer: Player? {
        guard let pendingExemptPlayerID else { return nil }
        return players.first(where: { $0.id == pendingExemptPlayerID })
    }

    var highScore: Int {
        deck.remainingCount
    }
}
