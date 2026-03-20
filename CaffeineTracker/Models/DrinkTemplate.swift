import Foundation

struct DrinkTemplate: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var caffeineMg: Int
    var volumeMl: Int
    var category: DrinkCategory
    var isCustom: Bool = false

    static let defaultDrinks: [DrinkTemplate] = [
        // Coffee
        DrinkTemplate(name: "Espresso", caffeineMg: 80, volumeMl: 30, category: .coffee),
        DrinkTemplate(name: "Double Espresso", caffeineMg: 150, volumeMl: 60, category: .coffee),
        DrinkTemplate(name: "Latte", caffeineMg: 75, volumeMl: 350, category: .coffee),
        DrinkTemplate(name: "Cappuccino", caffeineMg: 75, volumeMl: 180, category: .coffee),
        DrinkTemplate(name: "Americano", caffeineMg: 95, volumeMl: 240, category: .coffee),
        DrinkTemplate(name: "Cold Brew", caffeineMg: 200, volumeMl: 350, category: .coffee),
        // Tea
        DrinkTemplate(name: "Green Tea", caffeineMg: 28, volumeMl: 240, category: .tea),
        DrinkTemplate(name: "Black Tea", caffeineMg: 47, volumeMl: 240, category: .tea),
        DrinkTemplate(name: "Matcha", caffeineMg: 70, volumeMl: 240, category: .tea),
        // Energy
        DrinkTemplate(name: "Energy Drink", caffeineMg: 120, volumeMl: 250, category: .energy),
        DrinkTemplate(name: "Pre-Workout", caffeineMg: 200, volumeMl: 300, category: .energy),
        // Soda
        DrinkTemplate(name: "Cola", caffeineMg: 34, volumeMl: 330, category: .soda),
        DrinkTemplate(name: "Diet Cola", caffeineMg: 46, volumeMl: 330, category: .soda),
    ]
}
