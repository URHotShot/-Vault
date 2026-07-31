import SwiftUI
import SwiftData

struct AddTransactionView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query private var accounts: [Account]
    @Query private var categories: [Category]

    @State private var amountText: String = ""
    @State private var transactionType: TransactionType = .expense
    @State private var selectedCategory: Category?
    @State private var selectedAccount: Account?
    @State private var selectedToAccount: Account?
    @State private var note: String = ""
    @State private var date: Date = Date()

    private var filteredCategories: [Category] {
        categories.filter { $0.categoryType == (transactionType == .income ? .income : .expense) }
    }

    private var canSave: Bool {
        guard let v = Double(amountText), v > 0, selectedAccount != nil else { return false }
        if transactionType == .transfer { return selectedToAccount != nil }
        return selectedCategory != nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("類型", selection: $transactionType) {
                        Text("支出").tag(TransactionType.expense)
                        Text("收入").tag(TransactionType.income)
                        Text("轉帳").tag(TransactionType.transfer)
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: transactionType) { _, _ in selectedCategory = nil }
                }

                Section("金額") {
                    HStack {
                        Text("NT$").foregroundStyle(.secondary)
                        TextField("0", text: $amountText)
                            .keyboardType(.numberPad)
                            .font(.title2.weight(.semibold))
                    }
                }

                if transactionType != .transfer {
                    Section("分類") {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(filteredCategories) { category in
                                    CategoryButton(
                                        category: category,
                                        isSelected: selectedCategory === category
                                    ) {
                                        selectedCategory = category
                                    }
                                }
                            }
                            .padding(.vertical, 6)
                        }
                    }
                }

                Section(transactionType == .transfer ? "從帳戶" : "帳戶") {
                    if accounts.isEmpty {
                        Text("請先在帳戶頁面新增帳戶")
                            .foregroundStyle(.secondary)
                            .font(.subheadline)
                    } else {
                        Picker("選擇帳戶", selection: $selectedAccount) {
                            Text("請選擇").tag(nil as Account?)
                            ForEach(accounts) { account in
                                Label(account.name, systemImage: account.accountType.icon)
                                    .tag(account as Account?)
                            }
                        }
                    }
                }

                if transactionType == .transfer {
                    Section("到帳戶") {
                        Picker("選擇目標帳戶", selection: $selectedToAccount) {
                            Text("請選擇").tag(nil as Account?)
                            ForEach(accounts.filter { $0.persistentModelID != selectedAccount?.persistentModelID }) { account in
                                Label(account.name, systemImage: account.accountType.icon)
                                    .tag(account as Account?)
                            }
                        }
                    }
                }

                Section("詳細資料") {
                    DatePicker("日期", selection: $date, displayedComponents: [.date, .hourAndMinute])
                    TextField("備註（選填）", text: $note)
                }
            }
            .navigationTitle("新增記錄")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("儲存") { save() }
                        .disabled(!canSave)
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private func save() {
        guard let amount = Double(amountText), amount > 0,
              let account = selectedAccount else { return }

        let transaction = Transaction(
            amount: amount,
            transactionType: transactionType,
            note: note,
            date: date,
            category: transactionType != .transfer ? selectedCategory : nil,
            account: account,
            toAccount: transactionType == .transfer ? selectedToAccount : nil
        )

        modelContext.insert(transaction)
        transaction.applyToAccounts()
        dismiss()
    }
}

struct CategoryButton: View {
    let category: Category
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(isSelected ? category.color : category.color.opacity(0.15))
                        .frame(width: 50, height: 50)
                    Image(systemName: category.icon)
                        .font(.system(size: 22))
                        .foregroundStyle(isSelected ? .white : category.color)
                }
                Text(category.name)
                    .font(.caption2)
                    .foregroundStyle(isSelected ? category.color : .secondary)
                    .lineLimit(1)
            }
        }
        .buttonStyle(.plain)
        .frame(width: 64)
    }
}
