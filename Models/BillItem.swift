import Foundation
import SwiftData

// 定义分类枚举
enum BillCategory: String, CaseIterable, Codable {
    case food = "餐饮"
    case transport = "交通"
    case shopping = "购物"
    case entertainment = "娱乐"
    case housing = "居住"
    case other = "其他"
    
    var icon: String {
        switch self {
        case .food: return "🍙"
        case .transport: return "🚌"
        case .shopping: return "🛍️"
        case .entertainment: return "🎮"
        case .housing: return "🏠"
        case .other: return "📦"
        }
    }
    
    var colorHex: String {
        switch self {
        case .food: return "FFB7B2"
        case .transport: return "A0E7E5"
        case .shopping: return "FFDAC1"
        case .entertainment: return "B5EAD7"
        case .housing: return "C7CEEA"
        case .other: return "E2F0CB"
        }
    }
}

// 定义数据实体 @Model
@Model
final class BillItem {
    var id: UUID
    var date: Date
    var merchant: String
    var categoryRawValue: String
    var amount: Double
    var currency: String
    var note: String
    var createdAt: Date
    
    // 计算属性方便使用枚举
    var category: BillCategory {
        get { BillCategory(rawValue: categoryRawValue) ?? .other }
        set { categoryRawValue = newValue.rawValue }
    }
    
    init(date: Date, merchant: String, category: BillCategory, amount: Double, currency: String = "CNY", note: String = "") {
        self.id = UUID()
        self.date = date
        self.merchant = merchant
        self.categoryRawValue = category.rawValue
        self.amount = amount
        self.currency = currency
        self.note = note
        self.createdAt = Date()
    }
}
