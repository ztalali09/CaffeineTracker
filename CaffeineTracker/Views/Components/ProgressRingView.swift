import SwiftUI

struct ProgressRingView: View {
    let progress: Double // 0.0 to 1.0
    let isOverLimit: Bool
    var size: CGFloat = 200
    var lineWidth: CGFloat = 16

    @State private var animatedProgress: Double = 0

    private var ringColor: LinearGradient {
        if isOverLimit {
            return LinearGradient(colors: [.red, .orange], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
        return LinearGradient(colors: [.orange, .yellow], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    var body: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(Color.secondary.opacity(0.15), lineWidth: lineWidth)
                .frame(width: size, height: size)

            // Progress ring
            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(ringColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .frame(width: size, height: size)
                .rotationEffect(.degrees(-90))
                .shadow(color: isOverLimit ? .red.opacity(0.4) : .orange.opacity(0.4), radius: 8)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.0)) {
                animatedProgress = progress
            }
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(.easeOut(duration: 0.5)) {
                animatedProgress = newValue
            }
        }
    }
}

#Preview {
    VStack(spacing: 30) {
        ProgressRingView(progress: 0.6, isOverLimit: false)
        ProgressRingView(progress: 1.0, isOverLimit: true, size: 120, lineWidth: 12)
    }
}
