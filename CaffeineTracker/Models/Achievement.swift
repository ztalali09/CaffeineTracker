import Foundation

struct Achievement: Identifiable {
    let id: String
    let title: String
    let description: String
    let icon: String
    var unlockedAt: Date?
    let condition: (UserStats) -> Bool

    var isUnlocked: Bool { unlockedAt != nil }
}

struct UserStats {
    var totalDrinks: Int
    var totalCaffeine: Int
    var daysUnderLimit: Int
    var currentStreak: Int
    var longestStreak: Int
    var favoriteDrink: String
}

extension Achievement {
    static let allAchievements: [Achievement] = [
        Achievement(
            id: "first_sip",
            title: "First Sip",
            description: "Log your first drink",
            icon: "cup.and.saucer.fill",
            condition: { $0.totalDrinks >= 1 }
        ),
        Achievement(
            id: "week_warrior",
            title: "Week Warrior",
            description: "Maintain a 7-day streak",
            icon: "flame.fill",
            condition: { $0.currentStreak >= 7 }
        ),
        Achievement(
            id: "monthly_master",
            title: "Monthly Master",
            description: "Maintain a 30-day streak",
            icon: "crown.fill",
            condition: { $0.currentStreak >= 30 }
        ),
        Achievement(
            id: "regular",
            title: "Regular",
            description: "Log 10 drinks total",
            icon: "star.fill",
            condition: { $0.totalDrinks >= 10 }
        ),
        Achievement(
            id: "caffeine_enthusiast",
            title: "Caffeine Enthusiast",
            description: "Log 50 drinks total",
            icon: "trophy.fill",
            condition: { $0.totalDrinks >= 50 }
        ),
    ]
}
