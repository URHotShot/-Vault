import SwiftUI
import SwiftData

struct AccountsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Account.createdAt) private var accounts: [Account]

    @State private var showingAddAccount = false
    @State private var editingAccount: Account?
    @State private var accountToDelete: Account?

    private var assets: [Account] { accounts.filter { !$0.isLiability } }
    private var liabilities: [Account] { accounts.filter { $0.isLiability } }
    private var totalAssets: Double { assets.reduce(0) { $0 + $1.balance } }
    private var totalLiabilities: Double { liabilities.reduce(0) { $0 + $1.balance } }
    private var netWorth: Double { totalAssets - totalLiabilities }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        Text("淨資產").font(.headline)
                        Spacer()
                        Text(netWorth.toCurrencyString())
                            .font(.title3.weight(.bold))
                            .foregroundStyle(netWorth >= 0 ? .green : .red)
                    }
                    .padding(.vertical, 4)
                }

                if !assets.isEmpty {
                    Section {
                        ForEach(assets) { account in
                            AccountRowView(account: account)
                                .contentShape(Rectangle())
                                .onTapGesture { editingAccount = account }
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button(role: .destructive) {
                                        accountToDelete = account
                                    } label: {
                                        Label("刪除", systemImage: "trash")
                                    }
                                }
                                .swipeActions(edge: .leading) {
                                    Button { editingAccount = account } label: {
                                        Label("編輯", systemImage: "pencil")
                                    }
                                    .tint(.blue)
                                }
                        }
                    } header: {
                        HStack {
                            Text("資產")
                            Spacer()
                            Text(totalAssets.toCurrencyString()).foregroundStyle(.secondary)
                        }
                    }
                }

                if !liabilities.isEmpty {
                    Section {
                        ForEach(liabilities) { account in
                            AccountRowView(account: account)
                                .contentShape(Rectangle())
                                .onTapGesture { editingAccount = account }
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button(role: .destructive) {
                                        accountToDelete = account
                                    } label: {
                                        Label("刪除", systemImage: "trash")
                                    }
                                }
                                .swipeActions(edge: .leading) {
                                    Button { editingAccount = account } label: {
                                        Label("編輯", systemImage: "pencil")
                                    }
                                    .tint(.blue)
                                }
                        }
                    } header: {
                        HStack {
                            Text("負債")
                            Spacer()
                            Text(totalLiabilities.toCurrencyString()).foregroundStyle(.secondary)
                        }
                    }
                }

                if accounts.isEmpty {
                    Section {
                        VStack(spacing: 12) {
                            Image(systemName: "creditcard").font(.system(size: 40)).foregroundStyle(.secondary)
                            Text("還沒有帳戶").foregroundStyle(.secondary)
                            Text("點擊右上角 + 新增帳戶").font(.caption).foregroundStyle(.tertiary)
                        }
                        .frame(maxWidth: .infinity).padding()
                    }
                }
            }
            .navigationTitle("帳戶")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showingAddAccount = true } label: {
                        Image(systemName: "plus.circle.fill").font(.title2)
                    }
                }
            }
            .sheet(isPresented: $showingAddAccount) {
                AddAccountView()
            }
            .sheet(item: $editingAccount) { account in
                AddAccountView(existingAccount: account)
            }
            .alert("確認刪除", isPresented: Binding(
                get: { accountToDelete != nil },
                set: { if !$0 { accountToDelete = nil } }
            )) {
                Button("刪除", role: .destructive) {
                    if let account = accountToDelete {
                        modelContext.delete(account)
                        accountToDelete = nil
                    }
                }
                Button("取消", role: .cancel) { accountToDelete = nil }
            } message: {
                if let account = accountToDelete {
                    Text("刪除帳戶「\(account.name)」將同時刪除所有相關交易記錄，此操作無法復原。")
                }
            }
        }
    }
}

struct AccountRowView: View {
    let account: Account

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(account.color.opacity(0.2))
                    .frame(width: 42, height: 42)
                Image(systemName: account.accountType.icon)
                    .font(.system(size: 18))
                    .foregroundStyle(account.color)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(account.name).font(.subheadline.weight(.medium))
                Text(account.accountType.displayName).font(.caption).foregroundStyle(.secondary)
            }

            Spacer()

            Text(account.balance.toCurrencyString())
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(account.isLiability ? .red : .primary)
        }
        .padding(.vertical, 2)
    }
}

private struct AccountTypeRow: View {
    let type: AccountType
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: type.icon)
                .frame(width: 24)
                .foregroundStyle(isSelected ? .blue : .secondary)
            Text(type.displayName)
                .foregroundStyle(isSelected ? .blue : .primary)
            Spacer()
            if isSelected {
                Image(systemName: "checkmark").foregroundStyle(.blue)
            }
        }
    }
}

#Preview("帳戶列表") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Account.self, Transaction.self, Category.self,
        configurations: config
    )
    let ctx = container.mainContext
    ctx.insert(Account(name: "玉山銀行", accountType: .bank, balance: 85000))
    ctx.insert(Account(name: "現金", accountType: .cash, balance: 3200))
    ctx.insert(Account(name: "台積電股票", accountType: .investment, balance: 120000))
    ctx.insert(Account(name: "信用卡", accountType: .creditCard, balance: 12000))
    return AccountsView()
        .modelContainer(container)
}

#Preview("新增帳戶") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Account.self, Transaction.self, Category.self,
        configurations: config
    )
    return AddAccountView()
        .modelContainer(container)
}

struct AddAccountView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var existingAccount: Account?

    @State private var name: String
    @State private var accountType: AccountType
    @State private var balanceText: String

    init(existingAccount: Account? = nil) {
        self.existingAccount = existingAccount
        if let a = existingAccount {
            _name = State(initialValue: a.name)
            _accountType = State(initialValue: a.accountType)
            let display = a.balance == a.balance.rounded() ? String(Int(a.balance)) : String(a.balance)
            _balanceText = State(initialValue: display)
        } else {
            _name = State(initialValue: "")
            _accountType = State(initialValue: .bank)
            _balanceText = State(initialValue: "")
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("帳戶名稱") {
                    TextField("例如：玉山銀行", text: $name)
                }

                Section(header: Text("資產")) {
                    ForEach(AccountType.allCases.filter { $0.isAsset }, id: \.self) { type in
                        AccountTypeRow(type: type, isSelected: accountType == type)
                            .contentShape(Rectangle())
                            .onTapGesture { accountType = type }
                    }
                }

                Section(header: Text("負債")) {
                    ForEach(AccountType.allCases.filter { !$0.isAsset }, id: \.self) { type in
                        AccountTypeRow(type: type, isSelected: accountType == type)
                            .contentShape(Rectangle())
                            .onTapGesture { accountType = type }
                    }
                }

                Section(existingAccount == nil ? "初始餘額" : "調整餘額") {
                    HStack {
                        Text("NT$").foregroundStyle(.secondary)
                        TextField("0", text: $balanceText).keyboardType(.decimalPad)
                    }
                }
            }
            .navigationTitle(existingAccount == nil ? "新增帳戶" : "編輯帳戶")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(existingAccount == nil ? "新增" : "儲存") {
                        if let existing = existingAccount {
                            existing.name = name
                            existing.accountType = accountType
                            if let b = Double(balanceText) { existing.balance = b }
                        } else {
                            let account = Account(
                                name: name,
                                accountType: accountType,
                                balance: Double(balanceText) ?? 0
                            )
                            modelContext.insert(account)
                        }
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
