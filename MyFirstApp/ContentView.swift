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
    ContentView()
        .modelContainer(for: [Transaction.self, Category.self, Account.self, Budget.self], inMemory: true)
}
