import SwiftUI
import SwiftData

@main
struct MyFirstAppApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Transaction.self,
            Category.self,
            Account.self,
            Budget.self,
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    seedDefaultsIfNeeded()
                    #if DEBUG
                    seedDebugDataIfNeeded()
                    #endif
                }
        }
        .modelContainer(sharedModelContainer)
    }

    #if DEBUG
    private func seedDebugDataIfNeeded() {
        let context = sharedModelContainer.mainContext
        let txCount = (try? context.fetchCount(FetchDescriptor<Transaction>())) ?? 0
        guard txCount == 0 else { return }

        let categories = (try? context.fetch(FetchDescriptor<Category>())) ?? []
        let accounts   = (try? context.fetch(FetchDescriptor<Account>())) ?? []
        guard !categories.isEmpty, !accounts.isEmpty else { return }

        func cat(_ name: String) -> Category? { categories.first { $0.name == name } }
        guard let cash = accounts.first(where: { $0.accountType == .cash }) else { return }

        // 多加兩個帳戶
        let bank = Account(name: "玉山銀行", accountType: .bank, balance: 120000)
        let card = Account(name: "國泰信用卡", accountType: .creditCard, balance: 8500)
        context.insert(bank)
        context.insert(card)

        let calendar = Calendar.current
        let now = Date()
        func daysAgo(_ n: Int) -> Date { calendar.date(byAdding: .day, value: -n, to: now) ?? now }

        // (金額, 類型, 分類名, 備註, 幾天前)
        let samples: [(Double, TransactionType, String, String, Int)] = [
            (55000, .income,  "薪資",   "八月薪資",    1),
            ( 8000, .income,  "投資收益", "ETF 股息",  10),
            (  380, .expense, "飲食",   "早餐",        0),
            (  120, .expense, "飲食",   "珍奶",        0),
            (  250, .expense, "飲食",   "午餐",        1),
            (  450, .expense, "飲食",   "晚餐聚會",    2),
            ( 1200, .expense, "交通",   "加油",        1),
            ( 3200, .expense, "購物",   "夏季服飾",    3),
            (  580, .expense, "娛樂",   "電影票",      4),
            (  800, .expense, "醫療",   "健檢",        5),
            ( 2400, .expense, "帳單",   "電話費",      6),
            ( 1800, .expense, "居家",   "家用品",      8),
            (  350, .expense, "教育",   "線上課程",   12),
            ( 4500, .expense, "旅遊",   "週末小旅行", 15),
        ]

        for (amount, type, catName, note, days) in samples {
            let tx = Transaction(
                amount: amount,
                transactionType: type,
                note: note,
                date: daysAgo(days),
                category: cat(catName),
                account: cash
            )
            context.insert(tx)
            switch type {
            case .income:  cash.balance += amount
            case .expense: cash.balance -= amount
            case .transfer: break
            }
        }

        try? context.save()
    }
    #endif

    private func seedDefaultsIfNeeded() {
        let context = sharedModelContainer.mainContext
        let count = (try? context.fetchCount(FetchDescriptor<Category>())) ?? 0
        guard count == 0 else { return }

        let defaults = Category.defaultExpenseCategories + Category.defaultIncomeCategories
        defaults.forEach { context.insert($0) }

        context.insert(Account(name: "現金", accountType: .cash, balance: 0))
        try? context.save()
    }
}
