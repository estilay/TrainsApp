import Foundation

struct RouteDisplayModel: Identifiable, Hashable, Sendable {
    let id: String
    let carrierName: String
    let carrierLogoURL: URL?
    let transferInfo: String?
    let departureTime: String
    let arrivalTime: String
    let duration: String
    let dateText: String
    let carrierCode: String?
    let carrierSystem: String?
}
