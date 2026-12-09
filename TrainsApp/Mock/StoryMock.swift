import SwiftUI

enum StoryImages {
    static let all: [String] = (1...17).map { "story \($0)" }
}

enum StoryMock {
    static var stories: [Story] {
        StoryImages.all.enumerated().map { index, name in
            Story(
                imageName: name,
                title: "Story \(index)",
                description: "Text\(index + 1) Text\(index + 1) Text\(index + 1) Text\(index + 1)",
                isViewed: index < 3
            )
        }
    }
}
