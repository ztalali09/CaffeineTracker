import SwiftUI

struct HistoryView: View {
    @Environment(CaffeineViewModel.self) var viewModel

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.drinks.isEmpty {
                    emptyState
                } else {
                    drinkList
                }
            }
            .navigationTitle("History")
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "cup.and.saucer")
                .font(.system(size: 60))
                .foregroundStyle(.secondary.opacity(0.5))
            Text("No drinks yet")
                .font(.title3)
                .foregroundStyle(.secondary)
            Text("Start tracking your caffeine intake")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Drink List

    private var drinkList: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Summary
                HStack {
                    Image(systemName: "list.bullet.circle.fill")
                        .foregroundStyle(.blue)
                    Text("\(viewModel.drinks.count) drinks logged")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(14)

                // Grouped by day
                ForEach(viewModel.groupedHistory) { group in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(group.title)
                                .font(.headline)
                            Spacer()
                            Text("\(group.totalCaffeine) mg")
                                .font(.caption.bold())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color.orange.opacity(0.15))
                                .foregroundStyle(.orange)
                                .cornerRadius(8)
                        }

                        ForEach(group.drinks) { drink in
                            drinkRow(drink)
                        }
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 100)
        }
    }

    // MARK: - Drink Row

    private func drinkRow(_ drink: DrinkEntry) -> some View {
        HStack(spacing: 12) {
            Image(systemName: drink.category.icon)
                .font(.body)
                .foregroundStyle(categoryColor(drink.category))
                .frame(width: 36, height: 36)
                .background(categoryColor(drink.category).opacity(0.15))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(drink.name)
                    .font(.subheadline.bold())
                Text(drink.date, format: .dateTime.hour().minute())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text("\(drink.caffeineMg) mg")
                .font(.subheadline.bold())

            Button {
                withAnimation { viewModel.removeDrink(drink) }
            } label: {
                Image(systemName: "trash")
                    .font(.caption)
                    .foregroundStyle(.red)
                    .frame(width: 32, height: 32)
                    .background(Color.red.opacity(0.1))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(.ultraThinMaterial)
        .cornerRadius(14)
    }

    private func categoryColor(_ category: DrinkCategory) -> Color {
        switch category {
        case .coffee: return .brown
        case .tea: return .green
        case .energy: return .yellow
        case .soda: return .blue
        case .other: return .gray
        }
    }
}

#Preview {
    HistoryView()
        .environment(CaffeineViewModel())
}
