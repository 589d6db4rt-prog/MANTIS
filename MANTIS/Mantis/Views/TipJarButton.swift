import SwiftUI

struct TipJarButton: View {
    @StateObject private var manager = TipJarManager()

    var body: some View {
        Group {
            switch manager.state {
            case .thankYou:
                Text("🥃 Cheers — thanks for the shot!")
                    .font(.caption.bold())
                    .foregroundStyle(.green)

            case .failed(let message):
                VStack(spacing: 4) {
                    Text(message)
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.5))
                    retryButton
                }

            default:
                Button {
                    Task {
                        await manager.loadProductIfNeeded()
                        await manager.purchase()
                    }
                } label: {
                    HStack(spacing: 6) {
                        if manager.state == .purchasing || manager.state == .loading {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text("🥃 Buy us a shot")
                        }
                        if let price = manager.product?.displayPrice {
                            Text("· \(price)")
                        } else if manager.state != .purchasing && manager.state != .loading {
                            Text("· $0.50")
                        }
                    }
                    .font(.caption.bold())
                    .foregroundStyle(.white.opacity(0.8))
                    .padding(.vertical, 10)
                    .padding(.horizontal, 16)
                    .background(Color.white.opacity(0.08))
                    .clipShape(Capsule())
                }
                .disabled(manager.state == .purchasing || manager.state == .loading)
            }
        }
        .task {
            await manager.loadProductIfNeeded()
        }
    }

    private var retryButton: some View {
        Button("Try again") {
            manager.state = .idle
        }
        .font(.caption2.bold())
        .foregroundStyle(.white.opacity(0.6))
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        TipJarButton()
    }
}
