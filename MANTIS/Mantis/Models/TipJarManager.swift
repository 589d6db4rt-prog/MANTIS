import StoreKit

/// Handles the optional "buy us a shot" tip jar purchase.
///
/// SETUP REQUIRED before this works:
/// 1. In App Store Connect → your app → In-App Purchases, create a
///    **Consumable** product with this exact Product ID (or change the
///    constant below to match whatever you choose) and set its price
///    (e.g. the ~$0.49-$0.50 tier).
/// 2. For local testing without App Store Connect, add a StoreKit
///    Configuration file in Xcode (File → New → File → StoreKit
///    Configuration), add a Consumable product with the same ID there,
///    then attach it in your scheme: Edit Scheme → Run → Options →
///    StoreKit Configuration.
@MainActor
final class TipJarManager: ObservableObject {

    // Replace with your own reverse-DNS product ID from App Store Connect.
    static let tipProductID = "com.yourcompany.mantis.tip_shot"

    enum PurchaseState: Equatable {
        case idle
        case loading
        case purchasing
        case thankYou
        case failed(String)
    }

    @Published var product: Product?
    @Published var state: PurchaseState = .idle

    func loadProductIfNeeded() async {
        guard product == nil else { return }
        state = .loading
        do {
            let products = try await Product.products(for: [Self.tipProductID])
            product = products.first
            state = .idle
        } catch {
            state = .failed("Couldn't reach the store right now.")
        }
    }

    func purchase() async {
        guard let product else { return }
        state = .purchasing
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                switch verification {
                case .verified(let transaction):
                    await transaction.finish()
                    state = .thankYou
                case .unverified:
                    state = .failed("Purchase couldn't be verified.")
                }
            case .userCancelled:
                state = .idle
            case .pending:
                state = .idle
            @unknown default:
                state = .idle
            }
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
