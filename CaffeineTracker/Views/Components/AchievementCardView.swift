import SwiftUI

struct AchievementCardView: View {
    let achievement: Achievement

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: achievement.icon)
                .font(.title2)
                .foregroundStyle(achievement.isUnlocked ? .orange : .secondary.opacity(0.4))
                .frame(width: 50, height: 50)
                .background(
                    achievement.isUnlocked
                    ? LinearGradient(colors: [.yellow.opacity(0.2), .orange.opacity(0.2)], startPoint: .top, endPoint: .bottom)
                    : LinearGradient(colors: [Color(.systemGray5), Color(.systemGray5)], startPoint: .top, endPoint: .bottom)
                )
                .clipShape(Circle())
                .shadow(color: achievement.isUnlocked ? .orange.opacity(0.3) : .clear, radius: 6)

            Text(achievement.title)
                .font(.caption2.bold())
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .foregroundStyle(achievement.isUnlocked ? .primary : .secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
        .cornerRadius(14)
        .opacity(achievement.isUnlocked ? 1 : 0.6)
    }
}

#Preview {
    HStack {
        AchievementCardView(achievement: Achievement(
            id: "test",
            title: "First Sip",
            description: "Log your first drink",
            icon: "cup.and.saucer.fill",
            unlockedAt: Date(),
            condition: { _ in true }
        ))
        AchievementCardView(achievement: Achievement(
            id: "test2",
            title: "Week Warrior",
            description: "7-day streak",
            icon: "flame.fill",
            condition: { _ in false }
        ))
    }
    .padding()
}
