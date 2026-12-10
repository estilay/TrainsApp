import Foundation
import OpenAPIURLSession
import OpenAPIRuntime

extension AllStations {
    func toCities() -> [CityModel] {
        let allCountries: [Components.Schemas.Country] = countries ?? []
        
        let allRegions: [Components.Schemas.Region] = allCountries
            .flatMap { $0.regions ?? [] }
        
        let allSettlements: [Components.Schemas.Settlement] = allRegions
            .flatMap { $0.settlements ?? [] }
        
        let cities: [CityModel] = allSettlements.compactMap { settlement in
            guard let title = settlement.title, !title.isEmpty else { return nil }
            
            let stations: [StationModel] = (settlement.stations ?? []).compactMap { station in
                guard let stationTitle = station.title, !stationTitle.isEmpty else { return nil }
                return StationModel(
                    title: stationTitle,
                    yandexCode: station.codes?.yandex_code
                )
            }
            
            return CityModel(
                title: title,
                yandexCode: settlement.codes?.yandex_code,
                stations: stations
            )
        }
        
        return cities.sorted {
            $0.title.localizedCompare($1.title) == .orderedAscending
        }
    }
}
