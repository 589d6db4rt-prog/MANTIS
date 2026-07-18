import SwiftUI

struct CrossTheRoadOverlay: View {
    let isSolo: Bool
    let exemptPlayerName: String?
    let onConfirm: () -> Void
    let onDecline: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.85).ignoresSafeArea()

            VStack(spacing: 20) {
                Text("🚦")
                    .font(.system(size: 56))

                Text("Cross the road?")
                    .font(.title.bold())
                    .foregroundStyle(.white)

                RoadView()
                    .padding(.horizontal, 44)

                Text(isSolo
                     ? "Take a shot to save your progress at card 5."
                     : "Everyone takes a shot to save progress at card 5.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.7))
                    .padding(.horizontal, 32)

                if let exemptPlayerName {
                    Text("🏆 \(exemptPlayerName) is exempt — last round's MVP.")
                        .font(.caption.bold())
                        .foregroundStyle(.green)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }

                Button(action: onConfirm) {
                    Text("SHOT TAKEN — CONTINUE")
                        .font(.headline)
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color.yellow)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(.horizontal, 40)
                .padding(.top, 8)

                Button(action: onDecline) {
                    Text("DO NOT PRESS UNLESS YOU'RE A COWARD")
                        .font(.caption.bold())
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.red)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(.horizontal, 40)

                Text("One-time offer — decline and there's no second chance.")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.4))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 24)
            }
        }
    }
}

#Preview {
    CrossTheRoadOverlay(isSolo: false, exemptPlayerName: "Sam", onConfirm: {}, onDecline: {})
}
