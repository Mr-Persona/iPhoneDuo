import Foundation

final class ConversationListViewModel {
    // 页面先绑定回调，再调用 load()，避免遗漏首次刷新。
    var onChange: (() -> Void)?
    private let conversations: [Conversation]
    private var keyword = ""
    private(set) var filtered: [Conversation] = []

    init(conversations: [Conversation]) {
        self.conversations = conversations
    }

    func load() {
        search(keyword)
    }

    func search(_ keyword: String) {
        self.keyword = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
        filtered =
            self.keyword.isEmpty
            ? conversations
            : conversations.filter {
                $0.person.name.localizedCaseInsensitiveContains(self.keyword)
            }
        onChange?()
    }

    static func makeDemoConversations(residents: [Resident]) -> [Conversation] {
        let openings = [
            "周末一起去社区花市吗？🌷", "上次推荐的咖啡店我去啦，真的很好喝！", "你借我的那本书看完了，明天给你送过去。", "今天傍晚一起去河边跑步吧？", "刚拍到一只很可爱的小猫 🐈",
            "社区活动的照片整理好啦，发给你看看。",
        ]
        return residents.enumerated().map { index, resident in
            Conversation(
                id: index,
                person: resident,
                status: index % 2 == 0 ? "在线 · 社区好友" : "社区好友",
                unread: index == 0 ? 2 : 0,
                messages: [
                    ChatMessage(text: "嗨，最近过得怎么样？", outgoing: false, time: "10:21"),
                    ChatMessage(text: "挺好的，最近发现社区里有好多有趣的活动。", outgoing: true, time: "10:22"),
                    ChatMessage(text: "是呀，认识了不少新朋友 😊", outgoing: false, time: "10:23"),
                    ChatMessage(text: "下次有活动叫上我！", outgoing: true, time: "10:24"),
                    ChatMessage(text: openings[index], outgoing: false, time: "10:25"),
                ]
            )
        }
    }
}
