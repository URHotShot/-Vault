import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem { Label("總覽", systemImage: "house.fill") }

            TransactionListView()
                .tabItem { Label("交易", systemImage: "list.bullet") }

            StatisticsView()
                .tabItem { Label("統計", systemImage: "chart.pie.fill") }

            AccountsView()
                .tabItem { Label("帳戶", systemImage: "creditcard.fill") }

            SettingsView()
                .tabItem { Label("設定", systemImage: "gearshape.fill") }
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Transaction.self, Category.self, Account.self, Budget.self,
        configurations: config
    )
    let ctx = container.mainContext

    // 帳戶
    let bank = Account(name: "玉山銀行", accountType: .bank, balance: 85000)
    let cash = Account(name: "現金", accountType: .cash, balance: 3200)
    let invest = Account(name: "台積電股票", accountType: .investment, balance: 120000)
    let card = Account(name: "信用卡", accountType: .creditCard, balance: 12000)
    [bank, cash, invest, card].forEach { ctx.insert($0) }

    // 分類
    let food = Category(name: "飲食", icon: "fork.knife", colorHex: "#FF6B6B", categoryType: .expense)
    let transport = Category(name: "交通", icon: "car.fill", colorHex: "#4ECDC4", categoryType: .expense)
    let shopping = Category(name: "購物", icon: "bag.fill", colorHex: "#45B7D1", categoryType: .expense)
    let salary = Category(name: "薪資", icon: "banknote", colorHex: "#2ECC71", categoryType: .income)
    [food, transport, shopping, salary].forEach { ctx.insert($0) }

    // 交易
    let calendar = Calendar.current
    let today = Date()
    let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
    let lastWeek = calendar.date(byAdding: .day, value: -5, to: today)!

    let t1 = Transaction(amount: 280, transactionType: .expense, note: "午餐", date: today, category: food, account: cash)
    let t2 = Transaction(amount: 60, transactionType: .expense, note: "捷運", date: today, category: transport, account: cash)
    let t3 = Transaction(amount: 1200, transactionType: .expense, note: "網購", date: yesterday, category: shopping, account: card)
    let t4 = Transaction(amount: 55000, transactionType: .income, note: "八月薪資", date: lastWeek, category: salary, account: bank)
    [t1, t2, t3, t4].forEach {
        ctx.insert($0)
        $0.applyToAccounts()
    }

    return ContentView()
        .modelContainer(container)
}
