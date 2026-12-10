import SwiftUI

struct RoutesListView: View {
    @StateObject private var viewModel: RoutesListViewModel

    init(from: String, to: String, fromCode: String, toCode: String) {
        _viewModel = StateObject(
            wrappedValue: RoutesListViewModel(
                from: from,
                to: to,
                fromCode: fromCode,
                toCode: toCode
            )
        )
    }

    var body: some View {
        ZStack {
            Color.whiteDayNight.ignoresSafeArea()

            if viewModel.isLoading {
                SpinnerProgressView()
            } else if let error = viewModel.error {
                ErrorStateView(error: error) {
                    Task { await viewModel.loadRoutes(force: true) }
                }
            } else {
                content
            }

            VStack {
                Spacer()
                NavigationLink {
                    FilterView(
                        isMorningSelected: $viewModel.isMorningSelected,
                        isDaySelected: $viewModel.isDaySelected,
                        isEveningSelected: $viewModel.isEveningSelected,
                        isNightSelected: $viewModel.isNightSelected,
                        showTransfers: $viewModel.showTransfers
                    )
                } label: {
                    FilterButtonView(isActive: viewModel.hasActiveFilters)
                }
            }
        }
        .task { await viewModel.loadRoutes() }
    }

    // MARK: - Content
    private var content: some View {
        VStack(spacing: 16) {
            Text(viewModel.title)
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Color.blackDayNight)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.top, 16)

            if viewModel.routes.isEmpty {
                Spacer()
                Text("Вариантов нет")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.blackDayNight)
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(viewModel.routes) { route in
                            routeRow(route)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 84)
                }
                .scrollIndicators(.hidden)
            }
        }
    }

    @ViewBuilder
    private func routeRow(_ route: RouteDisplayModel) -> some View {
        let canOpenCarrier = !(route.carrierCode?.isEmpty ?? true)

        if canOpenCarrier {
            NavigationLink(value: CarrierInfoRoute(
                carrierCode: route.carrierCode ?? "",
                carrierSystem: route.carrierSystem,
                carrierName: route.carrierName,
                carrierLogoURL: route.carrierLogoURL
            )) {
                RouteCardView(route: route)
            }
            .buttonStyle(.plain)
        } else {
            RouteCardView(route: route)
        }
    }
}

#Preview {
    NavigationStack {
        RoutesListView(
            from: "Москва",
            to: "Санкт-Петербург",
            fromCode: "c213",
            toCode: "c2"
        )
    }
}
