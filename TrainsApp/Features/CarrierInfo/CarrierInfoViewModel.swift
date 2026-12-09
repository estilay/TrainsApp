import SwiftUI
import Combine

@MainActor
final class CarrierInfoViewModel: ObservableObject {
    // MARK: - Published State
    @Published private(set) var carrier: CarrierResponse?
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var error: AppError?

    // MARK: - Dependencies
    private let route: CarrierInfoRoute
    private let service: CarrierInfoServiceProtocol

    // MARK: - Init
    init(
        route: CarrierInfoRoute,
        service: CarrierInfoServiceProtocol = APIConfig.carrierInfoService
    ) {
        self.route = route
        self.service = service
    }

    // MARK: - Loading
    func loadCarrier(force: Bool = false) async {
        guard force || carrier == nil else { return }
        guard !route.carrierCode.isEmpty else { return }

        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            carrier = try await service.getCarrierInfo(
                code: route.carrierCode,
                system: route.carrierSystem
            )
        } catch is CancellationError {
        } catch {
            self.error = AppError.from(error)
            print("carrier error:", error)
        }
    }

    // MARK: - Derived: Title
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
