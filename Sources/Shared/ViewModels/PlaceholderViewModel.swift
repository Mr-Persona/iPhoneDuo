import Foundation

final class PlaceholderViewModel {
    // 页面先绑定回调，再调用 load()，避免遗漏首次刷新。
    var onChange: (() -> Void)?
    private let kind: PlaceholderKind
    var title: String { kind == .community ? "发现身边的美好" : "让对话，从这里开始" }
    var subtitle: String { kind == .community ? "选择左侧社区，看看邻居们的新鲜事" : "选择左侧联系人，开启一段轻松的对话" }
    var symbol: String { kind == .community ? "building.2.crop.circle" : "bubble.left.and.bubble.right" }
    var identifier: String { kind == .community ? "community.placeholder" : "message.placeholder" }
    init(kind: PlaceholderKind) {
        self.kind = kind
    }

    func load() {
        onChange?()
    }
}
