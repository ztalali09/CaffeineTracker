import SwiftUI

struct DrinkRowView: View {
    let drink: DrinkEntry
    var onDelete: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: drink.category.icon)
                .font(.body)
                .foregroundStyle(categoryColor)
                .frame(width: 36, height: 36)
                .background(categoryColor.opacity(0.15))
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

            if let onDelete {
                Button {
                    withAnimation { onDelete() }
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
        }
        .padding(12)
        .background(.ultraThinMaterial)
        .cornerRadius(14)
    }

    private var categoryColor: Color {
        switch drink.category {
        case .coffee: return .brown
        case .tea: return .green
        case .energy: return .yellow
        case .soda: return .blue
        case .other: return .gray
        }
    }
}

#Preview {
    DrinkRowView(
        drink: DrinkEntry(name: "Espresso", caffeineMg: 80, volumeMl: 30, date: Date(), category: .coffee),
        onDelete: {}
    )
    .padding()
}
