import SwiftUI

/// A small illustrated road: dashed center line, crosswalk stripes, and a
/// shot glass sitting in the middle — the visual pun tying "cross the road"
/// to "take a shot" together. Also reused as a compact divider between the
/// board's two rows of cards.
struct RoadView: View {
    var height: CGFloat = 56
    var shotSize: CGFloat = 24

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(white: 0.17))

            // Dashed yellow center line
            HStack(spacing: height * 0.25) {
                ForEach(0..<7, id: \.self) { _ in
                    Rectangle()
                        .fill(Color.yellow.opacity(0.85))
                        .frame(width: height * 0.28, height: max(2, height * 0.05))
                }
            }

            // Crosswalk stripes
            HStack(spacing: height * 0.16) {
                ForEach(0..<5, id: \.self) { _ in
                    Rectangle()
                        .fill(Color.white.opacity(0.9))
                        .frame(width: height * 0.16)
                }
            }

            Text("🥃")
                .font(.system(size: shotSize))
                .shadow(color: .black.opacity(0.5), radius: 3, y: 2)
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        VStack(spacing: 20) {
            RoadView()
            RoadView(height: 30, shotSize: 15)
        }
        .padding(40)
    }
}
