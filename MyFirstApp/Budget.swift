import Foundation
import SwiftData

@Model
final class Budget {
    var amount: Double
    var month: Date
    var category: Category?

    init(amount: Double, month: Date, category: Category? = nil) {
        self.amount = amount
        self.month = month
        self.category = category
    }

    var spentAmount: Double {
        guard let category = category else { return 0 }
        let calendar = Calendar.current
        return category.transactions
            .filter {
                $0.transactionType == .expense &&
                calendar.isDate($0.date, equalTo: month, toGranularity: .month)
            }
            .reduce(0) { $0 + $1.amount }
    }

    var remainingAmount: Double {
        amount - spentAmount
    }

    var progress: Double {
        guard amount > 0 else { return 0 }
        return min(spentAmount / amount, 1.0)
    }
}
