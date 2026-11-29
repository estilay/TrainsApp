import SwiftUI

struct StoriesRowView: View {
    let stories: [Story]
    let onTap: (Story) -> Void

    private let cardWidth: CGFloat = 92
    private let cardHeight: CGFloat = 140
    private let cardCornerRadius: CGFloat = 16
    private let cardBorderWidth: CGFloat = 4

    private var displayStories: [Story] { stories.sortedForDisplayStories() }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(displayStories) { story in
                    Button {
                        onTap(story)
                    } label: {
                        StoryPreview(
                            story: story,
                            width: cardWidth,
                            height: cardHeight,
                            cornerRadius: cardCornerRadius,
                            borderWidth: cardBorderWidth
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
    }
}
