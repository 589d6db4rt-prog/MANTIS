import SwiftUI

struct StartView: View {
    let onStart: () -> Void

    @State private var confirmedAge = false

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            VStack(spacing: 8) {
                Text("MANTIS")
                    .font(.system(size: 56, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .kerning(4)

                Text("higher or lower. get out the door.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.6))
            }

            Text("The drinking game for the taxi waiting outside. Go solo and rack up a high score against the deck, or drag your mates in. Cross the road safely with a shot at the halfway point — chicken out and take your chances, and traffic sends you right back to the start. Playing with others? Whoever's still stuck when the deck runs out gets a mystery forfeit, mixed up by everyone else.")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.55))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)

            Spacer()

            Toggle(isOn: $confirmedAge) {
                Text("I'm of legal drinking age where I am")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.75))
            }
            .toggleStyle(.switch)
            .tint(.green)
            .padding(.horizontal, 40)

            Button(action: onStart) {
                Text("START GAME")
                    .font(.headline)
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(confirmedAge ? Color.green : Color.gray)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .disabled(!confirmedAge)
            .padding(.horizontal, 32)

            Text("Please drink responsibly.")
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.35))
                .padding(.bottom, 24)
        }
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        StartView(onStart: {})
    }
}
