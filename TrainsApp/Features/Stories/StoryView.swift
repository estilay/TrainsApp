import SwiftUI

struct StoryView: View {
    let story: Story
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Spacer()
            Text(story.title)
                .font(.bold34)
                .foregroundColor(.whiteUniversal)
            Text(story.description)
                .font(.regular20)
                .lineLimit(3)
                .foregroundColor(.whiteUniversal)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding(.init(top: 0, leading: 16, bottom: 40, trailing: 16))
    }
}

extension Font {
    static var bold34: Font {
        Font.system(size: 34, weight: .bold)
    }
    
    static var regular20: Font {
        Font.system(size: 20, weight: .regular)
    }
}
