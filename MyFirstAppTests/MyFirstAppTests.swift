import Testing
import SwiftData
import SwiftUI
@testable import MyFirstApp

// MARK: - Helpers

private func makeContainer() throws -> ModelContainer {
    let schema = Schema([Transaction.self, Category.self, Account.self, Budget.self])
    let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    return try ModelContainer(for: schema, configurations: [config])
}

// MARK: - 帳戶與交易測試

@Suite("帳戶與交易")
@MainActor
struct AccountTransactionTests {
    let container: ModelContainer
    let context: ModelContext
    let cash: Account
    let food: MyFirstApp.Category
    let salary: MyFirstApp.Category

    init() throws {
        container = try makeContainer()
        context = ModelContext(container)

        cash = Account(name: "現金", accountType: .cash, balance: 10000)
        context.insert(cash)

        food = MyFirstApp.Category(name: "飲食", icon: "fork.knife", colorHex: "#FF6B6B", categoryType: .expense)
        salary = MyFirstApp.Category(name: "薪資", icon: "briefcase.fill", colorHex: "#2ECC71", categoryType: .income)
        context.insert(food)
        context.insert(salary)
        try context.save()
    }

    @Test("收入後餘額增加")
    func incomeIncreasesBalance() {
        cash.balance += 50000
        #expect(cash.balance == 60000)
    }

    @Test("支出後餘額減少")
    func expenseDecreasesBalance() {
        cash.balance -= 150
        #expect(cash.balance == 9850)
    }

    @Test("轉帳後來源減少、目標增加")
    func transferUpdatesBothAccounts() throws {
        let bank = Account(name: "銀行", accountType: .bank, balance: 50000)
        context.insert(bank)
        let amount = 5000.0
        cash.balance -= amount
        bank.balance += amount
        #expect(cash.balance == 5000)
        #expect(bank.balance == 55000)
    }

    @Test("TransactionType 顯示名稱")
    func transactionTypeDisplayNames() {
        #expect(TransactionType.income.displayName == "收入")
        #expect(TransactionType.expense.displayName == "支出")
        #expect(TransactionType.transfer.displayName == "轉帳")
    }

    @Test("TransactionType 符號")
    func transactionTypeSigns() {
        #expect(TransactionType.income.sign == "+")
        #expect(TransactionType.expense.sign == "-")
        #expect(TransactionType.transfer.sign == "")
    }
}

// MARK: - 帳戶類型測試

@Suite("帳戶類型")
struct AccountTypeTests {

    @Test("資產類型判斷")
    func assetTypes() {
        #expect(AccountType.cash.isAsset)
        #expect(AccountType.bank.isAsset)
        #expect(AccountType.investment.isAsset)
        #expect(AccountType.crypto.isAsset)
        #expect(AccountType.realEstate.isAsset)
        #expect(AccountType.other.isAsset)
    }

    @Test("負債類型判斷")
    func liabilityTypes() {
        #expect(!AccountType.creditCard.isAsset)
        #expect(!AccountType.loan.isAsset)
    }

    @Test("顯示名稱")
    func displayNames() {
        #expect(AccountType.cash.displayName == "現金")
        #expect(AccountType.bank.displayName == "銀行")
        #expect(AccountType.creditCard.displayName == "信用卡")
        #expect(AccountType.investment.displayName == "投資")
    }
}

// MARK: - 淨資產計算測試

@Suite("淨資產計算")
@MainActor
struct NetWorthTests {
    let container: ModelContainer
    let context: ModelContext

    init() throws {
        container = try makeContainer()
        context = ModelContext(container)
    }

    @Test("淨資產 = 總資產 - 總負債")
    func netWorthCalculation() {
        let cash  = Account(name: "現金",   accountType: .cash,       balance: 50000)
        let bank  = Account(name: "銀行",   accountType: .bank,       balance: 120000)
        let loan  = Account(name: "貸款",   accountType: .loan,       balance: 30000)
        let card  = Account(name: "信用卡", accountType: .creditCard,  balance: 8000)
        [cash, bank, loan, card].forEach { context.insert($0) }

        let accounts = [cash, bank, loan, card]
        let assets      = accounts.filter { !$0.isLiability }.reduce(0) { $0 + $1.balance }
        let liabilities = accounts.filter {  $0.isLiability }.reduce(0) { $0 + $1.balance }

        #expect(assets      == 170000)
        #expect(liabilities == 38000)
        #expect(assets - liabilities == 132000)
    }

    @Test("全為資產時負債為零")
    func noLiabilities() {
        let acc = Account(name: "現金", accountType: .cash, balance: 5000)
        context.insert(acc)
        let liabilities = [acc].filter { $0.isLiability }.reduce(0) { $0 + $1.balance }
        #expect(liabilities == 0)
    }
}

// MARK: - 預算測試

@Suite("預算計算")
@MainActor
struct BudgetTests {
    let container: ModelContainer
    let context: ModelContext

    init() throws {
        container = try makeContainer()
        context = ModelContext(container)
    }

    @Test("初始預算尚未使用")
    func initialBudget() {
        let budget = Budget(amount: 10000, month: Date())
        context.insert(budget)
        #expect(budget.spentAmount == 0)
        #expect(budget.remainingAmount == 10000)
        #expect(budget.progress == 0)
    }

    @Test("預算為零時進度不崩潰")
    func zeroBudgetProgress() {
        let budget = Budget(amount: 0, month: Date())
        context.insert(budget)
        #expect(budget.progress == 0)
    }
}

// MARK: - Color Hex 測試

@Suite("Color 工具")
struct ColorTests {

    @Test("有效 Hex 轉換成功")
    func validHex() {
        #expect(Color(hex: "#FF6B6B") != nil)
        #expect(Color(hex: "#2ECC71") != nil)
        #expect(Color(hex: "4A90E2")  != nil)
    }

    @Test("無效 Hex 回傳 nil")
    func invalidHex() {
        #expect(Color(hex: "ZZZZZZ") == nil)
        #expect(Color(hex: "")       == nil)
    }

    @Test("金額格式化包含數字")
    func currencyFormatting() {
        let result = (1234.0).toCurrencyString()
        #expect(result.contains("1,234") || result.contains("1234"))
    }

    @Test("零金額格式化不崩潰")
    func zeroCurrencyFormatting() {
        let result = (0.0).toCurrencyString()
        #expect(!result.isEmpty)
    }
}
