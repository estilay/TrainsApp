import OpenAPIURLSession
import OpenAPIRuntime

typealias Segments = Components.Schemas.Segments

protocol SearchServiceProtocol: Sendable {
    func getScheduleBetweenStations(
        from: String,
        to: String,
        date: String?,
        transportTypes: String?,
        limit: Int?,
        offset: Int?,
        transfers: Bool?
    ) async throws -> Segments
}

// MARK: - SearchService
@MainActor
final class SearchService: SearchServiceProtocol {
    // MARK: - Properties
    private let client: Client
    private let apikey: String
    
    init(client: Client, apikey: String) {
        self.client = client
        self.apikey = apikey
    }
    
    // MARK: - Public Methods
    func getScheduleBetweenStations(
        from: String,
        to: String,
        date: String? = nil,
        transportTypes: String? = nil,
        limit: Int? = nil,
        offset: Int? = nil,
        transfers: Bool? = nil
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
}
