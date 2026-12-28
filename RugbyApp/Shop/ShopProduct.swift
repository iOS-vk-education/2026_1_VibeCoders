enum ShopCategory: String, CaseIterable {
    case boots = "Бутсы"
    case balls = "Мячи"
    case kit = "Форма"
    case tees = "Подставки"
}

struct ShopProduct: Identifiable {
    let id: Int
    let name: String
    let category: ShopCategory
    let price: Int
    let imageName: String
    let details: String

    static let catalog = [
        ShopProduct(id: 1, name: "Бутсы Sprint", category: .boots, price: 7990,
                    imageName: "ShopBoots", details: "Для игры на натуральном газоне. Размеры 39–45."),
        ShopProduct(id: 2, name: "Мяч Match", category: .balls, price: 2490,
                    imageName: "ShopBall", details: "Регбийный мяч размера 5 с рельефным покрытием."),
        ShopProduct(id: 3, name: "Регбийка Club", category: .kit, price: 3490,
                    imageName: "ShopJersey", details: "Игровая футболка с коротким рукавом. Размеры S–XL."),
        ShopProduct(id: 4, name: "Подставка Kick", category: .tees, price: 890,
                    imageName: "ShopTee", details: "Гибкая подставка для ударов по мячу с земли.")
    ]

    static func products(in category: ShopCategory?) -> [ShopProduct] {
        guard let category else { return catalog }
        return catalog.filter { $0.category == category }
    }
}
