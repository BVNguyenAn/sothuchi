import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var existingCategories: [CategoryItem]
    
    @State private var selectedTab: Int = 0
    
    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch selectedTab {
                case 0:
                    LedgerView()
                case 1:
                    EntryView(selectedTab: $selectedTab)
                case 2:
                    AnalyticsView()
                case 3:
                    CategoriesView()
                default:
                    LedgerView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Custom Minimalist Bottom Navigation Bar
            VStack(spacing: 0) {
                Divider().background(Theme.border)
                
                HStack {
                    tabButton(title: "Sổ cái", icon: "≡", index: 0)
                    Spacer()
                    tabButton(title: "Ghi sổ", icon: "+", index: 1, isAction: true)
                    Spacer()
                    tabButton(title: "Báo cáo", icon: "▥", index: 2)
                    Spacer()
                    tabButton(title: "Cài đặt", icon: "⚙", index: 3)
                }
                .padding(.horizontal, 24)
                .padding(.top, 10)
                .padding(.bottom, 8)
            }
            .background(Theme.bg.ignoresSafeArea(edges: .bottom))
        }
        .background(Theme.bg.ignoresSafeArea())
        .onAppear {
            seedDefaultCategoriesIfNeeded()
        }
    }
    
    private func tabButton(title: String, icon: String, index: Int, isAction: Bool = false) -> some View {
        Button(action: { selectedTab = index }) {
            VStack(spacing: 2) {
                Text(icon)
                    .font(.system(size: isAction ? 20 : 16, weight: selectedTab == index ? .bold : .regular))
                Text(title)
                    .font(.system(size: 10, weight: selectedTab == index ? .semibold : .medium))
            }
            .foregroundColor(selectedTab == index ? Theme.text : Theme.textMuted)
        }
    }
    
    private func seedDefaultCategoriesIfNeeded() {
        if existingCategories.isEmpty {
            let defaults: [(String, TransactionType)] = [
                ("Ăn uống", .expense),
                ("Di chuyển", .expense),
                ("Mua sắm", .expense),
                ("Nhà ở & Tiện ích", .expense),
                ("Y tế & Thuốc", .expense),
                ("Học tập", .expense),
                ("Giải trí", .expense),
                ("Khác", .expense),
                ("Tiền lương", .income),
                ("Thưởng", .income),
                ("Thu nhập khác", .income)
            ]
            
            for (name, type) in defaults {
                let cat = CategoryItem(name: name, type: type)
                modelContext.insert(cat)
            }
        }
    }
}
