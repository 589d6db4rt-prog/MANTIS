import SwiftUI

struct ModeSelectView: View {
    let onSolo: () -> Void
    let onCoop: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Text("Who's playing?")
                .font(.title.bold())
                .foregroundStyle(.white)

            VStack(spacing: 16) {
                ModeButton(title: "SOLO", subtitle: "You vs the deck", color: .blue, action: onSolo)
                ModeButton(title: "CO-OP", subtitle: "Pass and play with friends", color: .orange, action: onCoop)
            }
            .padding(.horizontal, 32)

            Spacer()
        }
    }
}

private struct ModeButton: View {
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(subtitle)
                    .font(.caption)
                    .opacity(0.8)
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
        ModeSelectView(onSolo: {}, onCoop: {})
    }
}
