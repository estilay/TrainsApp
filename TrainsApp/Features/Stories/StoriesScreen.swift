import SwiftUI
import Combine

struct StoriesScreen: View {
    let stories: [Story]
    let initialStoryID: UUID
    let onClose: (Set<UUID>) -> Void
    
    @State private var storyIndex: Int
    @State private var progress: CGFloat = 0
    @State private var didAutoClose = false
    @State private var viewedIDs: Set<UUID> = []
    
    private let storyDuration: TimeInterval = 5
    private let tick: TimeInterval = 0.02
    private let timer = Timer.publish(every: 0.02, on: .main, in: .common).autoconnect()
    
    init(stories: [Story], initialStoryID: UUID, onClose: @escaping (Set<UUID>) -> Void) {
        self.stories = stories
        self.initialStoryID = initialStoryID
        self.onClose = onClose
        let index = stories.firstIndex(where: { $0.id == initialStoryID }) ?? 0
        _storyIndex = State(initialValue: max(0, index))
    }
    
    private var currentStory: Story? {
        guard stories.indices.contains(storyIndex) else { return nil }
        return stories[storyIndex]
    }
    
    var body: some View {
        ZStack {
            backgroundView
                .ignoresSafeArea()
            
            if let story = currentStory {
                StoryView(story: story)
                    .id(story.id)
            }
            
            HStack(spacing: 0) {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture { goPrevious() }
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture { goNext() }
            }
            .ignoresSafeArea()
            
            VStack(spacing: 8) {
                ProgressBarsView(
                    count: stories.count,
                    currentIndex: storyIndex,
                    progress: progress
                )
                .padding(.horizontal, 12)
                
                HStack {
                    Spacer()
                    CloseButton(action: close)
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
                    if value.translation.width < -50 { goNext() }
                    else if value.translation.width > 50 { goPrevious() }
                }
        )
        .onReceive(timer) { _ in
            guard currentStory != nil else { return }
            let step = CGFloat(tick / storyDuration)
            if progress + step >= 1 {
                progress = 1
                goNext()
            } else {
                progress += step
            }
        }
        .onChange(of: storyIndex) { _, _ in progress = 0 }
        .onAppear { markCurrentViewed() }
    }
    
    @ViewBuilder
    private var backgroundView: some View {
        if let story = currentStory {
            Image(story.imageName)
                .resizable()
                .scaledToFill()
        } else {
            Color.black
        }
    }
    
    private func markCurrentViewed() {
        guard let story = currentStory else { return }
        viewedIDs.insert(story.id)
    }
    
    private func goNext() {
        guard storyIndex < stories.count else { return }
        markCurrentViewed()
        
        if storyIndex < stories.count - 1 {
            storyIndex += 1
            markCurrentViewed()
        } else {
            autoClose()
        }
    }
    
    private func goPrevious() {
        guard storyIndex > 0 else { return }
        storyIndex -= 1
        markCurrentViewed()
    }
    
    private func close() {
        progress = 0
        onClose(viewedIDs)
    }
    
    private func autoClose() {
        guard !didAutoClose else { return }
        didAutoClose = true
        close()
    }
}
