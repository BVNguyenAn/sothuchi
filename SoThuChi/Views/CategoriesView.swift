import SwiftUI
import SwiftData

struct CategoriesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \CategoryItem.name) private var allCategories: [CategoryItem]
    
    @State private var selectedTab: TransactionType = .expense
    @State private var showAddForm = false
    @State private var newCategoryName = ""
    @State private var editingCategory: CategoryItem?
    
    private var filteredCategories: [CategoryItem] {
        allCategories.filter { $0.type == selectedTab }
    }
    
    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 16) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Danh Mục Thu Chi")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(Theme.text)
                            Text("\(allCategories.filter { $0.type == .expense }.count) khoản chi • \(allCategories.filter { $0.type == .income }.count) khoản thu")
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundColor(Theme.textMuted)
                        }
                        Spacer()
                        Button("+ Thêm") {
                            editingCategory = nil
                            newCategoryName = ""
                            showAddForm = true
                        }
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.white)
                        .cornerRadius(4)
                    }
                    .padding(.bottom, 6)
                    .overlay(Rectangle().frame(height: 1).foregroundColor(Theme.border), alignment: .bottom)
                    
                    // Tab Selector
                    HStack(spacing: 0) {
                        Button(action: { selectedTab = .expense }) {
                            Text("Chi tiêu (\(allCategories.filter { $0.type == .expense }.count))")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(selectedTab == .expense ? Theme.text : Theme.textMuted)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .overlay(Rectangle().frame(height: 2).foregroundColor(selectedTab == .expense ? Color.white : Color.clear), alignment: .bottom)
                        }
                        Button(action: { selectedTab = .income }) {
                            Text("Thu nhập (\(allCategories.filter { $0.type == .income }.count))")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(selectedTab == .income ? Theme.text : Theme.textMuted)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .overlay(Rectangle().frame(height: 2).foregroundColor(selectedTab == .income ? Color.white : Color.clear), alignment: .bottom)
                        }
                    }
                    .overlay(Rectangle().frame(height: 1).foregroundColor(Theme.border), alignment: .bottom)
                    
                    // Inline Form
                    if showAddForm {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(editingCategory != nil ? "Chỉnh sửa danh mục" : "Thêm danh mục mới")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(Theme.text)
                            
                            TextField("Tên danh mục...", text: $newCategoryName)
                                .font(.system(size: 12))
                                .foregroundColor(Theme.text)
                                .padding(8)
                                .background(Theme.bg)
                                .cornerRadius(4)
                                .overlay(RoundedRectangle(cornerRadius: 4).stroke(Theme.border, lineWidth: 1))
                            
                            HStack(spacing: 8) {
                                Button("Hủy") {
                                    showAddForm = false
                                    editingCategory = nil
                                    newCategoryName = ""
                                }
                                .font(.system(size: 12))
                                .foregroundColor(Theme.textMuted)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .overlay(RoundedRectangle(cornerRadius: 4).stroke(Theme.border, lineWidth: 1))
                                
                                Button("Lưu") {
                                    saveCategory()
                                }
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(Color.white)
                                .cornerRadius(4)
                            }
                        }
                        .padding(12)
                        .background(Theme.surface)
                        .cornerRadius(6)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Theme.borderLight, lineWidth: 1))
                    }
                    
                    // Categories List
                    VStack(spacing: 0) {
                        ForEach(filteredCategories) { cat in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(cat.name)
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundColor(Theme.text)
                                    Text("\(cat.transactions?.count ?? 0) giao dịch")
                                        .font(.system(size: 10, design: .monospaced))
                                        .foregroundColor(Theme.textMuted)
                                }
                                Spacer()
                                HStack(spacing: 12) {
                                    Button("Sửa") {
                                        editingCategory = cat
                                        newCategoryName = cat.name
                                        showAddForm = true
                                    }
                                    .font(.system(size: 11))
                                    .foregroundColor(Theme.textMuted)
                                    
                                    Button("Xóa") {
                                        modelContext.delete(cat)
                                    }
                                    .font(.system(size: 11))
                                    .foregroundColor(Theme.expense)
                                }
                            }
                            .padding(.vertical, 10)
                            Divider().background(Color(hex: "#111320"))
                        }
                    }
                }
                .padding(16)
            }
        }
    }
    
    private func saveCategory() {
        let name = newCategoryName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        
        if let editing = editingCategory {
            editing.name = name
        } else {
            let cat = CategoryItem(name: name, type: selectedTab)
            modelContext.insert(cat)
        }
        
        newCategoryName = ""
        editingCategory = nil
        showAddForm = false
    }
}
