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
    @State private var from = ""
    @State private var to = ""
    @State private var fromCode = ""
    @State private var toCode = ""
    
    @State private var path = NavigationPath()
    @State private var cities: [CityModel] = []
    @State private var error: AppError?

    @State private var stories: [Story] = StoryMock.stories
    @State private var openedStory: StoryIDWrapper? = nil
    
    enum PickField: Hashable {
        case from
        case to
    }
    
    private var isReadyToSearch: Bool {
        !fromCode.isEmpty && !toCode.isEmpty && fromCode != toCode
    }
    
    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                Color.whiteDayNight.ignoresSafeArea()
                if let error {
                    ErrorStateView(error: error) {
                        Task { await loadCities(force: true) }
                    }
                } else {
                    VStack(spacing: 0) {
                        StoriesRowView(stories: stories) { story in
                            openedStory = StoryIDWrapper(
                                storyID: story.id,
                                payload: makeStoriesPayload(for: story)
                            )
                        }

                        DirectionPickerView(
                            from: $from,
                            to: $to,
                            onSelectFrom: { path.append(PickField.from) },
                            onSelectTo: { path.append(PickField.to) }
                        )
                        .padding(.top, 44)
                        .padding(.horizontal)
                        
                        if isReadyToSearch {
                            SearchButtonView {
                                path.append(RoutesListRoute(
                                    from: from,
                                    to: to,
                                    fromCode: fromCode,
                                    toCode: toCode
                                ))
                            }
                            .padding(.top, 16)
                            .padding(.horizontal)
                        }
                        Spacer(minLength: 0)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                }
            }
            .navigationDestination(for: PickField.self) { field in
                CityPickerView(cities: $cities) { city in
                    path.append(StationRoute(field: field, city: city))
                }
                .toolbar(.hidden, for: .tabBar)
            }
            .navigationDestination(for: StationRoute.self) { route in
                StationPickerView(
                    cityTitle: route.city.title,
                    stations: route.city.stations
                ) { station in
                    let title = "\(route.city.title) (\(station.title))"
                    
                    var transaction = Transaction()
                    transaction.disablesAnimations = true
                    withTransaction(transaction) {
                        path = NavigationPath()
                    }
                    
                    switch route.field {
                    case .from:
                        from = title
                        fromCode = station.yandexCode ?? ""
                    case .to:
                        to = title
                        toCode = station.yandexCode ?? ""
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
        .task { await loadCities() }
        .fullScreenCover(item: $openedStory) { wrapper in
            StoriesScreen(
                stories: wrapper.payload,
                initialStoryID: wrapper.storyID,
                onClose: { viewedIDs in
                    for i in stories.indices where viewedIDs.contains(stories[i].id) {
                        stories[i].isViewed = true
                    }
                    openedStory = nil
                }
            )
        }
    }

    // MARK: - Stories payload
    private func makeStoriesPayload(for story: Story) -> [Story] {
        if story.isViewed {
            return stories.sortedForDisplayStories()
        } else {
            return stories.filter { !$0.isViewed }
        }
    }

    // MARK: - Cities
    private func loadCities(force: Bool = false) async {
        guard force || cities.isEmpty else { return }
        do {
            let response = try await APIConfig.allStationsService.getAllStations()
            cities = response.toCities()
            error = nil
        } catch {
            self.error = AppError.from(error)
            print("error:", error)
        }
    }
}

#Preview {
    HomeView()
}
