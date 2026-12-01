import Foundation

final class SearchViewModel {
    // 页面先绑定回调，再调用 load()，避免遗漏首次刷新。
    var onChange: (() -> Void)?
    var onHotWordsChange: (() -> Void)?
    private let communities: [Community]
    private(set) var results: [Community] = []
    private(set) var hotWords: [String] = []
    private(set) var keyword = ""
    private(set) var resultTitle = "全部社区"

    init(communities: [Community]) {
        self.communities = Self.expanded(from: communities)
    }

    func load() {
        hotWords = Array(communities.prefix(8)).map(\.name) + ["花园", "咖啡", "登山", "夜跑", "读书", "旧物交换", "绿植", "早餐"]
        search("")
    }

    func search(_ text: String) {
        keyword = text.trimmingCharacters(in: .whitespacesAndNewlines)
        results =
            keyword.isEmpty
            ? communities
            : communities.filter { community in
                let texts =
                    [community.name, community.subtitle, community.announcement, community.event]
                    + community.posts.map(\.text)
                return texts.contains { $0.localizedCaseInsensitiveContains(keyword) }
            }
        if keyword.isEmpty {
            resultTitle = "全部社区 · \(results.count) 个"
        } else if results.isEmpty {
            resultTitle = "没有找到相关社区，试试其他关键词"
        } else {
            resultTitle = "搜索结果 · \(results.count) 个社区"
        }
        onChange?()
    }

    func refreshHotWords() {
        hotWords.shuffle()
        onHotWordsChange?()
    }

    /// 搜索页保留原社区，并额外补充三倍演示数据。
    static func expanded(from communities: [Community]) -> [Community] {
        guard !communities.isEmpty else { return [] }
        let names = [
            "青禾社区", "松风社区", "白鹭社区", "听雨社区", "桂香社区", "朝露社区", "月湾社区", "竹里社区",
            "锦溪社区", "望山社区", "晴川社区", "云杉社区", "海棠社区", "春晓社区", "梧桐社区", "清泉社区",
            "栖霞社区", "星野社区", "枫林社区", "荷风社区", "映湖社区", "悦邻社区", "晨光社区", "花溪社区",
        ]
        let introductions = [
            "推开窗就能看见绿意，楼下的花园是邻居们每天散步、交换种花心得的地方。",
            "沿着河岸慢慢走，遇见一起夜跑的朋友。",
            "街角有面包香，也有熟悉的问候。周末的旧物集市，总能遇到值得带回家的小惊喜。",
            "在山脚下安顿日常，把周末留给徒步和咖啡。",
            "有树荫、有书香，还有一群愿意分享生活的邻居。社区图书角和亲子阅读活动每周开放。",
            "把阳台种成小花园，把邻居变成老朋友。",
        ]
        // 新社区使用独立 ID，避免留言历史与原社区混用。
        let firstID = (communities.map(\.id).max() ?? -1) + 1
        let extras = (0..<(communities.count * 3)).map { index in
            let source = communities[index % communities.count]
            let name = index < names.count ? names[index] : "邻里新城\(index + 1)社区"
            return Community(
                id: firstID + index,
                name: name,
                subtitle: introductions[index % introductions.count],
                emoji: source.emoji,
                members: 210 + index * 47,
                announcement: "\(name)邻里服务日开放报名。" + source.announcement,
                event: "\(name) · " + source.event,
                posts: source.posts
            )
        }
        return communities + extras
    }
}
