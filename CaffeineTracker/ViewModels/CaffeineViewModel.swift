import Foundation
import SwiftUI

@Observable
class CaffeineViewModel {
    // MARK: - Persisted State
    var hasOnboarded: Bool {
        didSet { save() }
    }
    var darkMode: Bool {
        didSet { save() }
    }
    var dailyLimit: Int {
        didSet { save() }
    }
    var bedtime: DateComponents {
        didSet { save() }
    }
    var drinks: [DrinkEntry] {
        didSet { save() }
    }
    var customDrinks: [DrinkTemplate] {
        didSet { save() }
    }
    var quickAddDrinkNames: [String] {
        didSet { save() }
    }
    var unlockedAchievementIDs: Set<String> {
        didSet { save() }
    }

    // MARK: - Non-persisted
    var selectedTab: Int = 0

    // MARK: - Constants
    private let caffeineHalfLifeMinutes: Double = 300 // 5 hours
    private let cutoffHours: Int = 6
    private let storageKey = "caffeine-tracker-storage"

    // MARK: - Init
    init() {
        // Defaults
        self.hasOnboarded = false
        self.darkMode = false
        self.dailyLimit = 400
        self.bedtime = DateComponents(hour: 23, minute: 0)
        self.drinks = []
        self.customDrinks = []
        self.quickAddDrinkNames = ["Espresso", "Latte", "Green Tea"]
        self.unlockedAchievementIDs = []

        load()
    }

    // MARK: - Drink Actions

    func addDrink(name: String, caffeineMg: Int, volumeMl: Int, date: Date, category: DrinkCategory) {
        let entry = DrinkEntry(
            name: name,
            caffeineMg: caffeineMg,
            volumeMl: volumeMl,
            date: date,
            category: category
        )
        drinks.append(entry)
        checkAchievements()
    }

    func addDrinkFromTemplate(_ template: DrinkTemplate, at date: Date = Date()) {
        addDrink(
            name: template.name,
            caffeineMg: template.caffeineMg,
            volumeMl: template.volumeMl,
            date: date,
            category: template.category
        )
    }

    func removeDrink(_ drink: DrinkEntry) {
        drinks.removeAll { $0.id == drink.id }
    }

    // MARK: - Custom Drinks

    func addCustomDrink(name: String, caffeineMg: Int, volumeMl: Int, category: DrinkCategory) {
        let template = DrinkTemplate(
            name: name,
            caffeineMg: caffeineMg,
            volumeMl: volumeMl,
            category: category,
            isCustom: true
        )
        customDrinks.append(template)
    }

    func removeCustomDrink(_ drink: DrinkTemplate) {
        customDrinks.removeAll { $0.id == drink.id }
    }

    // MARK: - All Available Templates

    var allTemplates: [DrinkTemplate] {
        DrinkTemplate.defaultDrinks + customDrinks
    }

    var quickAddTemplates: [DrinkTemplate] {
        allTemplates.filter { quickAddDrinkNames.contains($0.name) }
    }

    // MARK: - Today's Data

    var todaysDrinks: [DrinkEntry] {
        drinks.filter { Calendar.current.isDateInToday($0.date) }
    }

    var todaysCaffeine: Int {
        todaysDrinks.reduce(0) { $0 + $1.caffeineMg }
    }

    var remainingCaffeine: Int {
        max(0, dailyLimit - todaysCaffeine)
    }

    var progressPercentage: Double {
        guard dailyLimit > 0 else { return 0 }
        return min(Double(todaysCaffeine) / Double(dailyLimit), 1.0)
    }

    var isOverLimit: Bool {
        todaysCaffeine > dailyLimit
    }

    // MARK: - Active Caffeine (Decay)

    var activeCaffeine: Int {
        let now = Date()
        let total = drinks.reduce(0.0) { sum, drink in
            let elapsedMinutes = now.timeIntervalSince(drink.date) / 60.0
            guard elapsedMinutes >= 0 else { return sum }
            let remaining = Double(drink.caffeineMg) * pow(0.5, elapsedMinutes / caffeineHalfLifeMinutes)
            return sum + remaining
        }
        return Int(total.rounded())
    }

    // MARK: - Sleep Impact

    enum SleepImpact: String {
        case minimal = "Minimal"
        case low = "Low"
        case moderate = "Moderate"
        case high = "High"

        var description: String {
            switch self {
            case .minimal: return "Should not affect sleep"
            case .low: return "Slight impact possible"
            case .moderate: return "May delay sleep onset"
            case .high: return "Likely to affect sleep quality"
            }
        }

        var color: Color {
            switch self {
            case .minimal: return .green
            case .low: return .yellow
            case .moderate: return .orange
            case .high: return .red
            }
        }

