import Foundation
import SwiftData
import SwiftUI

enum AccountType: String, Codable, CaseIterable {
    case cash = "cash"
    case bank = "bank"
    case creditCard = "creditCard"
    case investment = "investment"
    case crypto = "crypto"
    case realEstate = "realEstate"
    case loan = "loan"
    case other = "other"

    var displayName: String {
        switch self {
        case .cash: return "現金"
        case .bank: return "銀行"
        case .creditCard: return "信用卡"
        case .investment: return "投資"
        case .crypto: return "加密貨幣"
        case .realEstate: return "不動產"
        case .loan: return "貸款"
        case .other: return "其他"
        }
    }

    var icon: String {
        switch self {
        case .cash: return "banknote"
        case .bank: return "building.columns"
        case .creditCard: return "creditcard"
        case .investment: return "chart.line.uptrend.xyaxis"
        case .crypto: return "bitcoinsign.circle"
        case .realEstate: return "house"
        case .loan: return "arrow.down.circle"
        case .other: return "wallet.pass"
        }
    }

    var isAsset: Bool {
        switch self {
        case .cash, .bank, .investment, .crypto, .realEstate, .other: return true
        case .creditCard, .loan: return false
        }
    }
}

@Model
final class Account {
    var name: String
    var accountType: AccountType
    var balance: Double
    var currency: String
    var colorHex: String
    var createdAt: Date

    // Cascade delete ensures transactions are removed when account is deleted,
    // preventing orphaned records with nil account references.
    @Relationship(deleteRule: .cascade, inverse: \Transaction.account)
    var transactions: [Transaction] = []

    init(name: String, accountType: AccountType, balance: Double = 0, currency: String = "TWD", colorHex: String = "#4A90E2") {
        self.name = name
        self.accountType = accountType
        self.balance = balance
        self.currency = currency
        self.colorHex = colorHex
        self.createdAt = Date()
    }

    var color: Color {
        Color(hex: colorHex) ?? .blue
    }

    var isLiability: Bool {
        !accountType.isAsset
    }
}
