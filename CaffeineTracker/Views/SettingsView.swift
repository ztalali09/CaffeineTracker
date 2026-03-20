import SwiftUI

struct SettingsView: View {
    @Environment(CaffeineViewModel.self) var viewModel

    @State private var limitText = ""
    @State private var showLimitEditor = false
    @State private var showBedtimeEditor = false
    @State private var showQuickAddEditor = false
    @State private var showCustomDrinkEditor = false

    // Custom drink form
    @State private var customName = ""
    @State private var customCaffeine = ""
    @State private var customVolume = ""
    @State private var customCategory: DrinkCategory = .coffee

    // Export
    @State private var showExportSheet = false
    @State private var exportedJSON = ""

    var body: some View {
        @Bindable var vm = viewModel

        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Daily Limit
                    settingsCard(
                        icon: "cup.and.saucer.fill",
                        iconColor: .brown,
                        title: "Daily Caffeine Limit",
                        subtitle: "\(viewModel.dailyLimit) mg",
                        isExpanded: $showLimitEditor
                    ) {
                        HStack {
                            TextField("Limit (mg)", text: $limitText)
                                .keyboardType(.numberPad)
                                .padding(12)
                                .background(Color(.systemGray6))
                                .cornerRadius(10)

                            Button {
                                if let val = Int(limitText), val > 0 {
                                    viewModel.dailyLimit = val
                                    showLimitEditor = false
                                }
                            } label: {
                                Image(systemName: "checkmark")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .frame(width: 44, height: 44)
                                    .background(Color.green)
                                    .cornerRadius(10)
                            }
                        }
                    }

                    // Bedtime
                    settingsCard(
                        icon: "clock.fill",
                        iconColor: .indigo,
                        title: "Bedtime",
                        subtitle: viewModel.bedtimeDate.formatted(date: .omitted, time: .shortened),
                        isExpanded: $showBedtimeEditor
                    ) {
                        VStack(alignment: .leading, spacing: 8) {
                            DatePicker("Bedtime", selection: $vm.bedtimeDate, displayedComponents: .hourAndMinute)
                                .labelsHidden()

                            if let cutoff = viewModel.cutoffTime {
                                HStack {
                                    Image(systemName: "info.circle")
                                        .foregroundStyle(.secondary)
                                    Text("Caffeine cutoff: \(cutoff, format: .dateTime.hour().minute())")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }

                    // Dark Mode
                    HStack {
                        Image(systemName: "moon.fill")
                            .foregroundStyle(.indigo)
                            .frame(width: 36, height: 36)
                            .background(Color.indigo.opacity(0.15))
                            .clipShape(Circle())

                        Text("Dark Mode")
                            .font(.subheadline.bold())

                        Spacer()

                        Toggle("", isOn: $vm.darkMode)
                            .labelsHidden()
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(16)

                    // Quick Add Drinks
                    settingsCard(
                        icon: "star.fill",
                        iconColor: .orange,
                        title: "Quick Add Drinks",
                        subtitle: "\(viewModel.quickAddDrinkNames.count) drinks selected",
                        isExpanded: $showQuickAddEditor
                    ) {
                        VStack(spacing: 8) {
                            ForEach(Array(viewModel.allTemplates.prefix(10))) { template in
                                Button {
                                    viewModel.toggleQuickAdd(template.name)
                                } label: {
                                    HStack {
                                        Image(systemName: template.category.icon)
                                            .foregroundStyle(categoryColor(template.category))
                                        Text(template.name)
                                            .font(.subheadline)
                                        Spacer()
                                        Image(systemName: viewModel.quickAddDrinkNames.contains(template.name) ? "checkmark.circle.fill" : "circle")
                                            .foregroundStyle(viewModel.quickAddDrinkNames.contains(template.name) ? .orange : .secondary)
                                    }
                                    .padding(10)
                                    .background(Color(.systemGray6))
                                    .cornerRadius(10)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    // Custom Drinks
                    settingsCard(
                        icon: "slider.horizontal.3",
                        iconColor: .purple,
                        title: "Custom Drinks",
                        subtitle: "\(viewModel.customDrinks.count) custom drinks",
                        isExpanded: $showCustomDrinkEditor
                    ) {
                        VStack(spacing: 12) {
                            // Add form
                            VStack(spacing: 8) {
                                TextField("Drink name", text: $customName)
                                    .padding(10)
                                    .background(Color(.systemGray6))
                                    .cornerRadius(10)

                                HStack(spacing: 8) {
                                    TextField("Caffeine (mg)", text: $customCaffeine)
                                        .keyboardType(.numberPad)
                                        .padding(10)
                                        .background(Color(.systemGray6))
                                        .cornerRadius(10)

                                    TextField("Volume (ml)", text: $customVolume)
                                        .keyboardType(.numberPad)
                                        .padding(10)
                                        .background(Color(.systemGray6))
                                        .cornerRadius(10)
                                }

                                Button {
                                    guard !customName.isEmpty,
                                          let caf = Int(customCaffeine),
                                          let vol = Int(customVolume) else { return }
                                    viewModel.addCustomDrink(name: customName, caffeineMg: caf, volumeMl: vol, category: customCategory)
                                    customName = ""
                                    customCaffeine = ""
                                    customVolume = ""
                                } label: {
                                    Label("Add Custom Drink", systemImage: "plus")
                                        .font(.subheadline.bold())
                                        .foregroundStyle(.white)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 44)
                                        .background(Color.purple)
                                        .cornerRadius(10)
                                }
                            }

                            // Existing custom drinks
                            ForEach(viewModel.customDrinks) { drink in
                                HStack {
                                    Image(systemName: drink.category.icon)
                                        .foregroundStyle(.purple)
                                    VStack(alignment: .leading) {
                                        Text(drink.name)
                                            .font(.subheadline.bold())
                                        Text("\(drink.caffeineMg) mg · \(drink.volumeMl) ml")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Button {
                                        viewModel.removeCustomDrink(drink)
                                    } label: {
                                        Image(systemName: "trash")
                                            .font(.caption)
                                            .foregroundStyle(.red)
                                    }
                                }
                                .padding(10)
                                .background(Color(.systemGray6))
                                .cornerRadius(10)
                            }
                        }
                    }

                    // Export Data
                    Button {
                        exportedJSON = viewModel.exportJSON()
                        showExportSheet = true
                    } label: {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                                .foregroundStyle(.blue)
                                .frame(width: 36, height: 36)
                                .background(Color.blue.opacity(0.15))
                                .clipShape(Circle())

                            Text("Export Data")
                                .font(.subheadline.bold())

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(16)
                    }
                    .buttonStyle(.plain)

                    // Footer
                    VStack(spacing: 4) {
                        Text("Caffeine Tracker v1.0")
                            .font(.caption.bold())
                        Text("Track your daily caffeine intake with smart insights")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 20)
                }
                .padding(.horizontal)
                .padding(.bottom, 100)
            }
            .navigationTitle("Settings")
            .onAppear { limitText = "\(viewModel.dailyLimit)" }
            .sheet(isPresented: $showExportSheet) {
                NavigationStack {
                    ScrollView {
                        Text(exportedJSON)
                            .font(.system(.caption, design: .monospaced))
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .navigationTitle("Exported Data")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Done") { showExportSheet = false }
                        }
                        ToolbarItem(placement: .topBarLeading) {
                            ShareLink(item: exportedJSON) {
                                Label("Share", systemImage: "square.and.arrow.up")
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Expandable Settings Card

    private func settingsCard<Content: View>(
        icon: String,
        iconColor: Color,
        title: String,
        subtitle: String,
        isExpanded: Binding<Bool>,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.25)) { isExpanded.wrappedValue.toggle() }
            } label: {
                HStack {
                    Image(systemName: icon)
                        .foregroundStyle(iconColor)
                        .frame(width: 36, height: 36)
                        .background(iconColor.opacity(0.15))
                        .clipShape(Circle())

                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(.subheadline.bold())
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .rotationEffect(.degrees(isExpanded.wrappedValue ? 90 : 0))
                }
            }
            .buttonStyle(.plain)
            .padding()

            if isExpanded.wrappedValue {
                Divider()
                    .padding(.horizontal)
                content()
                    .padding()
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(.ultraThinMaterial)
        .cornerRadius(16)
        .clipped()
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
    SettingsView()
        .environment(CaffeineViewModel())
}
