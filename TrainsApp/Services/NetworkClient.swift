import Foundation
import OpenAPIURLSession
import OpenAPIRuntime

// MARK: - Typealiases
typealias AllStations = Components.Schemas.AllStationsResponse
typealias Segments = Components.Schemas.Segments
typealias CarrierResponse = Components.Schemas.CarrierResponse
typealias CopyrightResponse = Components.Schemas.CopyrightResponse
typealias NearestCityResponse = Components.Schemas.NearestCityResponse
typealias NearestStations = Components.Schemas.Stations
typealias ThreadStationsResponse = Components.Schemas.ThreadStationsResponse
typealias ScheduleResponse = Components.Schemas.ScheduleResponse

// MARK: - NetworkClient
actor NetworkClient {
    static let shared = NetworkClient()

    private let client: Client
    private let apikey: String

    init(
        client: Client = APIConfig.client,
        apikey: String = APIConfig.apiKey
    ) {
        self.client = client
        self.apikey = apikey
    }

    // MARK: - All stations
    func getAllStations() async throws -> AllStations {
        let response = try await client.getAllStations(query: .init(apikey: apikey))
        let responseBody = try response.ok.body.html
        let limit = 50 * 1024 * 1024 // 50 MB
        let fullData = try await Data(collecting: responseBody, upTo: limit)
        return try JSONDecoder().decode(AllStations.self, from: fullData)
    }

    // MARK: - Schedule between stations
    func getScheduleBetweenStations(
        from: String,
        to: String,
        date: String?,
        transportTypes: String?,
        limit: Int?,
        offset: Int?,
        transfers: Bool?
    ) async throws -> Segments {
        let response = try await client.getScheduleBetweenStations(query: .init(
            apikey: apikey,
            from: from,
            to: to,
            date: date,
            transport_types: transportTypes,
            offset: offset,
            limit: limit,
            transfers: transfers
        ))
        return try response.ok.body.json
    }

    // MARK: - Carrier info
    func getCarrierInfo(
        code: String,
        system: String?
    ) async throws -> CarrierResponse {
        let response = try await client.getCarrierInfo(query: .init(
            apikey: apikey,
            code: code,
            system: system
        ))
        return try response.ok.body.json
    }

    // MARK: - Copyright
    func getCopyright() async throws -> CopyrightResponse {
        let response = try await client.getCopyright(query: .init(apikey: apikey))
        return try response.ok.body.json
    }

    // MARK: - Nearest city
    func getNearestCity(
        lat: Double,
        lng: Double,
        distance: Int?
    ) async throws -> NearestCityResponse {
        let response = try await client.getNearestCity(query: .init(
            apikey: apikey,
            lat: lat,
            lng: lng,
            distance: distance
        ))
        return try response.ok.body.json
    }

    // MARK: - Nearest stations
    func getNearestStations(
        lat: Double,
        lng: Double,
        distance: Int
    ) async throws -> NearestStations {
        let response = try await client.getNearestStations(query: .init(
            apikey: apikey,
            lat: lat,
            lng: lng,
            distance: distance
        ))
        return try response.ok.body.json
    }

    // MARK: - Route stations
    func getRouteStations(
        uid: String,
        from: String?,
        to: String?,
        date: String?,
        showSystems: String?
    ) async throws -> ThreadStationsResponse {
        let response = try await client.getRouteStations(query: .init(
            apikey: apikey,
            uid: uid,
            from: from,
            to: to,
            date: date,
            show_systems: showSystems
        ))
        return try response.ok.body.json
    }

    // MARK: - Station schedule
    func getStationSchedule(
        station: String,
        date: String?,
        transportTypes: String?,
        event: String?,
        direction: String?,
        system: String?
    ) async throws -> ScheduleResponse {
        let response = try await client.getStationSchedule(query: .init(
            apikey: apikey,
            station: station,
            date: date,
            transport_types: transportTypes,
            event: event,
            direction: direction,
            system: system
        ))
        return try response.ok.body.json
    }
}
