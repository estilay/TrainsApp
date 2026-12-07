import Foundation

struct Story: Identifiable, Hashable {
    let id = UUID()
    let imageName: String
    let title: String
    let description: String
    var isViewed: Bool
}

extension Array where Element == Story {
    func sortedForDisplayStories() -> [Story] {
        filter { !$0.isViewed } + filter { $0.isViewed }
    }
}
