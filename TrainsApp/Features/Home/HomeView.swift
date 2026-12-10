import SwiftUI

struct StationRoute: Hashable {
    let field: HomeView.PickField
    let city: CityModel
}

struct RoutesListRoute: Hashable {
    let from: String
    let to: String
    let fromCode: String
    let toCode: String
}

struct CarrierInfoRoute: Hashable {
    let carrierCode: String
    let carrierSystem: String?
    let carrierName: String
    let carrierLogoURL: URL?
}

struct StoryIDWrapper: Identifiable {
    let id = UUID()
    let storyID: UUID
    let payload: [Story]

    init(storyID: UUID, payload: [Story]) {
        self.storyID = storyID
        self.payload = payload
    }
}

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()

    @State private var path = NavigationPath()
    @State private var openedStory: StoryIDWrapper?

    enum PickField: Hashable {
        case from
        case to
    }

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                Color.whiteDayNight.ignoresSafeArea()

                if let error = viewModel.error {
                    ErrorStateView(error: error) {
                        Task { await viewModel.loadCities(force: true) }
                    }
                } else {
                    content
                }
            }
            .navigationDestination(for: PickField.self) { field in
                CityPickerView(cities: viewModel.cities) { city in
                    path.append(StationRoute(field: field, city: city))
                }
                .toolbar(.hidden, for: .tabBar)
            }
            .navigationDestination(for: StationRoute.self) { route in
                StationPickerView(
                    cityTitle: route.city.title,
                    stations: route.city.stations
                ) { station in
                    viewModel.selectStation(station, for: route.field, city: route.city)

                    var transaction = Transaction()
                    transaction.disablesAnimations = true
                    withTransaction(transaction) {
                        path = NavigationPath()
                    }
                }
                .toolbar(.hidden, for: .tabBar)
            }
            .navigationDestination(for: RoutesListRoute.self) { route in
                RoutesListView(
                    from: route.from,
                    to: route.to,
                    fromCode: route.fromCode,
                    toCode: route.toCode
                )
                .toolbar(.hidden, for: .tabBar)
            }
            .navigationDestination(for: CarrierInfoRoute.self) { route in
                CarrierInfoView(route: route)
                    .toolbar(.hidden, for: .tabBar)
            }
        }
        .task { await viewModel.loadCities() }
        .fullScreenCover(item: $openedStory) { wrapper in
            StoriesScreen(
                stories: wrapper.payload,
                initialStoryID: wrapper.storyID,
                onClose: { viewedIDs in
                    viewModel.markStoriesViewed(viewedIDs)
                    openedStory = nil
                }
            )
        }
    }

    // MARK: - Content
    private var content: some View {
        VStack(spacing: 0) {
            StoriesRowView(stories: viewModel.stories) { story in
                openedStory = StoryIDWrapper(
                    storyID: story.id,
                    payload: viewModel.makeStoriesPayload(for: story)
                )
            }

            DirectionPickerView(
                from: $viewModel.from,
                to: $viewModel.to,
                onSwap: { viewModel.swapDirections() },
                onSelectFrom: { path.append(PickField.from) },
                onSelectTo: { path.append(PickField.to) }
            )
            .padding(.top, 44)
            .padding(.horizontal)

            if viewModel.isReadyToSearch, let route = viewModel.routesListRoute {
                SearchButtonView {
                    path.append(route)
                }
                .padding(.top, 16)
                .padding(.horizontal)
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

#Preview {
    HomeView()
}
