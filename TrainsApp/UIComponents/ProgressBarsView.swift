import SwiftUI

struct ProgressBar: View {
    let progress: CGFloat

    private let barHeight: CGFloat = 4
    private let cornerRadius: CGFloat = 2

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.whiteUniversal)
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.blueUniversal)
                    .frame(width: geo.size.width * clampedProgress)
            }
        }
        .frame(height: barHeight)
    }

    private var clampedProgress: CGFloat {
        min(max(progress, 0), 1)
    }
}

struct ProgressBarsView: View {
    let count: Int
    let currentIndex: Int
    let progress: CGFloat

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<max(count, 0), id: \.self) { index in
                ProgressBar(progress: fillFor(index: index))
            }
        }
    }

    private func fillFor(index: Int) -> CGFloat {
        if index < currentIndex { return 1 }
        if index == currentIndex { return progress }
        return 0
    }
}
