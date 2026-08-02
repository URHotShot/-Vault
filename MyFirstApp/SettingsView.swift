import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var categories: [Category]

    @State private var showingAddCategory = false

    private var expenseCategories: [Category] { categories.filter { $0.categoryType == .expense } }
    private var incomeCategories: [Category] { categories.filter { $0.categoryType == .income } }

    var body: some View {
        NavigationStack {
            List {
                Section("支出分類") {
                    ForEach(expenseCategories) { CategoryRowView(category: $0) }
                        .onDelete { deleteCategories(from: expenseCategories, at: $0) }
                }

                Section("收入分類") {
                    ForEach(incomeCategories) { CategoryRowView(category: $0) }
                        .onDelete { deleteCategories(from: incomeCategories, at: $0) }
                }

            }
            .navigationTitle("設定")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showingAddCategory = true } label: {
                        Image(systemName: "plus.circle.fill").font(.title2)
                    }
                }
            }
            .sheet(isPresented: $showingAddCategory) {
                AddCategoryView()
            }
        }
    }

    private func deleteCategories(from group: [Category], at offsets: IndexSet) {
        for index in offsets {
            let category = group[index]
            if !category.isDefault { modelContext.delete(category) }
        }
    }
}

struct CategoryRowView: View {
    let category: Category

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(category.color.opacity(0.2))
                    .frame(width: 36, height: 36)
                Image(systemName: category.icon)
                    .font(.system(size: 15))
                    .foregroundStyle(category.color)
            }

            Text(category.name).font(.subheadline)

            Spacer()

            if category.isDefault {
                Text("預設")
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(.secondary.opacity(0.15))
                    .clipShape(Capsule())
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct AddCategoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var selectedIcon: String = "tag.fill"
    @State private var categoryType: CategoryType = .expense
    @State private var selectedColorHex: String = "#4A90E2"

    private let icons = [
        "fork.knife", "car.fill", "bag.fill", "house.fill", "gamecontroller.fill",
        "cross.fill", "book.fill", "airplane", "doc.text.fill", "gift.fill",
        "music.note", "camera.fill", "heart.fill", "star.fill", "tag.fill",
        "cart.fill", "cup.and.saucer.fill", "figure.walk", "dumbbell.fill", "pawprint.fill"
    ]

    private let colors = [
        "#FF6B6B", "#4ECDC4", "#45B7D1", "#96CEB4", "#FFB347",
        "#DDA0DD", "#87CEEB", "#F4A460", "#B0C4DE", "#C0C0C0",
        "#2ECC71", "#3498DB", "#F39C12", "#9B59B6", "#1ABC9C"
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("分類類型", selection: $categoryType) {
                        Text("支出").tag(CategoryType.expense)
                        Text("收入").tag(CategoryType.income)
                    }
                    .pickerStyle(.segmented)
                }

                Section("名稱") {
                    TextField("分類名稱", text: $name)
                }

                Section("圖示") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                        ForEach(icons, id: \.self) { icon in
                            Button {
                                selectedIcon = icon
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(selectedIcon == icon ? (Color(hex: selectedColorHex) ?? .blue) : Color.secondary.opacity(0.15))
                                        .frame(width: 46, height: 46)
                                    Image(systemName: icon)
                                        .foregroundStyle(selectedIcon == icon ? .white : .primary)
                                        .font(.system(size: 18))
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("顏色") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                        ForEach(colors, id: \.self) { hex in
                            Button {
                                selectedColorHex = hex
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(Color(hex: hex) ?? .blue)
                                        .frame(width: 38, height: 38)
                                    if selectedColorHex == hex {
                                        Image(systemName: "checkmark")
                                            .font(.caption.weight(.bold))
                                            .foregroundStyle(.white)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("新增分類")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("新增") {
                        let category = Category(
                            name: name,
                            icon: selectedIcon,
                            colorHex: selectedColorHex,
                            categoryType: categoryType
                        )
                        modelContext.insert(category)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
