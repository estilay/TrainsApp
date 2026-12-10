import SwiftUI

struct CarrierInfoView: View {
    @StateObject private var viewModel: CarrierInfoViewModel
    
    init(route: CarrierInfoRoute) {
        _viewModel = StateObject(wrappedValue: CarrierInfoViewModel(route: route))
    }
    
    var body: some View {
        ZStack {
            Color.whiteDayNight.ignoresSafeArea()
            
            switch viewModel.state {
            case .loading:
                SpinnerProgressView()
                
            case .success:
                VStack(alignment: .leading, spacing: 16) {
                    logoBlock
                        .padding(.horizontal, 16)
                    
                    Text(viewModel.displayTitle)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(.blackDayNight)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 16)
                    
                    contactsBlock
                        .padding(.horizontal, 16)
                    
                    Spacer()
                }
                .padding(.top, 16)
                .frame(maxWidth: .infinity, alignment: .leading)
                
            case .failure(let error):
                ErrorStateView(error: error) {
                    Task { await viewModel.loadCarrier(force: true) }
                }
            }
        }
        .navigationTitle("Информация о перевозчике")
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.loadCarrier() }
    }
    
    // MARK: - Logo
    private var logoBlock: some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: 104)
            .overlay {
                AsyncImage(url: viewModel.logoURL) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFill()
                    } else {
                        placeholderLogo
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .contentShape(RoundedRectangle(cornerRadius: 24))
    }
    
    private var placeholderLogo: some View {
        Image(.brandIcon)
            .resizable()
            .scaledToFit()
            .padding(12)
    }
    
    // MARK: - Contacts
    private var contactsBlock: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let email = viewModel.email {
                VStack(alignment: .leading, spacing: 4) {
                    Text("E-mail")
                        .font(.system(size: 17, weight: .regular))
                        .foregroundStyle(.blackDayNight)
                    
                    if let url = viewModel.emailURL {
                        Link(destination: url) {
                            Text(email)
                                .font(.system(size: 12, weight: .regular))
                                .foregroundStyle(.blueUniversal)
                                .multilineTextAlignment(.leading)
                        }
                    } else {
                        Text(email)
                            .font(.system(size: 12, weight: .regular))
                            .foregroundStyle(.blackDayNight)
                    }
                }
            }
            
            if let phone = viewModel.phone {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Телефон")
                        .font(.system(size: 17, weight: .regular))
                        .foregroundStyle(.blackDayNight)
                    
                    if let url = viewModel.phoneURL {
                        Link(destination: url) {
                            Text(phone)
                                .font(.system(size: 12, weight: .regular))
                                .foregroundStyle(.blueUniversal)
                                .multilineTextAlignment(.leading)
                        }
                    } else {
                        Text(phone)
                            .font(.system(size: 12, weight: .regular))
                            .foregroundStyle(.blackDayNight)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    NavigationStack {
        CarrierInfoView(
            route: CarrierInfoRoute(
                carrierCode: "123",
                carrierSystem: nil,
                carrierName: "Аэрофлот",
                carrierLogoURL: nil
            )
        )
    }
}
