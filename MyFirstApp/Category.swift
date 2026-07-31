import Foundation
import SwiftData
import SwiftUI

enum CategoryType: String, Codable {
    case income = "income"
    case expense = "expense"
}

@Model
final class Category {
    var name: String
    var icon: String
    var colorHex: String
    var categoryType: CategoryType
    var isDefault: Bool

    @Relationship(inverse: \Transaction.category)
    var transactions: [Transaction] = []

    init(name: String, icon: String, colorHex: String, categoryType: CategoryType, isDefault: Bool = false) {
        self.name = name
        self.icon = icon
        self.colorHex = colorHex
        self.categoryType = categoryType
        self.isDefault = isDefault
    }

    var color: Color {
        Color(hex: colorHex) ?? .blue
    }

    static var defaultExpenseCategories: [Category] {
        [
            Category(name: "飲食", icon: "fork.knife", colorHex: "#FF6B6B", categoryType: .expense, isDefault: true),
            Category(name: "交通", icon: "car.fill", colorHex: "#4ECDC4", categoryType: .expense, isDefault: true),
            Category(name: "購物", icon: "bag.fill", colorHex: "#45B7D1", categoryType: .expense, isDefault: true),
            Category(name: "居家", icon: "house.fill", colorHex: "#96CEB4", categoryType: .expense, isDefault: true),
            Category(name: "娛樂", icon: "gamecontroller.fill", colorHex: "#FFB347", categoryType: .expense, isDefault: true),
            Category(name: "醫療", icon: "cross.fill", colorHex: "#DDA0DD", categoryType: .expense, isDefault: true),
            Category(name: "教育", icon: "book.fill", colorHex: "#87CEEB", categoryType: .expense, isDefault: true),
            Category(name: "旅遊", icon: "airplane", colorHex: "#F4A460", categoryType: .expense, isDefault: true),
            Category(name: "帳單", icon: "doc.text.fill", colorHex: "#B0C4DE", categoryType: .expense, isDefault: true),
            Category(name: "其他", icon: "ellipsis.circle.fill", colorHex: "#C0C0C0", categoryType: .expense, isDefault: true),
        ]
    }

    static var defaultIncomeCategories: [Category] {
        [
            Category(name: "薪資", icon: "briefcase.fill", colorHex: "#2ECC71", categoryType: .income, isDefault: true),
            Category(name: "投資收益", icon: "chart.line.uptrend.xyaxis", colorHex: "#3498DB", categoryType: .income, isDefault: true),
            Category(name: "獎金", icon: "star.fill", colorHex: "#F39C12", categoryType: .income, isDefault: true),
            Category(name: "租金收入", icon: "building.2.fill", colorHex: "#9B59B6", categoryType: .income, isDefault: true),
            Category(name: "其他收入", icon: "plus.circle.fill", colorHex: "#1ABC9C", categoryType: .income, isDefault: true),
        ]
    }
}
