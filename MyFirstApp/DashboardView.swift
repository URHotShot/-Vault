import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var accounts: [Account]
    @Query(sort: \Transaction.date, order: .reverse) private var allTransactions: [Transaction]

    @State private var showingAddTransaction = false

    private var totalAssets: Double {
        accounts.filter { !$0.isLiability }.reduce(0) { $0 + $1.balance }
    }

    private var totalLiabilities: Double {
        accounts.filter { $0.isLiability }.reduce(0) { $0 + $1.balance }
    }

    private var netWorth: Double {
        totalAssets - totalLiabilities
    }

    private var recentTransactions: [Transaction] {
        Array(allTransactions.prefix(5))
    }

    // Single pass over allTransactions instead of two separate O(n) scans.
    private var monthlyStats: (income: Double, expense: Double) {
        let calendar = Calendar.current
        let now = Date()
        var income = 0.0
        var expense = 0.0
        for t in allTransactions {
            guard calendar.isDate(t.date, equalTo: now, toGranularity: .month) else { continue }
            switch t.transactionType {
            case .income:   income += t.amount
            case .expense:  expense += t.amount
            case .transfer: break
            }
        }
        return (income, expense)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    netWorthCard
                    monthlySummaryRow
                    recentTransactionsSection
                }
                .padding()
            }
            .navigationTitle("總覽")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showingAddTransaction = true } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .sheet(isPresented: $showingAddTransaction) {
                AddTransactionView()
            }
        }
    }

    private var netWorthCard: some View {
        VStack(spacing: 16) {
            VStack(spacing: 4) {
                Text("淨資產")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(netWorth.toCurrencyString())
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundStyle(netWorth >= 0 ? Color.primary : Color.red)
            }

            Divider()

            HStack {
                VStack(spacing: 4) {
                    Text("總資產")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(totalAssets.toCurrencyString())
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.green)
                }
                Spacer()
                VStack(spacing: 4) {
                    Text("總負債")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(totalLiabilities.toCurrencyString())
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.red)
                }
            }
        }
        .padding(20)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var monthlySummaryRow: some View {
        let stats = monthlyStats
        return HStack(spacing: 12) {
            summaryCard(title: "本月收入", amount: stats.income, color: .green, icon: "arrow.up.circle.fill")
            summaryCard(title: "本月支出", amount: stats.expense, color: .red, icon: "arrow.down.circle.fill")
        }
    }

    private func summaryCard(title: String, amount: Double, color: Color, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon).foregroundStyle(color)
                Text(title).font(.caption).foregroundStyle(.secondary)
            }
            Text(amount.toCurrencyString())
                .font(.title3.weight(.semibold))
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var recentTransactionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("最近記錄").font(.headline)
                Spacer()
                NavigationLink("查看全部") { AllTransactionsListView() }
                    .font(.subheadline)
            }

            if allTransactions.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "tray")
                        .font(.system(size: 40))
                        .foregroundStyle(.secondary)
                    Text("還沒有任何記錄")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("點擊右上角 + 開始記帳")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                .frame(maxWidth: .infinity)
                .padding(30)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            } else {
                let recent = recentTransactions
                VStack(spacing: 0) {
                    ForEach(recent) { transaction in
                        TransactionRowView(transaction: transaction)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                        if transaction.persistentModelID != recent.last?.persistentModelID {
                            Divider().padding(.leading, 68)
                        }
                    }
                }
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        }
    }
}

private struct AllTransactionsListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Transaction.date, order: .reverse) private var transactions: [Transaction]
    @State private var editingTransaction: Transaction?

    private var grouped: [(Date, [Transaction])] {
        let calendar = Calendar.current
        var dict: [Date: [Transaction]] = [:]
        for t in transactions {
            let day = calendar.startOfDay(for: t.date)
            dict[day, default: []].append(t)
        }
        return dict.sorted { $0.key > $1.key }
    }

    var body: some View {
        List {
            ForEach(grouped, id: \.0) { day, dayTransactions in
                Section(header: Text(day, format: .dateTime.year().month().day())) {
                    ForEach(dayTransactions) { transaction in
                        TransactionRowView(transaction: transaction)
                            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                            .contentShape(Rectangle())
                            .onTapGesture { editingTransaction = transaction }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    transaction.reverseFromAccounts()
                                    modelContext.delete(transaction)
                                } label: {
                                    Label("刪除", systemImage: "trash")
                                }
                            }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("全部記錄")
        .sheet(item: $editingTransaction) { t in
            AddTransactionView(existingTransaction: t)
        }
    }
}
