import SwiftUI
import SwiftData

@main
struct XiXiApp: App {
    var body: some Scene {
        WindowGroup {
            HomeView()
        }
        // 初始化 SwiftData 容器
        .modelContainer(for: BillItem.self)
    }
}
