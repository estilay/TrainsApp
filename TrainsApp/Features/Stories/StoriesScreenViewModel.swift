import SwiftUI
import Combine

@MainActor
final class StoriesScreenViewModel: ObservableObject {
    @Published private(set) var storyIndex: Int
    @Published private(set) var progress: CGFloat = 0
    @Published private(set) var viewedIDs: Set<UUID> = []

    let stories: [Story]
    private let storyDuration: TimeInterval = 5
    private let tick: TimeInterval = 0.02

    private var didAutoClose = false
    private var timerCancellable: AnyCancellable?
    private var onClose: ((Set<UUID>) -> Void)?

    var currentStory: Story? {
        guard stories.indices.contains(storyIndex) else { return nil }
        return stories[storyIndex]
    }

    init(stories: [Story], initialStoryID: UUID) {
        self.stories = stories
        let index = stories.firstIndex(where: { $0.id == initialStoryID }) ?? 0
        self.storyIndex = max(0, index)
    }

    func setOnClose(_ handler: @escaping (Set<UUID>) -> Void) {
        onClose = handler
    }

    func onAppear() {
        markCurrentViewed()
        startTimer()
    }

    func onDisappear() {
        timerCancellable?.cancel()
        timerCancellable = nil
    }

    func goNext() {
        guard storyIndex < stories.count else { return }
        markCurrentViewed()

        if storyIndex < stories.count - 1 {
            storyIndex += 1
            progress = 0
            markCurrentViewed()
        } else {
            autoClose()
        }
    }

    func goPrevious() {
        guard storyIndex > 0 else { return }
        storyIndex -= 1
        progress = 0
        markCurrentViewed()
    }

    func close() {
        progress = 0
        timerCancellable?.cancel()
        timerCancellable = nil
        onClose?(viewedIDs)
    }

    private func startTimer() {
        guard timerCancellable == nil else { return }
        timerCancellable = Timer
            .publish(every: tick, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.handleTick() }
    }

    private func handleTick() {
        guard currentStory != nil else { return }
        let step = CGFloat(tick / storyDuration)
        if progress + step >= 1 {
            progress = 1
            goNext()
        } else {
            progress += step
        }
    }

    private func markCurrentViewed() {
        guard let story = currentStory else { return }
        viewedIDs.insert(story.id)
    }

    private func autoClose() {
        guard !didAutoClose else { return }
        didAutoClose = true
        close()
    }
}
