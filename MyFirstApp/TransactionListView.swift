import SwiftUI
import SwiftData

struct TransactionListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Transaction.date, order: .reverse) private var transactions: [Transaction]

    @State private var showingAddTransaction = false
    @State private var editingTransaction: Transaction?
    @State private var selectedFilter: FilterType = .all
    @State private var searchText: String = ""

    enum FilterType: String, CaseIterable {
        case all = "全部"
        case income = "收入"
        case expense = "支出"
    }

    private var filtered: [Transaction] {
        let base: [Transaction]
        switch selectedFilter {
        case .all:     base = transactions
        case .income:  base = transactions.filter { $0.transactionType == .income }
        case .expense: base = transactions.filter { $0.transactionType == .expense }
        }
        guard !searchText.isEmpty else { return base }
        return base.filter {
            $0.note.localizedCaseInsensitiveContains(searchText) ||
            ($0.category?.name.localizedCaseInsensitiveContains(searchText) ?? false) ||
            ($0.account?.name.localizedCaseInsensitiveContains(searchText) ?? false)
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
                        Text(searchText.isEmpty ? "尚無記錄" : "沒有符合的結果")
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
                                        .swipeActions(edge: .leading) {
                                            Button { editingTransaction = transaction } label: {
                                                Label("編輯", systemImage: "pencil")
                                            }
                                            .tint(.blue)
                                        }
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
            .searchable(text: $searchText, prompt: "搜尋備註、分類、帳戶")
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
            .sheet(item: $editingTransaction) { t in
                AddTransactionView(existingTransaction: t)
            }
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
        case .income:   return "arrow.up.circle"
        case .expense:  return "arrow.down.circle"
        case .transfer: return "arrow.left.arrow.right"
        }
    }

    private var amountColor: Color {
        switch transaction.transactionType {
        case .income:   return .green
        case .expense:  return .red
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
