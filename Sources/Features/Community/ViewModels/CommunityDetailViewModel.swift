import Foundation

final class CommunityDetailViewModel {
    var onPostsChange: (() -> Void)?
    var onNavigationStyleChange: (() -> Void)?
    let community: Community
    private let store: DemoStore
    private(set) var navigationStyle: CommunityNavigationStyle = .standard
    private(set) var posts: [CommunityPostViewModel] = []

    init(community: Community, store: DemoStore) {
        self.community = community
        self.store = store
    }

    func load() {
        posts = store.posts(for: community).map(CommunityPostViewModel.init)
        onPostsChange?()
    }

    func addPost(_ text: String) {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        let post = CommunityPost(
            resident: Resident(name: "我", emoji: "🧑🏻‍🎨", colorIndex: 0),
            text: text,
            time: "刚刚",
            likes: 0
        )
        store.addPost(post, to: community)
        // 保留已有留言的点赞状态，仅插入新留言。
        if let post = store.posts(for: community).first {
            posts.insert(CommunityPostViewModel(post: post), at: 0)
        }
        onPostsChange?()
    }

    func selectNavigationStyle(_ style: CommunityNavigationStyle) {
        guard navigationStyle != style else { return }
        navigationStyle = style
        onNavigationStyleChange?()
    }
}
