import SwiftUI
import Combine

@MainActor
final class CarrierInfoViewModel: ObservableObject {
    // MARK: - Published State
    @Published private(set) var state: CarrierInfoState = .loading

    // MARK: - Dependencies
    private let route: CarrierInfoRoute
    private let network: NetworkClient

    // MARK: - Init
    init(
        route: CarrierInfoRoute,
        network: NetworkClient = .shared
    ) {
        self.route = route
        self.network = network
    }

    // MARK: - Loading
    func loadCarrier(force: Bool = false) async {
        if case .success = state, !force {
            return
        }

        state = .loading

        do {
            let carrier = try await network.getCarrierInfo(
                code: route.carrierCode,
                system: route.carrierSystem
            )
            try Task.checkCancellation()
            state = .success(carrier)
        } catch is CancellationError {
        } catch {
            state = .failure(AppError.from(error))
            print("carrier error:", error)
        }
    }

    // MARK: - Derived
    private var carrier: CarrierResponse? {
        if case .success(let carrier) = state { return carrier }
        return nil
    }

    var displayTitle: String {
        carrier?.carrier?.title ?? route.carrierName
    }

    // MARK: - Derived: Logo
    var logoURL: URL? {
        if let apiLogo = carrier?.carrier?.logo,
           let url = URL(string: apiLogo) {
            return url
        }
        return route.carrierLogoURL
    }

    // MARK: - Derived: Email
    var email: String? {
        guard let email = carrier?.carrier?.email, !email.isEmpty else { return nil }
        return email
    }

    var emailURL: URL? {
        guard let email else { return nil }
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return URL(string: "mailto:\(trimmed)")
    }

    // MARK: - Derived: Phone
    var phone: String? {
        guard let phone = carrier?.carrier?.phone, !phone.isEmpty else { return nil }
        return phone
    }

    var phoneURL: URL? {
        guard let phone else { return nil }
        let cleaned = phone.filter { $0.isNumber || $0 == "+" }
        guard !cleaned.isEmpty else { return nil }
        return URL(string: "tel:\(cleaned)")
    }
}
