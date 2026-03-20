import SwiftUI

struct OnboardingView: View {
    @Environment(CaffeineViewModel.self) var viewModel
    @State private var currentPage = 0

    private let slides: [(icon: String, title: String, subtitle: String, color: Color)] = [
        ("cup.and.saucer.fill", "Track Your Caffeine", "Monitor your daily caffeine intake with precision", .brown),
        ("chart.bar.fill", "Understand Your Habits", "Visualize your consumption patterns over time", .blue),
        ("moon.zzz.fill", "Better Sleep", "Get smart alerts about caffeine and sleep impact", .indigo),
        ("bolt.fill", "Stay Energized", "Optimize your caffeine intake for peak performance", .orange),
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(.systemBackground), slides[currentPage].color.opacity(0.15)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    if currentPage < slides.count - 1 {
                        Button("Skip") {
                            withAnimation { viewModel.hasOnboarded = true }
                        }
                        .foregroundStyle(.secondary)
                        .padding()
                    }
                }

                Spacer()

                // Icon
                ZStack {
                    Circle()
                        .fill(slides[currentPage].color.opacity(0.15))
                        .frame(width: 160, height: 160)

                    Circle()
                        .fill(slides[currentPage].color.opacity(0.25))
                        .frame(width: 120, height: 120)

                    Image(systemName: slides[currentPage].icon)
                        .font(.system(size: 50))
                        .foregroundStyle(slides[currentPage].color)
                }
                .padding(.bottom, 40)

                // Text
                Text(slides[currentPage].title)
                    .font(.title)
                    .bold()
                    .multilineTextAlignment(.center)

                Text(slides[currentPage].subtitle)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .padding(.top, 8)

                Spacer()

                // Page dots
                HStack(spacing: 8) {
                    ForEach(0..<slides.count, id: \.self) { index in
                        Circle()
                            .fill(index == currentPage ? slides[currentPage].color : Color.secondary.opacity(0.3))
                            .frame(width: 8, height: 8)
                            .onTapGesture { withAnimation { currentPage = index } }
                    }
                }
                .padding(.bottom, 30)

                // Navigation buttons
                HStack(spacing: 16) {
                    if currentPage > 0 {
                        Button {
                            withAnimation { currentPage -= 1 }
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.headline)
                                .frame(width: 50, height: 50)
                                .background(.ultraThinMaterial)
                                .clipShape(Circle())
                        }
                    }

                    Button {
                        withAnimation {
                            if currentPage < slides.count - 1 {
                                currentPage += 1
                            } else {
                                viewModel.hasOnboarded = true
                            }
                        }
                    } label: {
                        Text(currentPage == slides.count - 1 ? "Get Started" : "Next")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 55)
                            .background(slides[currentPage].color)
                            .cornerRadius(16)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
        .animation(.easeInOut, value: currentPage)
    }
}

#Preview {
    OnboardingView()
        .environment(CaffeineViewModel())
}
