import Foundation

struct Player: Identifiable, Equatable {
    let id = UUID()
    var name: String
    var wrongGuesses: Int = 0
    var correctGuesses: Int = 0

    static func == (lhs: Player, rhs: Player) -> Bool {
        lhs.id == rhs.id
    }
}
