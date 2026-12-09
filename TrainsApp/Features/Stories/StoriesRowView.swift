import SwiftUI

struct StoriesRowView: View {
    @StateObject private var viewModel: StoriesViewModel
    let stories: [Story]
    let onTap: (Story) -> Void

    private let cardWidth: CGFloat = 92
    private let cardHeight: CGFloat = 140
    private let cardCornerRadius: CGFloat = 16
    private let cardBorderWidth: CGFloat = 4
    
    init(stories: [Story], onTap: @escaping (Story) -> Void) {
        self.stories = stories
        _viewModel = StateObject(wrappedValue: StoriesViewModel(stories: stories))
        self.onTap = onTap
    }
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(viewModel.displayStories) { story in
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
        .onChange(of: stories) { _, newValue in
            viewModel.update(stories: newValue)
        }
        .onAppear {
            viewModel.update(stories: stories)
        }
    }
}
