import Foundation

final class RecordsViewModel {
    // 页面先绑定回调，再调用 load()，避免遗漏首次刷新。
    var onChange: (() -> Void)?
    let title: String
    let items: [String]
    var subtitle: String { title == "设置" ? "点击查看" : "邻里生活 · 本地记录" }
    var symbol: String { title == "设置" ? "slider.horizontal.3" : "leaf" }
    init(title: String, items: [String]) {
        self.title = title
        self.items = items
    }

    func load() {
        onChange?()
    }
}
