import Foundation

final class CommunityPostViewModel {
    // 页面先绑定回调，再调用 load()，避免遗漏首次刷新。
    var onChange: (() -> Void)?
    let post: CommunityPost
    private(set) var liked = false
    var likes: Int { post.likes + (liked ? 1 : 0) }

    init(post: CommunityPost) {
        self.post = post
    }

    func toggleLike() {
        liked.toggle()
        onChange?()
    }
}
