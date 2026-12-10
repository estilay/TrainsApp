import SwiftUI
import Combine

@MainActor
final class StoriesViewModel: ObservableObject {
    @Published private(set) var stories: [Story]

    init(stories: [Story]) {
        self.stories = stories
    }

    var displayStories: [Story] {
        stories.sortedForDisplayStories()
    }

    func update(stories: [Story]) {
        guard stories != self.stories else { return }
        self.stories = stories
    }
}
