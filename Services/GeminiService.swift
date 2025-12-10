import Foundation
import UIKit

// 响应结构
struct GeminiParsedBill: Codable {
    let date: String?
    let merchant: String?
    let category: String?
    let amount: Double?
    let currency: String?
}

struct GeminiResponse: Codable {
    let candidates: [Candidate]?
    struct Candidate: Codable { let content: Content }
    struct Content: Codable { let parts: [Part] }
    struct Part: Codable { let text: String }
}

class GeminiService {
    // ⚠️ 请在此处填入你的 API Key
    private let apiKey = "YOUR_API_KEY_HERE"
    private let model = "gemini-2.5-flash"
    
    func analyzeBill(image: UIImage) async throws -> GeminiParsedBill {
        // 压缩图片
        guard let imageData = image.jpegData(compressionQuality: 0.5) else {
            throw URLError(.badURL)
        }
        let base64String = imageData.base64EncodedString()
        
        guard let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/\(model):generateContent?key=\(apiKey)") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // 构建提示词
        let prompt = """
        分析这张账单图片。以纯JSON格式返回：
        {"date": "YYYY-MM-DD", "merchant": "商户名", "category": "餐饮/交通/购物/娱乐/居住/其他", "amount": 12.50, "currency": "CNY"}
        如果无法识别填null。不要markdown标记。
        """
        
        let body: [String: Any] = [
            "contents": [[ "parts": [["text": prompt], ["inlineData": ["mimeType": "image/jpeg", "data": base64String]]]]],
            "generationConfig": ["responseMimeType": "application/json"]
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(GeminiResponse.self, from: data)
        
        guard let jsonText = response.candidates?.first?.content.parts.first?.text,
              let jsonData = jsonText.data(using: .utf8) else {
            throw URLError(.cannotParseResponse)
        }
        
        return try JSONDecoder().decode(GeminiParsedBill.self, from: jsonData)
    }
}
