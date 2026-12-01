import UIKit

final class ProfileViewModel {
    // 页面先绑定回调，再调用 load()，避免遗漏首次刷新。
    var onChange: (() -> Void)?
    private(set) var profile = EditableProfile(
        nickname: "林间的小日子",
        biography: "把日子过成喜欢的样子。\n记录生活，也认识有趣的邻居 🌿",
        avatar: "🧑🏻‍🎨",
        identifier: "linjian_0826",
        location: "广东 · 七里社区"
    )
    private(set) var notes: [ProfileNote] = []
    private var selectedFilter = 0
    let statistics = [(value: "128", title: "关注"), (value: "86", title: "粉丝"), (value: "1,024", title: "获赞与收藏")]
    let settingsItems = ["通知设置", "隐私设置", "关于邻里"]
    let shortcuts = [
        ProfileShortcut(
            title: "浏览记录",
            icon: "clock.arrow.circlepath",
            items: ["七里社区 · 旧物交换", "华谷社区 · 阳台花园", "梦鼎山社区 · 周末登山"]
        ),
        ProfileShortcut(title: "我的收藏", icon: "bookmark", items: ["阳台绿植养护指南", "附近值得去的咖啡馆", "周末步道地图"]),
        ProfileShortcut(title: "我的社区", icon: "building.2", items: ["七里社区", "华谷社区", "梦鼎山社区"]),
    ]
    var visibleNotes: [ProfileNote] {
        switch selectedFilter {
        case 1: return Array(notes.reversed())
        case 2: return Array(notes.suffix(2))
        default: return notes
        }
    }

    func load() {
        notes = [
            ("☕️", "把周末过得慢一点", "一杯咖啡，一段属于自己的时间。", UIColor.systemOrange),
            ("🌿", "阳台上的小森林", "第 28 天，薄荷又长高了一点。", UIColor.systemGreen),
            ("🌅", "今天的落日，分享给你", "绕远一点，也值得。", UIColor.systemPink),
            ("🥐", "邻里早餐计划", "和邻居一起，认真吃顿早餐。", UIColor.systemTeal),
        ].map { ProfileNote(emoji: $0.0, title: $0.1, body: $0.2, color: $0.3) }
        onChange?()
    }

    func selectFilter(_ index: Int) {
        selectedFilter = index
        onChange?()
    }

    func updateProfile(_ profile: EditableProfile) {
        self.profile = profile
        onChange?()
    }
}
