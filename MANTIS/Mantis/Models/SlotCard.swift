import Foundation

/// Represents one of the 8 fixed board positions. Every position starts as a
/// bare placeholder rank (7 or 8, no suit) and permanently becomes a real
/// drawn card the first time it's guessed against — whether that guess was
/// right or wrong. It only ever changes again if play resets back to this
/// position and it gets redrawn.
struct SlotCard {
    var rank: Int
    var suit: Suit?

    var isPlaceholder: Bool { suit == nil }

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
        if let suit {
            return "\(label)\(suit.rawValue)"
        }
        return label
    }

    static func placeholder(_ rank: Int) -> SlotCard {
        SlotCard(rank: rank, suit: nil)
    }
}