        var icon: String {
            switch self {
            case .minimal: return "moon.zzz.fill"
            case .low: return "moon.fill"
            case .moderate: return "moon.haze.fill"
            case .high: return "exclamationmark.triangle.fill"
            }
        }
    }

    var sleepImpact: SleepImpact {
        let active = activeCaffeine
        if active < 50 { return .minimal }
        if active < 100 { return .low }
        if active < 200 { return .moderate }
        return .high
    }

    // MARK: - Cutoff Time

    var cutoffTime: Date? {
        let calendar = Calendar.current
        guard let hour = bedtime.hour, let minute = bedtime.minute else { return nil }
        var components = calendar.dateComponents([.year, .month, .day], from: Date())
        components.hour = hour
        components.minute = minute
        guard let bedtimeDate = calendar.date(from: components) else { return nil }
        return calendar.date(byAdding: .hour, value: -cutoffHours, to: bedtimeDate)
    }

    var isPastCutoff: Bool {
        guard let cutoff = cutoffTime else { return false }
        return Date() > cutoff
    }

    var bedtimeDate: Date {
        get {
            let calendar = Calendar.current
            var components = calendar.dateComponents([.year, .month, .day], from: Date())
            components.hour = bedtime.hour ?? 23
            components.minute = bedtime.minute ?? 0
            return calendar.date(from: components) ?? Date()
        }
        set {
            let calendar = Calendar.current
            bedtime = calendar.dateComponents([.hour, .minute], from: newValue)
        }
    }

    // MARK: - Last Drink

    var lastDrink: DrinkEntry? {
        todaysDrinks.sorted { $0.date > $1.date }.first
    }

    // MARK: - Streak

    var currentStreak: Int {
        calculateStreak().current
    }

    var longestStreak: Int {
        calculateStreak().longest
    }

    private func calculateStreak() -> (current: Int, longest: Int) {
        let calendar = Calendar.current
        var current = 0
        var longest = 0
        var checking = Date()

        for _ in 0..<365 {
            let dayDrinks = drinks.filter { calendar.isDate($0.date, inSameDayAs: checking) }
            let dayTotal = dayDrinks.reduce(0) { $0 + $1.caffeineMg }

            if dayTotal > 0 && dayTotal <= dailyLimit {
                current += 1
            } else if dayTotal > 0 {
                // Over limit — streak breaks
                break
            } else {
                // No drinks — streak breaks
                break
            }

            longest = max(longest, current)
            checking = calendar.date(byAdding: .day, value: -1, to: checking) ?? checking
        }
        longest = max(longest, current)
        return (current, longest)
    }

    // MARK: - User Stats

    var userStats: UserStats {
        let calendar = Calendar.current
        var daysUnder = 0
        for dayOffset in 0..<30 {
            let date = calendar.date(byAdding: .day, value: -dayOffset, to: Date()) ?? Date()
            let dayDrinks = drinks.filter { calendar.isDate($0.date, inSameDayAs: date) }
            let total = dayDrinks.reduce(0) { $0 + $1.caffeineMg }
            if total > 0 && total <= dailyLimit {
                daysUnder += 1
            }
        }

        let drinkCounts = Dictionary(grouping: drinks, by: { $0.name })
        let favorite = drinkCounts.max(by: { $0.value.count < $1.value.count })?.key ?? "None"

        return UserStats(
            totalDrinks: drinks.count,
            totalCaffeine: drinks.reduce(0) { $0 + $1.caffeineMg },
            daysUnderLimit: daysUnder,
            currentStreak: currentStreak,
            longestStreak: longestStreak,
            favoriteDrink: favorite
        )
    }

    // MARK: - Weekly Stats

    struct DayStat: Identifiable {
        let id = UUID()
        let label: String
        let date: Date
        let totalCaffeine: Int
    }

    var weeklyStats: [DayStat] {
        let calendar = Calendar.current
        let today = Date()
        let weekday = calendar.component(.weekday, from: today)
        // Monday = start of week
        let daysFromMonday = (weekday + 5) % 7
        guard let monday = calendar.date(byAdding: .day, value: -daysFromMonday, to: today) else { return [] }

        let dayLabels = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
        return (0..<7).map { offset in
            let date = calendar.date(byAdding: .day, value: offset, to: monday) ?? today
            let dayDrinks = drinks.filter { calendar.isDate($0.date, inSameDayAs: date) }
            let total = dayDrinks.reduce(0) { $0 + $1.caffeineMg }
            return DayStat(label: dayLabels[offset], date: date, totalCaffeine: total)
        }
    }

    var weeklyTotal: Int {
        weeklyStats.reduce(0) { $0 + $1.totalCaffeine }
    }

