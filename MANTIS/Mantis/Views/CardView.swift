import SwiftUI

struct CardView: View {
    let slot: SlotCard
    let index: Int
    let isActive: Bool   // highlighted as the position currently being guessed

    @State private var bounce = false

    // Cosmetic suits for the base 7s/8s — purely visual, not real cards yet.
    // Ordered so the black/red pattern matches `isRed` below.
    private static let placeholderSuits: [Suit] = [.spades, .hearts, .clubs, .diamonds, .spades, .hearts, .clubs, .diamonds]

    var body: some View {
        RoundedRectangle(cornerRadius: 10)
            .fill(Color.white)
            .aspectRatio(0.68, contentMode: .fit)
            .overlay {
                Text(displayText)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(isRed ? .red : .black)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .stroke(
                        isActive ? Color.green : (slot.isPlaceholder ? Color.black.opacity(0.18) : Color.clear),
                        style: StrokeStyle(lineWidth: isActive ? 4 : 2, dash: slot.isPlaceholder && !isActive ? [5, 4] : [])
                    )
            }
            .shadow(color: isActive ? Color.green.opacity(0.55) : .clear, radius: isActive ? 8 : 0)
            .overlay(alignment: .top) {
                if isActive {
                    Text("🦗")
                        .font(.system(size: 24))
                        .offset(y: bounce ? -30 : -22)
                        .onAppear {
                            withAnimation(.easeInOut(duration: 0.45).repeatForever(autoreverses: true)) {
                                bounce = true
                            }
                        }
                }
            }
    }

    private var displayText: String {
        if slot.isPlaceholder {
            let suit = Self.placeholderSuits[index % Self.placeholderSuits.count]
            return "\(slot.label)\(suit.rawValue)"
        }
        return slot.display
    }

    private var isRed: Bool {
        if let suit = slot.suit {
            return suit.isRed
        }
        return Self.placeholderSuits[index % Self.placeholderSuits.count].isRed
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        HStack {
            CardView(slot: SlotCard(rank: 13, suit: .spades), index: 0, isActive: true)
            CardView(slot: .placeholder(7), index: 1, isActive: false)
        }
        .padding()
    }
}
