import SwiftUI
import SwiftData

struct TransactionListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Transaction.date, order: .reverse) private var transactions: [Transaction]

    @State private var showingAddTransaction = false
    @State private var selectedFilter: FilterType = .all

    enum FilterType: String, CaseIterable {
        case all = "全部"
        case income = "收入"
        case expense = "支出"
    }

    private var filtered: [Transaction] {
        switch selectedFilter {
        case .all: return transactions
        case .income: return transactions.filter { $0.transactionType == .income }
        case .expense: return transactions.filter { $0.transactionType == .expense }
        }
    }

    private var grouped: [(Date, [Transaction])] {
        let calendar = Calendar.current
        var dict: [Date: [Transaction]] = [:]
        for t in filtered {
            let day = calendar.startOfDay(for: t.date)
            dict[day, default: []].append(t)
        }
        return dict.sorted { $0.key > $1.key }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("篩選", selection: $selectedFilter) {
                    ForEach(FilterType.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.vertical, 8)

                if filtered.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "tray")
                            .font(.system(size: 50))
                            .foregroundStyle(.secondary)
                        Text("尚無記錄")
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                } else {
                    List {
                        ForEach(grouped, id: \.0) { day, dayTransactions in
                            Section {
                                ForEach(dayTransactions) { transaction in
                                    TransactionRowView(transaction: transaction)
                                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                                }
                                .onDelete { offsets in
                                    deleteTransactions(from: dayTransactions, at: offsets)
                                }
                            } header: {
                                Text(day, format: .dateTime.year().month().day())
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("交易記錄")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showingAddTransaction = true } label: {
                        Image(systemName: "plus.circle.fill").font(.title2)
                    }
                }
            }
            .sheet(isPresented: $showingAddTransaction) {
                AddTransactionView()
            }
        }
    }

    private func deleteTransactions(from group: [Transaction], at offsets: IndexSet) {
        for index in offsets {
            let transaction = group[index]
            transaction.reverseFromAccounts()
            modelContext.delete(transaction)
        }
    }
}

struct TransactionRowView: View {
    let transaction: Transaction

    private var categoryColor: Color {
        Color(hex: transaction.category?.colorHex ?? "#C0C0C0") ?? .gray
    }

    private var categoryIcon: String {
        transaction.category?.icon ?? defaultIcon
    }

    private var defaultIcon: String {
        switch transaction.transactionType {
        case .income: return "arrow.up.circle"
        case .expense: return "arrow.down.circle"
        case .transfer: return "arrow.left.arrow.right"
        }
    }

    private var amountColor: Color {
        switch transaction.transactionType {
        case .income: return .green
        case .expense: return .red
        case .transfer: return .primary
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(categoryColor.opacity(0.2))
                    .frame(width: 42, height: 42)
                Image(systemName: categoryIcon)
                    .font(.system(size: 18))
                    .foregroundStyle(categoryColor)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(transaction.category?.name ?? transaction.account?.name ?? "記錄")
                    .font(.subheadline.weight(.medium))
                if !transaction.note.isEmpty {
                    Text(transaction.note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                } else if let accountName = transaction.account?.name {
                    Text(accountName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 3) {
                Text("\(transaction.transactionType.sign)\(transaction.amount.toCurrencyString())")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(amountColor)
                Text(transaction.date, style: .time)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
    }
}
