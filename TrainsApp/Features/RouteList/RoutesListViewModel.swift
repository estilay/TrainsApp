import SwiftUI
import Combine

@MainActor
final class RoutesListViewModel: ObservableObject {
    // MARK: - Published State
    @Published private(set) var allRoutes: [RouteDisplayModel] = []
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var error: AppError?

    @Published var isMorningSelected = false
    @Published var isDaySelected = false
    @Published var isEveningSelected = false
    @Published var isNightSelected = false
    @Published var showTransfers = false

    // MARK: - Dependencies
    private let from: String
    private let to: String
    private let fromCode: String
    private let toCode: String
    private let service: SearchServiceProtocol

    // MARK: - Init
    init(
        from: String,
        to: String,
        fromCode: String,
        toCode: String,
        service: SearchServiceProtocol = APIConfig.searchService
    ) {
        self.from = from
        self.to = to
        self.fromCode = fromCode
        self.toCode = toCode
        self.service = service
    }

    // MARK: - Derived
    var title: String { "\(from) → \(to)" }

    var hasActiveFilters: Bool {
        isMorningSelected
            || isDaySelected
            || isEveningSelected
            || isNightSelected
            || showTransfers
    }

    var routes: [RouteDisplayModel] {
        allRoutes.filter { matchesTime($0) && matchesTransfers($0) }
    }

    // MARK: - Loading
    func loadRoutes(force: Bool = false) async {
        guard force || allRoutes.isEmpty else { return }

        isLoading = true
        error = nil
        defer { isLoading = false }

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        var all: [RouteDisplayModel] = []

        for offset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: today) else {
                continue
            }
            do {
                let segments = try await service.getScheduleBetweenStations(
                    from: fromCode,
                    to: toCode,
                    date: DateFormatter.apiDate.string(from: day),
                    transportTypes: nil,
                    limit: 100,
                    offset: nil,
                    transfers: true
                )
                all.append(contentsOf: segments.toDisplayModels(on: day))
            } catch is CancellationError {
                return
            } catch {
                self.error = AppError.from(error)
                return
            }
        }

        allRoutes = all
    }

    // MARK: - Private
    private func matchesTime(_ route: RouteDisplayModel) -> Bool {
        let anyTimeSelected = isMorningSelected
            || isDaySelected
            || isEveningSelected
            || isNightSelected
        guard anyTimeSelected else { return true }

        let hour = Int(route.departureTime.prefix(2)) ?? 0
        return (isMorningSelected && (6..<12).contains(hour))
            || (isDaySelected && (12..<18).contains(hour))
            || (isEveningSelected && (hour >= 18 || hour == 0))
            || (isNightSelected && (0..<6).contains(hour))
    }

    private func matchesTransfers(_ route: RouteDisplayModel) -> Bool {
        if showTransfers { return true }
        return route.transferInfo == nil || route.transferInfo?.isEmpty == true
    }
}
