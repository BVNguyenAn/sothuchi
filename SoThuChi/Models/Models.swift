import Foundation
import SwiftData

enum TransactionType: String, Codable, CaseIterable {
    case expense = "expense"
    case income = "income"
    
    var title: String {
        switch self {
        case .expense: return "Khoản chi (-)"
        case .income: return "Khoản thu (+)"
        }
    }
}

@Model
final class CategoryItem {
    var id: UUID
    var name: String
    var rawType: String
    
    @Relationship(deleteRule: .nullify, inverse: \TransactionItem.category)
    var transactions: [TransactionItem]? = []
    
    var type: TransactionType {
        get { TransactionType(rawValue: rawType) ?? .expense }
        set { rawType = newValue.rawValue }
    }
    
    init(name: String, type: TransactionType) {
        self.id = UUID()
        self.name = name
        self.rawType = type.rawValue
    }
}

@Model
final class TransactionItem {
    var id: UUID
    var amount: Int
    var rawType: String
    var note: String
    var date: Date
    var createdAt: Date
    var category: CategoryItem?
    
    var type: TransactionType {
        get { TransactionType(rawValue: rawType) ?? .expense }
        set { rawType = newValue.rawValue }
    }
    
    init(amount: Int, type: TransactionType, category: CategoryItem?, note: String = "", date: Date = Date()) {
        self.id = UUID()
        self.amount = amount
        self.rawType = type.rawValue
        self.category = category
        self.note = note
        self.date = date
        self.createdAt = Date()
    }
}
