import SwiftUI
import PhotosUI
import SwiftData

struct AddBillView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) var modelContext
    
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @State private var isAnalyzing = false
    
    @State private var amount: String = ""
    @State private var merchant: String = ""
    @State private var date = Date()
    @State private var category: BillCategory = .other
    
    let service = GeminiService()
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    if let image = selectedImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 200)
                            .cornerRadius(10)
                            .overlay(isAnalyzing ? ProgressView() : nil)
                    }
                    
                    PhotosPicker(selection: $selectedItem, matching: .images) {
                        Label(selectedImage == nil ? "上传账单识别" : "重新上传", systemImage: "camera")
                            .foregroundColor(.catPink)
                    }
                    .onChange(of: selectedItem) { newItem in
                        Task {
                            if let data = try? await newItem?.loadTransferable(type: Data.self),
                               let uiImage = UIImage(data: data) {
                                selectedImage = uiImage
                                analyze(uiImage)
                            }
                        }
                    }
                }
                
                Section(header: Text("账单详情")) {
                    HStack {
                        Text("¥")
                        TextField("0.00", text: $amount).keyboardType(.decimalPad)
                    }
                    TextField("商户名称", text: $merchant)
                    DatePicker("日期", selection: $date, displayedComponents: .date)
                    Picker("分类", selection: $category) {
                        ForEach(BillCategory.allCases, id: \.self) { c in
                            Text("\(c.icon) \(c.rawValue)").tag(c)
                        }
                    }
                }
                
                Button("保存") {
                    saveBill()
                }
                .disabled(amount.isEmpty || isAnalyzing)
                .buttonStyle(CatButtonStyle())
                .listRowBackground(Color.clear)
            }
            .navigationTitle("记一笔")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { dismiss() } }
            }
        }
    }
    
    func analyze(_ image: UIImage) {
        isAnalyzing = true
        Task {
            do {
                let res = try await service.analyzeBill(image: image)
                await MainActor.run {
                    if let a = res.amount { amount = String(a) }
                    if let m = res.merchant { merchant = m }
                    if let cStr = res.category, let c = BillCategory(rawValue: cStr) { category = c }
                    if let dStr = res.date {
                        let fmt = DateFormatter(); fmt.dateFormat = "yyyy-MM-dd"
                        if let d = fmt.date(from: dStr) { date = d }
                    }
                    isAnalyzing = false
                }
            } catch {
                print("Error: \(error)")
                isAnalyzing = false
            }
        }
    }
    
    func saveBill() {
        guard let amt = Double(amount) else { return }
        // 插入到 SwiftData
        let newBill = BillItem(date: date, merchant: merchant, category: category, amount: amt)
        modelContext.insert(newBill)
        dismiss()
    }
}
