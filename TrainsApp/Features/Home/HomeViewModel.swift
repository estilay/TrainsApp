import SwiftUI
import Combine

@MainActor
final class HomeViewModel: ObservableObject {
    // MARK: - Published State
    @Published private(set) var cities: [CityModel] = []
    @Published private(set) var isLoadingCities: Bool = false
    @Published private(set) var error: AppError?

    @Published var from: String = ""
    @Published var to: String = ""
    @Published private(set) var fromCode: String = ""
    @Published private(set) var toCode: String = ""

    @Published private(set) var stories: [Story] = StoryMock.stories

    // MARK: - Dependencies
    private let service: AllStationsServiceProtocol

    // MARK: - Init
    init(service: AllStationsServiceProtocol = APIConfig.allStationsService) {
        self.service = service
    }

    // MARK: - Derived
    var isReadyToSearch: Bool {
        !fromCode.isEmpty && !toCode.isEmpty && fromCode != toCode
    }

    var routesListRoute: RoutesListRoute? {
        guard isReadyToSearch else { return nil }
        return RoutesListRoute(
            from: from,
            to: to,
            fromCode: fromCode,
            toCode: toCode
        )
    }

    // MARK: - Cities
    func loadCities(force: Bool = false) async {
        guard force || cities.isEmpty else { return }

        isLoadingCities = true
        error = nil
        defer { isLoadingCities = false }

        do {
            let response = try await service.getAllStations()
            cities = response.toCities()
        } catch is CancellationError {
        } catch {
            self.error = AppError.from(error)
            print("cities error:", error)
        }
    }

    // MARK: - Direction
    func swapDirections() {
        (from, to) = (to, from)
        (fromCode, toCode) = (toCode, fromCode)
    }

    func selectStation(_ station: StationModel, for field: HomeView.PickField, city: CityModel) {
        let title = "\(city.title) (\(station.title))"
        let code = station.yandexCode ?? ""

        switch field {
        case .from:
            from = title
            fromCode = code
        case .to:
            to = title
            toCode = code
        }
    }

    // MARK: - Stories
    func makeStoriesPayload(for story: Story) -> [Story] {
        if story.isViewed {
            return stories.sortedForDisplayStories()
        } else {
            return stories.filter { !$0.isViewed }
        }
    }

    func markStoriesViewed(_ ids: Set<UUID>) {
        guard !ids.isEmpty else { return }
        stories = stories.map { story in
            guard ids.contains(story.id) else { return story }
            var updated = story
            updated.isViewed = true
            return updated
        }
    }
}
