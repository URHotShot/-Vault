import SwiftUI
import SwiftData
import Charts

struct StatisticsView: View {
    @Query(sort: \Transaction.date, order: .reverse) private var transactions: [Transaction]

    @State private var selectedMonth: Date = Calendar.current.startOfMonth(for: Date())

    private struct CategoryStat: Identifiable {
        let id = UUID()
        let name: String
        let amount: Double
        let color: Color
    }

    private struct MonthlyData {
        var income: Double = 0
        var expenses: [Transaction] = []
        var totalExpense: Double { expenses.reduce(0) { $0 + $1.amount } }
    }

    // Single O(n) scan over transactions — called once per render via `let m = monthly` in body.
    private var monthly: MonthlyData {
        let cal = Calendar.current
        var data = MonthlyData()
        for t in transactions {
            guard cal.isDate(t.date, equalTo: selectedMonth, toGranularity: .month) else { continue }
            switch t.transactionType {
            case .expense: data.expenses.append(t)
            case .income:  data.income += t.amount
            case .transfer: break
            }
        }
        return data
    }

    private func categoryStats(from expenses: [Transaction]) -> [CategoryStat] {
        var dict: [String: (Double, Color)] = [:]
        for t in expenses {
            let name = t.category?.name ?? "其他"
            let color = Color(hex: t.category?.colorHex ?? "#C0C0C0") ?? .gray
            dict[name] = ((dict[name]?.0 ?? 0) + t.amount, color)
        }
        return dict.map { CategoryStat(name: $0.key, amount: $0.value.0, color: $0.value.1) }
            .sorted { $0.amount > $1.amount }
    }

    var body: some View {
        let m = monthly
        let stats = categoryStats(from: m.expenses)
        return NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    monthSelector
                    incomeSummaryRow(income: m.income, expense: m.totalExpense)
                    if stats.isEmpty {
                        emptyState
                    } else {
                        pieChartCard(stats: stats, total: m.totalExpense)
                        breakdownCard(stats: stats, total: m.totalExpense)
                    }
                }
                .padding()
            }
            .navigationTitle("統計")
        }
    }

    private var monthSelector: some View {
        HStack {
            Button {
                selectedMonth = Calendar.current.date(byAdding: .month, value: -1, to: selectedMonth) ?? selectedMonth
            } label: {
                Image(systemName: "chevron.left").font(.title3)
            }

            Spacer()

            Text(selectedMonth, format: .dateTime.year().month())
                .font(.headline)

            Spacer()

            Button {
                let next = Calendar.current.date(byAdding: .month, value: 1, to: selectedMonth) ?? selectedMonth
                if next <= Date() { selectedMonth = next }
            } label: {
                Image(systemName: "chevron.right").font(.title3)
            }
        }
        .padding(.horizontal, 8)
    }

    private func incomeSummaryRow(income: Double, expense: Double) -> some View {
        HStack(spacing: 12) {
            summaryCard(label: "收入", amount: income, color: .green)
            summaryCard(label: "支出", amount: expense, color: .red)
            summaryCard(label: "結餘", amount: income - expense, color: income >= expense ? .blue : .orange)
        }
    }

    private func summaryCard(label: String, amount: Double, color: Color) -> some View {
        VStack(spacing: 6) {
            Text(label).font(.caption).foregroundStyle(.secondary)
            Text(amount.toCurrencyString())
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(color)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func pieChartCard(stats: [CategoryStat], total: Double) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("支出分類").font(.headline)

            Chart(stats) { stat in
                SectorMark(
                    angle: .value("金額", stat.amount),
                    innerRadius: .ratio(0.58),
                    angularInset: 2
                )
                .foregroundStyle(stat.color)
                .cornerRadius(5)
            }
            .frame(height: 220)
            .overlay {
                VStack(spacing: 4) {
                    Text("總支出").font(.caption).foregroundStyle(.secondary)
                    Text(total.toCurrencyString())
                        .font(.title3.weight(.bold))
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func breakdownCard(stats: [CategoryStat], total: Double) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("分類明細").font(.headline)

            ForEach(stats) { stat in
                VStack(spacing: 6) {
                    HStack {
                        Circle().fill(stat.color).frame(width: 10, height: 10)
                        Text(stat.name).font(.subheadline)
                        Spacer()
                        VStack(alignment: .trailing, spacing: 1) {
                            Text(stat.amount.toCurrencyString())
                                .font(.subheadline.weight(.semibold))
                            if total > 0 {
                                Text(String(format: "%.1f%%", stat.amount / total * 100))
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    ProgressView(value: total > 0 ? stat.amount / total : 0)
                        .tint(stat.color)
                }

                if stat.id != stats.last?.id {
                    Divider()
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "chart.pie")
                .font(.system(size: 50))
                .foregroundStyle(.secondary)
            Text("本月無支出記錄")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(40)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

extension Calendar {
    func startOfMonth(for date: Date) -> Date {
        let components = dateComponents([.year, .month], from: date)
        return self.date(from: components) ?? date
    }
}
