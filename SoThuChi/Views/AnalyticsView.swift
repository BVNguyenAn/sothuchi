import SwiftUI
import SwiftData

struct AnalyticsView: View {
    @Query private var allTransactions: [TransactionItem]
    
    @State private var selectedDate = Date()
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
    
    private var daysInMonth: Int {
        let range = calendar.range(of: .day, in: .month, for: selectedDate)
        return range?.count ?? 30
    }
    
    private var passedDays: Int {
        if calendar.isDate(selectedDate, equalTo: Date(), toGranularity: .month) &&
           calendar.isDate(selectedDate, equalTo: Date(), toGranularity: .year) {
            return calendar.component(.day, from: Date())
        }
        return daysInMonth
    }
    
    private var dailyAvg: Int {
        passedDays > 0 ? (totalExpense / passedDays) : 0
    }
    
    private var forecastMonth: Int {
        dailyAvg * daysInMonth
    }
    
    private var categoryBreakdown: [(name: String, total: Int, count: Int)] {
        let expenses = currentMonthTransactions.filter { $0.type == .expense }
        let grouped = Dictionary(grouping: expenses) { $0.category?.name ?? "Khác" }
        return grouped.map { (name: $0.key, total: $0.value.reduce(0) { $0 + $1.amount }, count: $0.value.count) }
            .sorted { $0.total > $1.total }
    }
    
    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 16) {
                    // Period Navigator
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("KỲ BÁO CÁO")
                                .font(.system(size: 10, weight: .medium, design: .monospaced))
                                .foregroundColor(Theme.textMuted)
                            Text(monthTitle(selectedDate))
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(Theme.text)
                        }
                        Spacer()
                        HStack(spacing: 8) {
                            Button(action: { changeMonth(-1) }) {
                                Text("‹")
                                    .font(.title2)
                                    .foregroundColor(Theme.textMuted)
                                    .frame(width: 32, height: 32)
                                    .background(Theme.surface)
                                    .cornerRadius(4)
                                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(Theme.border, lineWidth: 1))
                            }
                            Button(action: { changeMonth(1) }) {
                                Text("›")
                                    .font(.title2)
                                    .foregroundColor(Theme.textMuted)
                                    .frame(width: 32, height: 32)
                                    .background(Theme.surface)
                                    .cornerRadius(4)
                                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(Theme.border, lineWidth: 1))
                            }
                        }
                    }
                    .padding(.bottom, 8)
                    .overlay(Rectangle().frame(height: 1).foregroundColor(Theme.border), alignment: .bottom)
                    
                    // Metrics 2x2
                    VStack(spacing: 8) {
                        HStack(spacing: 8) {
                            metricBox(label: "TỔNG CHI TIÊU", value: totalExpense.formattedVND, color: Theme.expense)
                            metricBox(label: "TRUNG BÌNH/NGÀY", value: dailyAvg.formattedVND, color: Theme.text)
                        }
                        HStack(spacing: 8) {
                            metricBox(label: "TỔNG THU NHẬP", value: totalIncome.formattedVND, color: Theme.income)
                            metricBox(label: "SỐ DƯ RÒNG", value: "\(netBalance >= 0 ? "+" : "")\(netBalance.formattedVND)", color: netBalance >= 0 ? Theme.income : Theme.expense)
                        }
                    }
                    
                    // Category Breakdown Table
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("DANH MỤC CHI")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundColor(Theme.textMuted)
                            Spacer()
                            Text("SỐ TIỀN (%)")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundColor(Theme.textMuted)
                        }
                        .padding(.bottom, 4)
                        .overlay(Rectangle().frame(height: 1).foregroundColor(Theme.border), alignment: .bottom)
                        
                        if categoryBreakdown.isEmpty {
                            Text("Chưa có số liệu chi tiêu trong tháng này.")
                                .font(.system(size: 12))
                                .foregroundColor(Theme.textMuted)
                                .padding(.vertical, 16)
                                .frame(maxWidth: .infinity, alignment: .center)
                        } else {
                            let maxTotal = categoryBreakdown.first?.total ?? 1
                            ForEach(categoryBreakdown, id: \.name) { item in
                                let pct = totalExpense > 0 ? (Double(item.total) / Double(totalExpense) * 100) : 0.0
                                let barFraction = maxTotal > 0 ? (Double(item.total) / Double(maxTotal)) : 0.0
                                
                                VStack(spacing: 4) {
                                    HStack {
                                        Text("\(item.name) ")
                                            .font(.system(size: 12, weight: .medium))
                                            .foregroundColor(Theme.text)
                                        + Text("(\(item.count) GD)")
                                            .font(.system(size: 10))
                                            .foregroundColor(Theme.textMuted)
                                        
                                        Spacer()
                                        
                                        Text("\(item.total.formattedVND) ")
                                            .font(.system(size: 12, weight: .semibold, design: .monospaced))
                                            .foregroundColor(Theme.text)
                                        + Text(String(format: "%.1f%%", pct))
                                            .font(.system(size: 10))
                                            .foregroundColor(Theme.textMuted)
                                    }
                                    
                                    GeometryReader { geo in
                                        ZStack(alignment: .leading) {
                                            RoundedRectangle(cornerRadius: 2)
                                                .fill(Theme.surface)
                                                .frame(height: 4)
                                            RoundedRectangle(cornerRadius: 2)
                                                .fill(Color.white)
                                                .frame(width: geo.size.width * CGFloat(barFraction), height: 4)
                                        }
                                    }
                                    .frame(height: 4)
                                }
                                .padding(.vertical, 6)
                            }
                        }
                    }
                    
                    // Forecast Box
                    if totalExpense > 0 {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("DỰ BÁO CUỐI THÁNG")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(Theme.textMuted)
                            Text("Với tốc độ chi tiêu hiện tại (~\(dailyAvg.formattedVND)/ngày), ước tính tổng chi tháng này là ")
                                .font(.system(size: 12))
                                .foregroundColor(Theme.textMuted)
                            + Text(forecastMonth.formattedVND)
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundColor(Theme.text)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.surface)
                        .cornerRadius(6)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Theme.border, lineWidth: 1))
                    }
                }
                .padding(16)
            }
        }
    }
    
    private func metricBox(label: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundColor(Theme.textMuted)
            Text(value)
                .font(.system(size: 15, weight: .bold, design: .monospaced))
                .foregroundColor(color)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface)
        .cornerRadius(6)
        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Theme.border, lineWidth: 1))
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
}
