import Foundation

enum Suit: String, CaseIterable {
    case hearts = "♥"
    case diamonds = "♦"
    case clubs = "♣"
    case spades = "♠"

    var isRed: Bool {
        self == .hearts || self == .diamonds
    }
}

struct Card: Identifiable, Equatable {
    let id = UUID()
    let rank: Int      // 1...13 (Ace=1 is the LOWEST card, Jack=11, Queen=12, King=13)
    let suit: Suit

    var label: String {
        switch rank {
        case 1: return "A"
        case 11: return "J"
        case 12: return "Q"
        case 13: return "K"
        default: return "\(rank)"
        }
    }

    var display: String {
        "\(label)\(suit.rawValue)"
    }

    static func == (lhs: Card, rhs: Card) -> Bool {
        lhs.id == rhs.id
    }
}

enum GuessDirection {
    case higher
    case lower
}

enum GuessResult: Equatable {
    case correct
    case wrong
    case tie
}
