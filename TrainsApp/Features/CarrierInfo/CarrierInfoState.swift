import Foundation

enum CarrierInfoState {
    case loading
    case success(CarrierResponse)
    case failure(AppError)
}
