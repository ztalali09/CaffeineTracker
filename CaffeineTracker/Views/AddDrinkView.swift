import SwiftUI

struct AddDrinkView: View {
    @Environment(CaffeineViewModel.self) var viewModel
    @Environment(\.dismiss) var dismiss

    @State private var searchText = ""
    @State private var selectedCategory: DrinkCategory? = nil
    @State private var selectedTemplate: DrinkTemplate? = nil

    // Form fields
    @State private var drinkName = ""
    @State private var caffeineMg = ""
    @State private var volumeMl = ""
    @State private var drinkTime = Date()

    var filteredTemplates: [DrinkTemplate] {
        var templates = viewModel.allTemplates
        if let category = selectedCategory {
            templates = templates.filter { $0.category == category }
        }
        if !searchText.isEmpty {
            templates = templates.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
        return templates
    }

    var body: some View {
        NavigationStack {
            Group {
                if let template = selectedTemplate {
                    drinkDetailForm(template)
                } else {
                    drinkSelectionList
                }
            }
            .navigationTitle(selectedTemplate == nil ? "Add Drink" : "Drink Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if selectedTemplate != nil {
                        Button {
                            withAnimation { selectedTemplate = nil }
                        } label: {
                            Image(systemName: "chevron.left")
                        }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    // MARK: - Drink Selection

    private var drinkSelectionList: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Search bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    TextField("Search drinks...", text: $searchText)
                }
                .padding(12)
                .background(Color(.systemGray6))
                .cornerRadius(12)

                // Category filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        categoryPill(nil, label: "All")
                        ForEach(DrinkCategory.allCases.filter { $0 != .other }, id: \.self) { category in
                            categoryPill(category, label: category.rawValue)
                        }
                    }
                }

                // Quick add favorites
                if !viewModel.quickAddTemplates.isEmpty && searchText.isEmpty && selectedCategory == nil {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Favorites", systemImage: "star.fill")
                            .font(.subheadline.bold())
                            .foregroundStyle(.orange)

                        ForEach(viewModel.quickAddTemplates) { template in
                            drinkRow(template, isFavorite: true)
                        }
                    }
                }

                // All drinks
                VStack(alignment: .leading, spacing: 8) {
                    Text("All Drinks")
                        .font(.subheadline.bold())
                        .foregroundStyle(.secondary)

                    ForEach(filteredTemplates) { template in
                        drinkRow(template, isFavorite: viewModel.quickAddDrinkNames.contains(template.name))
                    }
                }
            }
            .padding()
        }
    }

    private func categoryPill(_ category: DrinkCategory?, label: String) -> some View {
        Button {
            withAnimation { selectedCategory = category }
        } label: {
            Text(label)
                .font(.subheadline)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(selectedCategory == category ? Color.accentColor : Color(.systemGray6))
                .foregroundStyle(selectedCategory == category ? .white : .primary)
                .cornerRadius(20)
        }
        .buttonStyle(.plain)
    }

    private func drinkRow(_ template: DrinkTemplate, isFavorite: Bool) -> some View {
        Button {
            selectTemplate(template)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: template.category.icon)
                    .font(.title3)
                    .foregroundStyle(categoryColor(template.category))
                    .frame(width: 40, height: 40)
                    .background(categoryColor(template.category).opacity(0.15))
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        Text(template.name)
                            .font(.subheadline.bold())
                        if template.isCustom {
                            Text("Custom")
                                .font(.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.purple.opacity(0.15))
                                .foregroundStyle(.purple)
                                .cornerRadius(4)
                        }
                    }
                    Text("\(template.caffeineMg) mg  ·  \(template.volumeMl) ml")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if isFavorite {
                    Image(systemName: "star.fill")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }

                if template.caffeineMg > viewModel.remainingCaffeine && viewModel.remainingCaffeine > 0 {
                    Text("Over")
                        .font(.caption2.bold())
                        .foregroundStyle(.red)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.red.opacity(0.15))
                        .cornerRadius(4)
                }

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(12)
            .background(.ultraThinMaterial)
            .cornerRadius(14)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Drink Detail Form

    private func drinkDetailForm(_ template: DrinkTemplate) -> some View {
        ScrollView {
            VStack(spacing: 20) {
                // Preview card
                HStack(spacing: 12) {
                    Image(systemName: template.category.icon)
                        .font(.title)
                        .foregroundStyle(categoryColor(template.category))
                        .frame(width: 50, height: 50)
                        .background(categoryColor(template.category).opacity(0.15))
                        .clipShape(Circle())

                    VStack(alignment: .leading) {
                        Text(template.name)
                            .font(.headline)
                        Text("\(template.caffeineMg) mg  ·  \(template.volumeMl) ml")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(16)

                // Warning
                if let caffeineInt = Int(caffeineMg), caffeineInt > viewModel.remainingCaffeine {
                    Label("This will exceed your daily limit", systemImage: "exclamationmark.triangle.fill")
                        .font(.subheadline)
                        .foregroundStyle(.red)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.red.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.red.opacity(0.3), lineWidth: 1)
                        )
                        .cornerRadius(12)
                }

                // Form fields
                VStack(spacing: 16) {
                    formField(title: "Drink Name", text: $drinkName)

                    HStack(spacing: 12) {
                        formField(title: "Volume (ml)", text: $volumeMl)
                            .keyboardType(.numberPad)
                        formField(title: "Caffeine (mg)", text: $caffeineMg)
                            .keyboardType(.numberPad)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Time")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        DatePicker("", selection: $drinkTime, displayedComponents: .hourAndMinute)
                            .labelsHidden()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                    }
                }

                // Preview after adding
                let newCaffeine = Int(caffeineMg) ?? 0
                let totalAfter = viewModel.todaysCaffeine + newCaffeine
                HStack {
                    Text("After adding:")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(totalAfter) / \(viewModel.dailyLimit) mg")
                        .font(.subheadline.bold())
                        .foregroundStyle(totalAfter > viewModel.dailyLimit ? .red : .primary)
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(12)

                // Add button
                Button {
                    addDrink()
                } label: {
                    Label("Add Drink", systemImage: "sparkles")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 55)
                        .background(
                            LinearGradient(colors: [.orange, .red], startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(16)
                }
            }
            .padding()
        }
    }

    private func formField(title: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            TextField(title, text: text)
                .padding(12)
                .background(Color(.systemGray6))
                .cornerRadius(12)
        }
    }

    // MARK: - Helpers

    private func selectTemplate(_ template: DrinkTemplate) {
        drinkName = template.name
        caffeineMg = "\(template.caffeineMg)"
        volumeMl = "\(template.volumeMl)"
        drinkTime = Date()
        withAnimation { selectedTemplate = template }
    }

    private func addDrink() {
        guard let category = selectedTemplate?.category else { return }
        viewModel.addDrink(
            name: drinkName,
            caffeineMg: Int(caffeineMg) ?? 0,
            volumeMl: Int(volumeMl) ?? 0,
            date: drinkTime,
            category: category
        )
        dismiss()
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
    AddDrinkView()
        .environment(CaffeineViewModel())
}
