import SwiftUI
import Charts

struct StatsView: View {
    @Environment(CaffeineViewModel.self) var viewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    streakCard
                    weeklyChart
                    trendChart
                    statsCards
                    achievementsSection
                }
                .padding(.horizontal)
                .padding(.bottom, 100)
            }
            .navigationTitle("Statistics")
            .onAppear { viewModel.checkAchievements() }
        }
    }

    // MARK: - Streak Card

    private var streakCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Current Streak")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.8))
                Text("\(viewModel.currentStreak)")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("Best: \(viewModel.longestStreak)")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
            }

            Spacer()

            Image(systemName: "flame.fill")
                .font(.system(size: 50))
                .foregroundStyle(.white.opacity(0.3))
        }
        .padding(24)
        .background(
            LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .cornerRadius(20)
    }

    // MARK: - Weekly Chart

    private var weeklyChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("This Week")
                .font(.headline)

            Chart(viewModel.weeklyStats) { stat in
                BarMark(
                    x: .value("Day", stat.label),
                    y: .value("Caffeine", stat.totalCaffeine)
                )
                .foregroundStyle(
                    stat.totalCaffeine > viewModel.dailyLimit
                    ? Color.red.gradient
                    : Color.orange.gradient
                )
                .cornerRadius(6)
            }
            .chartYAxis {
                AxisMarks(position: .leading)
            }
            .frame(height: 200)

            // Legend
            HStack(spacing: 16) {
                legendItem(color: .orange, label: "Under limit")
                legendItem(color: .red, label: "Over limit")
            }
            .font(.caption)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(16)
    }

    private func legendItem(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(label)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - 30-Day Trend

    private var trendChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("30-Day Trend")
                .font(.headline)

            Chart(viewModel.thirtyDayTrend) { stat in
                AreaMark(
                    x: .value("Date", stat.date),
                    y: .value("Caffeine", stat.totalCaffeine)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [.orange.opacity(0.3), .orange.opacity(0.05)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

                LineMark(
                    x: .value("Date", stat.date),
                    y: .value("Caffeine", stat.totalCaffeine)
                )
                .foregroundStyle(.orange)
                .lineStyle(StrokeStyle(lineWidth: 2))
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: 7)) { _ in
                    AxisGridLine()
                    AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                }
            }
            .frame(height: 180)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(16)
    }

    // MARK: - Stats Cards

    private var statsCards: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                miniStat(title: "Daily Average", value: "\(viewModel.dailyAverage)", unit: "mg/day", icon: "chart.line.uptrend.xyaxis", color: .blue)
                miniStat(title: "Favorite", value: viewModel.userStats.favoriteDrink, unit: "", icon: "heart.fill", color: .pink)
            }

            HStack(spacing: 12) {
                miniStat(title: "Weekly Total", value: "\(viewModel.weeklyTotal)", unit: "mg", icon: "calendar", color: .purple)
                miniStat(title: "Total Drinks", value: "\(viewModel.drinks.count)", unit: "drinks", icon: "cup.and.saucer.fill", color: .brown)
            }
        }
    }

    private func miniStat(title: String, value: String, unit: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .font(.title3)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.headline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                if !unit.isEmpty {
                    Text(unit)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(14)
    }

    // MARK: - Achievements

    private var achievementsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Achievements")
                    .font(.headline)
                Spacer()
                let unlocked = viewModel.unlockedAchievementIDs.count
                Text("\(unlocked)/\(Achievement.allAchievements.count)")
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.orange.opacity(0.15))
                    .foregroundStyle(.orange)
                    .cornerRadius(8)
            }

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
            ], spacing: 12) {
                ForEach(viewModel.achievements) { achievement in
                    AchievementCardView(achievement: achievement)
                }
            }
        }
    }
}

#Preview {
    StatsView()
        .environment(CaffeineViewModel())
}
