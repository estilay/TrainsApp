import SwiftUI

struct StoriesScreen: View {
    @StateObject private var viewModel: StoriesScreenViewModel
    let onClose: (Set<UUID>) -> Void

    init(
        stories: [Story],
        initialStoryID: UUID,
        onClose: @escaping (Set<UUID>) -> Void
    ) {
        _viewModel = StateObject(
            wrappedValue: StoriesScreenViewModel(stories: stories, initialStoryID: initialStoryID)
        )
        self.onClose = onClose
    }

    var body: some View {
        ZStack {
            backgroundView
                .ignoresSafeArea()

            if let story = viewModel.currentStory {
                StoryView(story: story)
                    .id(story.id)
            }
            
            HStack(spacing: 0) {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture { viewModel.goPrevious() }
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture { viewModel.goNext() }
            }
            .ignoresSafeArea()
            
            VStack(spacing: 8) {
                ProgressBarsView(
                    count: viewModel.stories.count,
                    currentIndex: viewModel.storyIndex,
                    progress: viewModel.progress
                )
                .padding(.horizontal, 12)
                
                HStack {
                    Spacer()
                    CloseButton(action: viewModel.close)
                }
                .padding(.trailing, 12)
                
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .padding(.top, 8)
        }
        .gesture(
            DragGesture(minimumDistance: 30)
                .onEnded { value in
                    if value.translation.width < -50 { viewModel.goNext() }
                    else if value.translation.width > 50 { viewModel.goPrevious() }
                }
        )
        .onAppear {
            viewModel.setOnClose(onClose)
            viewModel.onAppear()
        }
        .onDisappear { viewModel.onDisappear() }
    }
    
    @ViewBuilder
    private var backgroundView: some View {
        if let story = viewModel.currentStory {
            Image(story.imageName)
                .resizable()
                .scaledToFill()
        } else {
            Color.black
        }
    }
}
