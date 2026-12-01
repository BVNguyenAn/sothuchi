import SwiftUI
import SwiftData

struct LedgerView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TransactionItem.date, order: .reverse) private var allTransactions: [TransactionItem]
    
    @State private var selectedDate = Date()
    @State private var showMonthPicker = false
    @State private var pickerYear: Int = Calendar.current.component(.year, from: Date())
    
    private var calendar: Calendar { Calendar.current }
    
    private var currentMonthTransactions: [TransactionItem] {
        allTransactions.filter { tx in
            calendar.isDate(tx.date, equalTo: selectedDate, toGranularity: .month) &&
            calendar.isDate(tx.date, equalTo: selectedDate, toGranularity: .year)
        }
    }
    
    private var totalIncome: Int {
        currentMonthTransactions.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
    }
    
    private var totalExpense: Int {
        currentMonthTransactions.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
    }
    
    private var netBalance: Int {
        totalIncome - totalExpense
    }
    
    private var groupedTransactions: [(key: Date, items: [TransactionItem])] {
        let grouped = Dictionary(grouping: currentMonthTransactions) { tx in
            calendar.startOfDay(for: tx.date)
        }
        return grouped
            .sorted { $0.key > $1.key }
            .map { (key: $0.key, items: $0.value) }
    }
    
    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top Month Navigator Bar
                HStack {
                    Button(action: { changeMonth(-1) }) {
                        Text("‹")
                            .font(.system(size: 26, weight: .light))
                            .foregroundColor(Theme.textMuted)
                            .frame(width: 36, height: 36)
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        pickerYear = calendar.component(.year, from: selectedDate)
                        showMonthPicker = true
                    }) {
                        HStack(spacing: 4) {
                            Text(monthTitle(selectedDate))
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(Theme.text)
                            Text("▾")
                                .font(.system(size: 10))
                                .foregroundColor(Theme.textMuted)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Theme.surface)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Theme.border, lineWidth: 1))
                    }
                    
                    Spacer()
                    
                    Button(action: { changeMonth(1) }) {
                        Text("›")
                            .font(.system(size: 26, weight: .light))
                            .foregroundColor(Theme.textMuted)
                            .frame(width: 36, height: 36)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Theme.bg)
                
                // Balance Summary
                VStack(spacing: 12) {
                    HStack(alignment: .firstTextBaseline) {
                        Text("SỐ DƯ RÒNG THÁNG")
                            .font(.system(size: 11, weight: .medium, design: .monospaced))
                            .foregroundColor(Theme.textMuted)
                        Spacer()
                        Text("\(netBalance >= 0 ? "+" : "")\(netBalance.formattedVND)")
                            .font(.system(size: 22, weight: .bold, design: .monospaced))
                            .foregroundColor(netBalance >= 0 ? Theme.income : Theme.expense)
                    }
                    
                    Divider().background(Theme.border)
                    
                    HStack {
                        HStack {
                            Text("Tổng thu:")
                                .font(.system(size: 12))
                                .foregroundColor(Theme.textMuted)
                            Spacer()
                            Text("+\(totalIncome.formattedVND)")
                                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                .foregroundColor(Theme.income)
                        }
                        
                        Divider().background(Theme.border).frame(height: 16)
                        
                        HStack {
                            Text("Tổng chi:")
                                .font(.system(size: 12))
                                .foregroundColor(Theme.textMuted)
                            Spacer()
                            Text("-\(totalExpense.formattedVND)")
                                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                .foregroundColor(Theme.expense)
                        }
                    }
                }
                .padding(16)
                .background(Theme.surface)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.border, lineWidth: 1))
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
                
                // Transactions List
                if currentMonthTransactions.isEmpty {
                    Spacer()
                    Text("Chưa có giao dịch nào trong tháng này.")
                        .font(.system(size: 13))
                        .foregroundColor(Theme.textMuted)
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(groupedTransactions, id: \.key) { group in
                                VStack(spacing: 0) {
                                    // Group Date Header
                                    let dayTotal = group.items.reduce(0) { $0 + ($1.type == .income ? $1.amount : -$1.amount) }
                                    HStack {
                                        Text(dateLabel(group.key))
                                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                            .foregroundColor(Theme.text)
                                        Spacer()
                                        Text("\(dayTotal >= 0 ? "+" : "")\(dayTotal.formattedVND)")
                                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                            .foregroundColor(dayTotal >= 0 ? Theme.income : Theme.textMuted)
                                    }
                                    .padding(.bottom, 6)
                                    .overlay(Rectangle().frame(height: 1).foregroundColor(Theme.border), alignment: .bottom)
                                    
                                    // Rows
                                    ForEach(group.items) { tx in
                                        HStack {
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(tx.note.isEmpty ? (tx.category?.name ?? "Khác") : tx.note)
                                                    .font(.system(size: 13, weight: .medium))
                                                    .foregroundColor(Theme.text)
                                                HStack(spacing: 4) {
                                                    Text(tx.category?.name ?? "Khác")
                                                    if !tx.note.isEmpty {
                                                        Text("• \(tx.note)")
                                                    }
                                                }
                                                .font(.system(size: 11))
                                                .foregroundColor(Theme.textMuted)
                                            }
                                            Spacer()
                                            Text("\(tx.type == .income ? "+" : "-")\(tx.amount.formattedVND)")
                                                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                                .foregroundColor(tx.type == .income ? Theme.income : Theme.text)
                                        }
                                        .padding(.vertical, 10)
                                        .contentShape(Rectangle())
                                        .contextMenu {
                                            Button(role: .destructive) {
                                                modelContext.delete(tx)
                                            } label: {
                                                Label("Xóa giao dịch", systemImage: "trash")
                                            }
                                        }
                                        Divider().background(Color(hex: "#111320"))
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                        .padding(.bottom, 20)
                    }
                }
            }
            
            // Month Picker Modal Sheet
            if showMonthPicker {
                Color.black.opacity(0.7)
                    .ignoresSafeArea()
                    .onTapGesture { showMonthPicker = false }
                
                monthPickerCard
                    .padding(24)
            }
        }
    }
    
    private var monthPickerCard: some View {
        VStack(spacing: 16) {
            HStack {
                Button(action: { pickerYear -= 1 }) {
                    Text("‹").font(.title).foregroundColor(Theme.textMuted)
                }
                Spacer()
                Text("NĂM \(String(pickerYear))")
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundColor(Theme.text)
                Spacer()
                Button(action: { pickerYear += 1 }) {
                    Text("›").font(.title).foregroundColor(Theme.textMuted)
                }
            }
            .padding(.bottom, 8)
            .overlay(Rectangle().frame(height: 1).foregroundColor(Theme.border), alignment: .bottom)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                ForEach(1...12, id: \.self) { m in
                    let isSelected = calendar.component(.month, from: selectedDate) == m &&
                                     calendar.component(.year, from: selectedDate) == pickerYear
                    Button(action: {
                        var comps = DateComponents()
                        comps.year = pickerYear
                        comps.month = m
                        comps.day = 1
                        if let d = calendar.date(from: comps) {
                            selectedDate = d
                        }
                        showMonthPicker = false
                    }) {
                        Text("Tháng \(m)")
                            .font(.system(size: 12, weight: isSelected ? .bold : .medium))
                            .foregroundColor(isSelected ? .black : Theme.text)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(isSelected ? Color.white : Theme.bg)
                            .cornerRadius(4)
                            .overlay(RoundedRectangle(cornerRadius: 4).stroke(isSelected ? Color.white : Theme.border, lineWidth: 1))
                    }
                }
            }
            
            HStack(spacing: 8) {
                Button("Tháng hiện tại") {
                    selectedDate = Date()
                    showMonthPicker = false
                }
                .font(.system(size: 12))
                .foregroundColor(Theme.text)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(Theme.surface)
                .cornerRadius(4)
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(Theme.border, lineWidth: 1))
                
                Button("Đóng") {
                    showMonthPicker = false
                }
                .font(.system(size: 12))
                .foregroundColor(Theme.textMuted)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color(hex: "#1B1D2A"))
                .cornerRadius(4)
            }
            .padding(.top, 8)
        }
        .padding(16)
        .background(Theme.surface)
        .cornerRadius(8)
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.borderLight, lineWidth: 1))
    }
    
    private func changeMonth(_ delta: Int) {
        if let newDate = calendar.date(byAdding: .month, value: delta, to: selectedDate) {
            selectedDate = newDate
        }
    }
    
    private func monthTitle(_ date: Date) -> String {
        let m = calendar.component(.month, from: date)
        let y = calendar.component(.year, from: date)
        return "Tháng \(m), \(y)"
    }
    
    private func dateLabel(_ date: Date) -> String {
        if calendar.isDateInToday(date) {
            return "HÔM NAY"
        }
        let df = DateFormatter()
        df.dateFormat = "dd/MM/yyyy"
        return df.string(from: date)
    }
}
