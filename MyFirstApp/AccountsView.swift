import SwiftUI
import SwiftData

struct AccountsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Account.createdAt) private var accounts: [Account]

    @State private var showingAddAccount = false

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
                        ForEach(assets) { AccountRowView(account: $0) }
                            .onDelete { deleteAccounts(from: assets, at: $0) }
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
                        ForEach(liabilities) { AccountRowView(account: $0) }
                            .onDelete { deleteAccounts(from: liabilities, at: $0) }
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
        }
    }

    private func deleteAccounts(from group: [Account], at offsets: IndexSet) {
        offsets.map { group[$0] }.forEach { modelContext.delete($0) }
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

struct AddAccountView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var accountType: AccountType = .bank
    @State private var balanceText: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("帳戶名稱") {
                    TextField("例如：玉山銀行", text: $name)
                }

                Section("帳戶類型") {
                    Picker("類型", selection: $accountType) {
                        ForEach(AccountType.allCases, id: \.self) { type in
                            Label(type.displayName, systemImage: type.icon).tag(type)
                        }
                    }
                }

                Section("初始餘額") {
                    HStack {
                        Text("NT$").foregroundStyle(.secondary)
                        TextField("0", text: $balanceText).keyboardType(.numberPad)
                    }
                }
            }
            .navigationTitle("新增帳戶")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("新增") {
                        let account = Account(
                            name: name,
                            accountType: accountType,
                            balance: Double(balanceText) ?? 0
                        )
                        modelContext.insert(account)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
