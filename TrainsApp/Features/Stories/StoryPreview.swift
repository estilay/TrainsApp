import SwiftUI

struct StoryPreview: View {
    let story: Story
    let width: CGFloat
    let height: CGFloat
    let cornerRadius: CGFloat
    let borderWidth: CGFloat

    var body: some View {
        Image(story.imageName)
            .resizable()
            .scaledToFill()
            .frame(width: width, height: height)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .strokeBorder(
                        story.isViewed ? Color.clear : Color.blueUniversal,
                        lineWidth: borderWidth
                    )
            )
            .opacity(story.isViewed ? 0.5 : 1.0)
    }
}
