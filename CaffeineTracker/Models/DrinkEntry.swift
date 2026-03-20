import Foundation

enum DrinkCategory: String, CaseIterable, Codable {
    case coffee = "Coffee"
    case tea = "Tea"
    case energy = "Energy"
    case soda = "Soda"
    case other = "Other"

    var icon: String {
        switch self {
        case .coffee: return "cup.and.saucer.fill"
        case .tea: return "leaf.fill"
        case .energy: return "bolt.fill"
        case .soda: return "waterbottle.fill"
        case .other: return "mug.fill"
        }
    }

    var color: String {
        switch self {
        case .coffee: return "brown"
        case .tea: return "green"
        case .energy: return "yellow"
        case .soda: return "blue"
        case .other: return "gray"
        }
    }
}

struct DrinkEntry: Identifiable, Codable {
    var id = UUID()
    var name: String
    var caffeineMg: Int
    var volumeMl: Int
    var date: Date
    var category: DrinkCategory
}