    var dailyAverage: Int {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: Date())
        let daysFromMonday = (weekday + 5) % 7 + 1
        guard daysFromMonday > 0 else { return 0 }
        return weeklyTotal / daysFromMonday
    }

    // MARK: - 30-Day Trend

    var thirtyDayTrend: [DayStat] {
        let calendar = Calendar.current
        let today = Date()
        return (0..<30).reversed().map { offset in
            let date = calendar.date(byAdding: .day, value: -offset, to: today) ?? today
            let dayDrinks = drinks.filter { calendar.isDate($0.date, inSameDayAs: date) }
            let total = dayDrinks.reduce(0) { $0 + $1.caffeineMg }
            let formatter = DateFormatter()
            formatter.dateFormat = "dd/MM"
            return DayStat(label: formatter.string(from: date), date: date, totalCaffeine: total)
        }
    }

    // MARK: - Grouped History

    struct DayGroup: Identifiable {
        let id = UUID()
        let title: String
        let date: Date
        let drinks: [DrinkEntry]
        var totalCaffeine: Int { drinks.reduce(0) { $0 + $1.caffeineMg } }
    }

    var groupedHistory: [DayGroup] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: drinks.sorted { $0.date > $1.date }) { drink in
            calendar.startOfDay(for: drink.date)
        }

        return grouped.sorted { $0.key > $1.key }.map { (date, entries) in
            let title: String
            if calendar.isDateInToday(date) {
                title = "Today"
            } else if calendar.isDateInYesterday(date) {
                title = "Yesterday"
            } else {
                let formatter = DateFormatter()
                formatter.dateFormat = "EEEE d MMMM"
                title = formatter.string(from: date)
            }
            return DayGroup(title: title, date: date, drinks: entries)
        }
    }

    // MARK: - Achievements

    var achievements: [Achievement] {
        let stats = userStats
        return Achievement.allAchievements.map { achievement in
            var a = achievement
            if unlockedAchievementIDs.contains(a.id) {
                a.unlockedAt = Date()
            }
            return a
        }
    }

    func checkAchievements() {
        let stats = userStats
        for achievement in Achievement.allAchievements {
            if !unlockedAchievementIDs.contains(achievement.id) && achievement.condition(stats) {
                unlockedAchievementIDs.insert(achievement.id)
            }
        }
    }

    // MARK: - Quick Add Management

    func toggleQuickAdd(_ name: String) {
        if quickAddDrinkNames.contains(name) {
            quickAddDrinkNames.removeAll { $0 == name }
        } else if quickAddDrinkNames.count < 5 {
            quickAddDrinkNames.append(name)
        }
    }

    // MARK: - Export

    func exportJSON() -> String {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .prettyPrinted

        struct ExportData: Codable {
            let drinks: [DrinkEntry]
            let dailyLimit: Int
            let bedtimeHour: Int
            let bedtimeMinute: Int
            let exportDate: Date
        }

        let data = ExportData(
            drinks: drinks,
            dailyLimit: dailyLimit,
            bedtimeHour: bedtime.hour ?? 23,
            bedtimeMinute: bedtime.minute ?? 0,
            exportDate: Date()
        )

        guard let jsonData = try? encoder.encode(data),
              let jsonString = String(data: jsonData, encoding: .utf8) else {
            return "{}"
        }
        return jsonString
    }

    // MARK: - Persistence (UserDefaults)

    private struct StorageData: Codable {
        var hasOnboarded: Bool
        var darkMode: Bool
        var dailyLimit: Int
        var bedtimeHour: Int
        var bedtimeMinute: Int
        var drinks: [DrinkEntry]
        var customDrinks: [DrinkTemplate]
        var quickAddDrinkNames: [String]
        var unlockedAchievementIDs: [String]
    }

    private func save() {
        let data = StorageData(
            hasOnboarded: hasOnboarded,
            darkMode: darkMode,
            dailyLimit: dailyLimit,
            bedtimeHour: bedtime.hour ?? 23,
            bedtimeMinute: bedtime.minute ?? 0,
            drinks: drinks,
            customDrinks: customDrinks,
            quickAddDrinkNames: quickAddDrinkNames,
            unlockedAchievementIDs: Array(unlockedAchievementIDs)
        )

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let encoded = try? encoder.encode(data) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let stored = try? decoder.decode(StorageData.self, from: data) else { return }

        self.hasOnboarded = stored.hasOnboarded
        self.darkMode = stored.darkMode
        self.dailyLimit = stored.dailyLimit
        self.bedtime = DateComponents(hour: stored.bedtimeHour, minute: stored.bedtimeMinute)
        self.drinks = stored.drinks
        self.customDrinks = stored.customDrinks
        self.quickAddDrinkNames = stored.quickAddDrinkNames
        self.unlockedAchievementIDs = Set(stored.unlockedAchievementIDs)
    }
}
