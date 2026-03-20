import SwiftUI

struct DashboardView: View {
    @Environment(CaffeineViewModel.self) var viewModel
    @State private var showAddDrink = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Streak banner
                    if viewModel.currentStreak > 0 {
                        streakBanner
                    }

                    // Progress ring card
                    progressCard

                    // Quick add section
                    quickAddSection

                    // Stats grid
                    statsGrid

                    // Sleep impact
                    sleepImpactCard

                    // Cutoff warning
                    if viewModel.isPastCutoff {
                        cutoffWarning
                    }

                    // Last drink
                    if let last = viewModel.lastDrink {
                        lastDrinkCard(last)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 100)
            }
            .navigationTitle("Today")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Text(Date(), format: .dateTime.weekday(.wide).day().month(.wide))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .overlay(alignment: .bottomTrailing) {
                // FAB
                Button {
                    showAddDrink = true
                } label: {
                    Image(systemName: "plus")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                        .frame(width: 60, height: 60)
                        .background(
                            LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .clipShape(Circle())
                        .shadow(color: .orange.opacity(0.4), radius: 10, y: 4)
                }
                .padding(.trailing, 20)
                .padding(.bottom, 20)
            }
            .sheet(isPresented: $showAddDrink) {
                AddDrinkView()
                    .environment(viewModel)
            }
        }
    }

    // MARK: - Streak Banner

    private var streakBanner: some View {
        HStack {
            Image(systemName: "flame.fill")
                .foregroundStyle(.orange)
            Text("\(viewModel.currentStreak) Day Streak")
                .fontWeight(.semibold)
            Spacer()
            Text("Keep it up!")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(16)
    }

    // MARK: - Progress Card

    private var progressCard: some View {
        VStack(spacing: 16) {
            ZStack {
                ProgressRingView(
                    progress: viewModel.progressPercentage,
                    isOverLimit: viewModel.isOverLimit
                )

                VStack(spacing: 4) {
                    Text("\(viewModel.todaysCaffeine)")
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                    Text("mg caffeine")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            if viewModel.isOverLimit {
                Label("\(viewModel.todaysCaffeine - viewModel.dailyLimit) mg over limit", systemImage: "exclamationmark.triangle.fill")
                    .font(.subheadline)
                    .foregroundStyle(.red)
            } else {
                Text("\(viewModel.remainingCaffeine) mg remaining")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
        .cornerRadius(20)
    }

    // MARK: - Quick Add

    private var quickAddSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Add")
                .font(.headline)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.quickAddTemplates) { template in
                        Button {
                            withAnimation { viewModel.addDrinkFromTemplate(template) }
                        } label: {
                            VStack(spacing: 6) {
                                Image(systemName: template.category.icon)
                                    .font(.title3)
                                Text(template.name)
                                    .font(.caption)
                                    .lineLimit(1)
                                Text("\(template.caffeineMg) mg")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(width: 80, height: 80)
                            .background(.ultraThinMaterial)
                            .cornerRadius(14)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - Stats Grid

    private var statsGrid: some View {
        HStack(spacing: 12) {
            statCard(title: "Remaining", value: "\(viewModel.remainingCaffeine)", unit: "mg", icon: "arrow.down.circle.fill", color: .green)
            statCard(title: "Active", value: "\(viewModel.activeCaffeine)", unit: "mg", icon: "bolt.circle.fill", color: .orange)
        }
    }

    private func statCard(title: String, value: String, unit: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(color)
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.title2.bold())
                Text(unit)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(16)
    }

    // MARK: - Sleep Impact

    private var sleepImpactCard: some View {
        HStack {
            Image(systemName: viewModel.sleepImpact.icon)
                .font(.title2)
                .foregroundStyle(viewModel.sleepImpact.color)
                .frame(width: 44, height: 44)
                .background(viewModel.sleepImpact.color.opacity(0.15))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text("Sleep Impact")
                    .font(.subheadline.bold())
                Text(viewModel.sleepImpact.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(viewModel.sleepImpact.rawValue)
                .font(.caption.bold())
                .foregroundStyle(viewModel.sleepImpact.color)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(viewModel.sleepImpact.color.opacity(0.15))
                .cornerRadius(8)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(16)
    }

    // MARK: - Cutoff Warning

    private var cutoffWarning: some View {
        HStack {
            Image(systemName: "moon.fill")
                .foregroundStyle(.indigo)
            VStack(alignment: .leading, spacing: 2) {
                Text("Caffeine Cutoff")
                    .font(.subheadline.bold())
                if let cutoff = viewModel.cutoffTime {
                    Text("Cutoff was at \(cutoff, format: .dateTime.hour().minute())")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.yellow)
        }
        .padding()
        .background(Color.indigo.opacity(0.1))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.indigo.opacity(0.3), lineWidth: 1)
        )
        .cornerRadius(16)
    }

    // MARK: - Last Drink

    private func lastDrinkCard(_ drink: DrinkEntry) -> some View {
        HStack {
            Image(systemName: drink.category.icon)
                .font(.title3)
                .foregroundStyle(.brown)
                .frame(width: 44, height: 44)
                .background(Color.brown.opacity(0.15))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text("Last Drink")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(drink.name)
                    .font(.subheadline.bold())
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(drink.caffeineMg) mg")
                    .font(.subheadline.bold())
                Text(drink.date, format: .dateTime.hour().minute())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(16)
    }
}

#Preview {
    DashboardView()
        .environment(CaffeineViewModel())
}
