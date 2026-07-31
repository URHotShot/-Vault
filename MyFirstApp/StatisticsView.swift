import SwiftUI
import SwiftData
import Charts

struct StatisticsView: View {
    @Query(sort: \Transaction.date, order: .reverse) private var transactions: [Transaction]

    @State private var selectedMonth: Date = Calendar.current.startOfMonth(for: Date())

    private var monthlyExpenses: [Transaction] {
        let calendar = Calendar.current
        return transactions.filter {
            $0.transactionType == .expense &&
            calendar.isDate($0.date, equalTo: selectedMonth, toGranularity: .month)
        }
    }

    private var monthlyIncome: Double {
        let calendar = Calendar.current
        return transactions
            .filter { $0.transactionType == .income && calendar.isDate($0.date, equalTo: selectedMonth, toGranularity: .month) }
            .reduce(0) { $0 + $1.amount }
    }

    private var totalExpense: Double {
        monthlyExpenses.reduce(0) { $0 + $1.amount }
    }

    private struct CategoryStat: Identifiable {
        let id = UUID()
        let name: String
        let amount: Double
        let color: Color
    }

    private var categoryStats: [CategoryStat] {
        var dict: [String: (Double, Color)] = [:]
        for t in monthlyExpenses {
            let name = t.category?.name ?? "其他"
            let color = Color(hex: t.category?.colorHex ?? "#C0C0C0") ?? .gray
            dict[name] = ((dict[name]?.0 ?? 0) + t.amount, color)
        }
        return dict.map { CategoryStat(name: $0.key, amount: $0.value.0, color: $0.value.1) }
            .sorted { $0.amount > $1.amount }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    monthSelector

                    incomeSummaryRow

                    if categoryStats.isEmpty {
                        emptyState
                    } else {
                        pieChartCard
                        breakdownCard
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

    private var incomeSummaryRow: some View {
        HStack(spacing: 12) {
            incomeSummaryCard(label: "收入", amount: monthlyIncome, color: .green)
            incomeSummaryCard(label: "支出", amount: totalExpense, color: .red)
            incomeSummaryCard(label: "結餘", amount: monthlyIncome - totalExpense, color: monthlyIncome >= totalExpense ? .blue : .orange)
        }
    }

    private func incomeSummaryCard(label: String, amount: Double, color: Color) -> some View {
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

    private var pieChartCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("支出分類").font(.headline)

            Chart(categoryStats) { stat in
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
                    Text(totalExpense.toCurrencyString())
                        .font(.title3.weight(.bold))
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var breakdownCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("分類明細").font(.headline)

            ForEach(categoryStats) { stat in
                VStack(spacing: 6) {
                    HStack {
                        Circle().fill(stat.color).frame(width: 10, height: 10)
                        Text(stat.name).font(.subheadline)
                        Spacer()
                        VStack(alignment: .trailing, spacing: 1) {
                            Text(stat.amount.toCurrencyString())
                                .font(.subheadline.weight(.semibold))
                            if totalExpense > 0 {
                                Text(String(format: "%.1f%%", stat.amount / totalExpense * 100))
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    ProgressView(value: totalExpense > 0 ? stat.amount / totalExpense : 0)
                        .tint(stat.color)
                }

                if stat.id != categoryStats.last?.id {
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
