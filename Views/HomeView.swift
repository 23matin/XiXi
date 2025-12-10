import SwiftUI
import SwiftData

struct HomeView: View {
    // 使用 @Query 自动从 SwiftData 获取数据，按日期倒序
    @Query(sort: \BillItem.date, order: .reverse) private var bills: [BillItem]
    @Environment(\.modelContext) var modelContext
    @State private var showingAddSheet = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.catCream.ignoresSafeArea()
                
                if bills.isEmpty {
                    VStack {
                        Spacer()
                        Text("💤").font(.system(size: 60))
                        Text("还没有账单哦...").foregroundColor(.gray)
                        Spacer()
                    }
                } else {
                    List {
                        ForEach(bills) { bill in
                            HStack {
                                Text(bill.category.icon)
                                    .font(.title)
                                    .padding(8)
                                    .background(Color(hex: bill.category.colorHex).opacity(0.3))
                                    .clipShape(Circle())
                                
                                VStack(alignment: .leading) {
                                    Text(bill.merchant).font(.headline)
                                    Text(bill.date.formatted(date: .numeric, time: .omitted)).font(.caption).foregroundColor(.gray)
                                }
                                Spacer()
                                Text("- \(bill.amount, specifier: "%.2f")").bold().foregroundColor(.catPink)
                            }
                            .listRowBackground(Color.white.opacity(0.8))
                        }
                        .onDelete(perform: deleteItems)
                    }
                    .scrollContentBackground(.hidden)
                }
                
                // 悬浮按钮
                VStack {
                    Spacer()
                    Button(action: { showingAddSheet = true }) {
                        Image(systemName: "plus")
                            .font(.title.bold())
                            .foregroundColor(.white)
                            .frame(width: 60, height: 60)
                            .background(Color.catPink)
                            .clipShape(Circle())
                            .shadow(radius: 5)
                    }
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("希希记账")
            .sheet(isPresented: $showingAddSheet) {
                AddBillView()
            }
        }
    }
    
    func deleteItems(offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(bills[index])
        }
    }
}
