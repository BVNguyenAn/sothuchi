import SwiftUI
import SwiftData

struct EntryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \CategoryItem.name) private var allCategories: [CategoryItem]
    
    @Binding var selectedTab: Int
    
    @State private var type: TransactionType = .expense
    @State private var rawAmount: String = "0"
    @State private var selectedCategory: CategoryItem?
    @State private var note: String = ""
    @State private var date: Date = Date()
    @State private var isSaved: Bool = false
    
    private var filteredCategories: [CategoryItem] {
        allCategories.filter { $0.type == type }
    }
    
    private var formattedDisplayAmount: String {
        let val = Int(rawAmount) ?? 0
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = "."
        return formatter.string(from: NSNumber(value: val)) ?? "0"
    }
    
    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 14) {
                    // Type Switcher
                    HStack(spacing: 4) {
                        Button(action: {
                            type = .expense
                            updateSelectedCategory()
                        }) {
                            Text("Khoản chi (-)")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(type == .expense ? Theme.expense : Theme.textMuted)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(type == .expense ? Color(hex: "#2A1313") : Color.clear)
                                .cornerRadius(4)
                        }
                        
                        Button(action: {
                            type = .income
                            updateSelectedCategory()
                        }) {
                            Text("Khoản thu (+)")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(type == .income ? Theme.income : Theme.textMuted)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(type == .income ? Color(hex: "#0F2A1E") : Color.clear)
                                .cornerRadius(4)
                        }
                    }
                    .padding(3)
                    .background(Theme.surface)
                    .cornerRadius(6)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Theme.border, lineWidth: 1))
                    
                    // Large Amount Display
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("SỐ TIỀN GIAO DỊCH")
                            .font(.system(size: 10, weight: .medium, design: .monospaced))
                            .foregroundColor(Theme.textMuted)
                        
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Spacer()
                            Text(formattedDisplayAmount)
                                .font(.system(size: 34, weight: .bold, design: .monospaced))
                                .foregroundColor(type == .income ? Theme.income : Theme.text)
                            Text("₫")
                                .font(.system(size: 18, weight: .light))
                                .foregroundColor(Theme.textMuted)
                        }
                    }
                    .padding(.vertical, 10)
                    .overlay(Rectangle().frame(height: 1).foregroundColor(Theme.border), alignment: .top)
                    .overlay(Rectangle().frame(height: 1).foregroundColor(Theme.border), alignment: .bottom)
                    
                    // Categories
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("CHỌN DANH MỤC")
                                .font(.system(size: 10, weight: .medium, design: .monospaced))
                                .foregroundColor(Theme.textMuted)
                            Spacer()
                        }
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(filteredCategories) { cat in
                                    let isSelected = selectedCategory?.id == cat.id
                                    Button(action: { selectedCategory = cat }) {
                                        Text(cat.name)
                                            .font(.system(size: 12, weight: isSelected ? .bold : .medium))
                                            .foregroundColor(isSelected ? .black : Theme.text)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(isSelected ? Color.white : Theme.surface)
                                            .cornerRadius(4)
                                            .overlay(RoundedRectangle(cornerRadius: 4).stroke(isSelected ? Color.white : Theme.border, lineWidth: 1))
                                    }
                                }
                            }
                        }
                    }
                    
                    // Note & Date
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("NGÀY")
                                .font(.system(size: 10, weight: .medium, design: .monospaced))
                                .foregroundColor(Theme.textMuted)
                            DatePicker("", selection: $date, displayedComponents: [.date])
                                .labelsHidden()
                                .colorScheme(.dark)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("GHI CHÚ")
                                .font(.system(size: 10, weight: .medium, design: .monospaced))
                                .foregroundColor(Theme.textMuted)
                            TextField("Mô tả khoản chi...", text: $note)
                                .font(.system(size: 12))
                                .foregroundColor(Theme.text)
                                .padding(8)
                                .background(Theme.surface)
                                .cornerRadius(4)
                                .overlay(RoundedRectangle(cornerRadius: 4).stroke(Theme.border, lineWidth: 1))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.vertical, 8)
                    .overlay(Rectangle().frame(height: 1).foregroundColor(Theme.border), alignment: .bottom)
                    
                    // Keypad
                    let keys: [[String]] = [
                        ["1", "2", "3"],
                        ["4", "5", "6"],
                        ["7", "8", "9"],
                        ["000", "0", "del"]
                    ]
                    
                    VStack(spacing: 8) {
                        ForEach(keys, id: \.self) { row in
                            HStack(spacing: 8) {
                                ForEach(row, id: \.self) { key in
                                    Button(action: { pressKey(key) }) {
                                        Text(key == "del" ? "⌫" : key)
                                            .font(.system(size: 20, weight: .medium, design: .monospaced))
                                            .foregroundColor(Theme.text)
                                            .frame(maxWidth: .infinity)
                                            .frame(height: 52)
                                            .background(Theme.surface)
                                            .cornerRadius(6)
                                            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Theme.border, lineWidth: 1))
                                    }
                                }
                            }
                        }
                    }
                    .padding(.top, 4)
                    
                    // Save Button
                    Button(action: saveTransaction) {
                        Text(isSaved ? "✓ ĐÃ GHI SỔ" : "GHI SỔ GIAO DỊCH")
                            .font(.system(size: 12, weight: .bold))
                            .tracking(1)
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(isSaved ? Theme.income : Color.white)
                            .cornerRadius(6)
                    }
                    .padding(.top, 4)
                }
                .padding(16)
            }
        }
        .onAppear {
            updateSelectedCategory()
        }
    }
    
    private func updateSelectedCategory() {
        if selectedCategory == nil || selectedCategory?.type != type {
            selectedCategory = filteredCategories.first
        }
    }
    
    private func pressKey(_ key: String) {
        isSaved = false
        if key == "del" {
            if rawAmount.count > 1 {
                rawAmount.removeLast()
            } else {
                rawAmount = "0"
            }
        } else if key == "000" {
            if rawAmount != "0" && rawAmount.count < 8 {
                rawAmount += "000"
            }
        } else {
            if rawAmount == "0" {
                rawAmount = key
            } else if rawAmount.count < 10 {
                rawAmount += key
            }
        }
    }
    
    private func saveTransaction() {
        guard let amount = Int(rawAmount), amount > 0 else { return }
        let newTx = TransactionItem(
            amount: amount,
            type: type,
            category: selectedCategory,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines),
            date: date
        )
        modelContext.insert(newTx)
        
        rawAmount = "0"
        note = ""
        isSaved = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            isSaved = false
            selectedTab = 0 // Return to Ledger tab
        }
    }
}
