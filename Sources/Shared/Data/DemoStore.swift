import SnapKit
import UIKit

/// 每次启动生成一份数据，各社区及联系人独立保存留言、聊天记录和草稿。
final class DemoStore {
    let communities: [Community]
    let conversations: [Conversation]
    private var histories: [Int: [CommunityPost]] = [:]
    init() {
        let residents = DemoResidents.all
        communities = CommunityListViewModel.makeDemoCommunities(residents: residents)
        conversations = ConversationListViewModel.makeDemoConversations(residents: residents)
    }

    func posts(for community: Community) -> [CommunityPost] {
        histories[community.id] ?? community.posts
    }

    func addPost(_ post: CommunityPost, to community: Community) {
        var posts = posts(for: community)
        posts.insert(post, at: 0)
        histories[community.id] = posts
    }
}
