import Foundation

struct Deck {
    private(set) var cards: [Card]

    /// Standard 52-card deck minus all 7s and 8s (44 cards), since those ranks
    /// are already the board's fixed starting values — leaving them in the
    /// draw pile just inflates tie odds against your own placeholders without
    /// adding anything to the guess.
    init() {
        var built: [Card] = []
        for suit in Suit.allCases {
            for rank in 1...13 where rank != 7 && rank != 8 {
                built.append(Card(rank: rank, suit: suit))
            }
        }
        built.shuffle()
        self.cards = built
    }

    var remainingCount: Int {
        cards.count
    }

    var isEmpty: Bool {
        cards.isEmpty
    }

    /// Draws (and removes) the top card. Returns nil if the deck is empty.
    mutating func draw() -> Card? {
        guard !cards.isEmpty else { return nil }
        return cards.removeFirst()
    }
}
