import Foundation
import SwiftData

enum TransactionType: String, Codable {
    case income = "income"
    case expense = "expense"
    case transfer = "transfer"

    var displayName: String {
        switch self {
        case .income: return "收入"
        case .expense: return "支出"
        case .transfer: return "轉帳"
        }
    }

    var sign: String {
        switch self {
        case .income: return "+"
        case .expense: return "-"
        case .transfer: return ""
        }
    }
}

@Model
final class Transaction {
    var amount: Double
    var transactionType: TransactionType
    var note: String
    var date: Date
    var category: Category?
    var account: Account?
    var toAccount: Account?

    init(
        amount: Double,
        transactionType: TransactionType,
        note: String = "",
        date: Date = Date(),
        category: Category? = nil,
        account: Account? = nil,
        toAccount: Account? = nil
    ) {
        self.amount = amount
        self.transactionType = transactionType
        self.note = note
        self.date = date
        self.category = category
        self.account = account
        self.toAccount = toAccount
    }

    // Single source of truth for balance mutation — apply when saving a transaction.
    func applyToAccounts() {
        guard let account = account else { return }
        switch transactionType {
        case .income:   account.balance += amount
        case .expense:  account.balance -= amount
        case .transfer:
            account.balance -= amount
            toAccount?.balance += amount
        }
    }

    // Mirror of applyToAccounts — call before deleting a transaction.
    func reverseFromAccounts() {
        guard let account = account else { return }
        switch transactionType {
        case .income:   account.balance -= amount
        case .expense:  account.balance += amount
        case .transfer:
            account.balance += amount
            toAccount?.balance -= amount
        }
    }
}
